ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=23-bs-coreutils
ARG VERSION=5.0

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
COPY debian/patches /src/patches/
RUN ["/usr/bin/patch", "-s", "-F0", "-Np1", "-i", "/src/patches/_build.patch"]

ENV PATH=/usr/bin TMPDIR=/tmp

WORKDIR /steps/coreutils-5.0/build/coreutils-5.0
RUN ["/usr/bin/cp", "../../mk/main.mk", "Makefile"]
RUN ["/usr/bin/cp", "lib/fnmatch_.h", "lib/fnmatch.h"]
RUN ["/usr/bin/cp", "lib/ftw_.h", "lib/ftw.h"]
RUN ["/usr/bin/cp", "lib/search_.h", "lib/search.h"]
RUN ["/usr/bin/catm", "config.h"]
RUN ["/usr/bin/rm", "src/false.c"]
RUN ["/usr/bin/rm", "src/dircolors.h"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "../../patches/modechange.patch"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "../../patches/mbstate.patch"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "../../patches/ls-strcmp.patch"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "../../patches/touch-getdate.patch"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "../../patches/touch-dereference.patch"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "../../patches/tac-uint64.patch"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "../../patches/expr-strcmp.patch"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "../../patches/sort-locale.patch"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "../../patches/uniq-fopen.patch"]
RUN ["/usr/bin/make", "-f", "Makefile", "PREFIX=/usr", "COREUTILS=basename cat chmod dirname echo env expr ln mkdir od rmdir sleep sort tail touch tr true uniq wc", "install"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build coreutils with TinyCC and Mes libc"

COPY --from=build /usr/ /target/usr/
