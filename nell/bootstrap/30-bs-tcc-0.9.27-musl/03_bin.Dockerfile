ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=30-bs-tcc-0.9.27-musl
ARG VERSION=0.9.27

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN set -e; for file in /src/recipe/patches/*.patch; do patch -s -Np1 -i "$file"; done
RUN touch config.h
COPY debian/patches /src/patches/
RUN patch -s -F0 -Np1 -i /src/patches/_build.patch
RUN tcc-0.9.26 -static -o /tmp/tcc -DTCC_TARGET_X86_64=1 -DONE_SOURCE=1 -DCONFIG_TCC_STATIC=1 \
    -DTCC_VERSION=\"0.9.27\" -DCONFIG_TCCDIR=\"/usr/lib/tcc\" \
    -DCONFIG_TCC_CRTPREFIX=\"/usr/lib\" -DCONFIG_TCC_LIBPATHS=\"/usr/lib:/usr/lib/tcc\" \
    -DCONFIG_TCC_SYSINCLUDEPATHS=\"/usr/lib/tcc/include:/usr/include\" tcc.c
RUN install /tmp/tcc /usr/bin/tcc && mkdir -p /usr/lib/tcc && cp -r include /usr/lib/tcc/
RUN mkdir -p /usr/lib/tcc && \
    tcc-0.9.26 -c -DTCC_TARGET_X86_64=1 lib/libtcc1.c && \
    tcc-0.9.26 -c lib/alloca86_64.S && \
    tcc-0.9.26 -c lib/va_list.c && \
    tcc-0.9.26 -ar cr /usr/lib/tcc/libtcc1.a libtcc1.o alloca86_64.o va_list.o

# Rebuild the compiler with musl strtod for GCC floating-point constants.
RUN tcc -static -o /tmp/tcc -DTCC_TARGET_X86_64=1 -DONE_SOURCE=1 -DCONFIG_TCC_STATIC=1 \
    -DTCC_VERSION=\"0.9.27\" -DCONFIG_TCCDIR=\"/usr/lib/tcc\" \
    -DCONFIG_TCC_CRTPREFIX=\"/usr/lib\" -DCONFIG_TCC_LIBPATHS=\"/usr/lib:/usr/lib/tcc\" \
    -DCONFIG_TCC_SYSINCLUDEPATHS=\"/usr/lib/tcc/include:/usr/include\" tcc.c
RUN install /tmp/tcc /usr/bin/tcc

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Retarget TinyCC to musl"

COPY --from=build /usr/ /target/usr/
COPY --from=build /bin/sh /target/bin/sh
