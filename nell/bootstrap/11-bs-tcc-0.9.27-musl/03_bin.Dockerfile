ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=11-bs-tcc-0.9.27-musl
ARG VERSION=0.9.27

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin TMPDIR=/tmp
WORKDIR /tmp
WORKDIR /src/pkg
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "/src/recipe/patches/dont-skip-weak-symbols-ar.patch"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "/src/recipe/patches/ignore-static-inside-array.patch"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "/src/recipe/patches/static-link.patch"]
RUN ["/usr/bin/catm", "config.h"]
COPY debian/patches /src/patches/
RUN ["/usr/bin/patch", "-s", "-F0", "-Np1", "-i", "/src/patches/_build.patch"]
RUN ["/usr/bin/tcc-0.9.26", "-static", "-o", "/tmp/tcc", "-DTCC_TARGET_X86_64=1", "-DONE_SOURCE=1", \
    "-DCONFIG_TCC_STATIC=1", "-DTCC_VERSION=\"0.9.27\"", "-DCONFIG_TCCDIR=\"/usr/lib/tcc\"", \
    "-DCONFIG_TCC_CRTPREFIX=\"/usr/lib\"", "-DCONFIG_TCC_LIBPATHS=\"/usr/lib:/usr/lib/tcc\"", \
    "-DCONFIG_TCC_SYSINCLUDEPATHS=\"/usr/lib/tcc/include:/usr/include\"", "tcc.c"]
RUN ["/usr/bin/tcc-0.9.26", "-c", "-DTCC_TARGET_X86_64=1", "lib/libtcc1.c"]
RUN ["/usr/bin/tcc-0.9.26", "-c", "lib/alloca86_64.S"]
RUN ["/usr/bin/tcc-0.9.26", "-c", "lib/va_list.c"]
RUN ["/usr/bin/tcc-0.9.26", "-ar", "cr", "/usr/lib/tcc/libtcc1.a", "libtcc1.o", "alloca86_64.o", "va_list.o"]
RUN ["/tmp/tcc", "-static", "-o", "/usr/bin/tcc", "-DTCC_TARGET_X86_64=1", "-DONE_SOURCE=1", \
    "-DCONFIG_TCC_STATIC=1", "-DTCC_VERSION=\"0.9.27\"", "-DCONFIG_TCCDIR=\"/usr/lib/tcc\"", \
    "-DCONFIG_TCC_CRTPREFIX=\"/usr/lib\"", "-DCONFIG_TCC_LIBPATHS=\"/usr/lib:/usr/lib/tcc\"", \
    "-DCONFIG_TCC_SYSINCLUDEPATHS=\"/usr/lib/tcc/include:/usr/include\"", "tcc.c"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Retarget TinyCC to musl"

COPY --from=build /usr/ /target/usr/
