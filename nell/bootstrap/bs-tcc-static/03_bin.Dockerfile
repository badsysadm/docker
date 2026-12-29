ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tcc-static
ARG VERSION=0.9.27

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN tcc-0.9.26 -static -o /tmp/tcc -DTCC_TARGET_X86_64=1 -DONE_SOURCE=1 \
    -DCONFIG_TCC_STATIC=1 -DCONFIG_USE_LIBGCC=1 -DTCC_VERSION=\"0.9.27\" \
    -DCONFIG_TCCDIR=\"/usr/lib/mes/tcc\" -DCONFIG_TCC_CRTPREFIX=\"/usr/lib/mes\" \
    -DCONFIG_TCC_LIBPATHS=\"/usr/lib/mes:/usr/lib/mes/tcc\" \
    -DCONFIG_TCC_SYSINCLUDEPATHS=\"/usr/include/mes\" \
    -DTCC_LIBGCC=\"/usr/lib/mes/libc.a\" tcc.c
RUN install /tmp/tcc /usr/bin/tcc
RUN mkdir -p /usr/lib/mes/tcc && \
    tcc -c -DTCC_TARGET_X86_64=1 lib/libtcc1.c && \
    tcc-0.9.26 -c lib/alloca86_64.S && \
    tcc -c lib/va_list.c && \
    tcc -ar cr /usr/lib/mes/tcc/libtcc1.a libtcc1.o alloca86_64.o va_list.o

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Enable static linking and weak archive symbols in TinyCC"

COPY --from=build /usr/ /target/usr/
COPY --from=build /bin/sh /target/bin/sh
