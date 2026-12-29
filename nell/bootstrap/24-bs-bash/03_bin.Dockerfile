ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=24-bs-bash
ARG VERSION=2.05b

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
COPY debian/patches /src/patches/
RUN ["/usr/bin/patch", "-s", "-F0", "-Np1", "-i", "/src/patches/_build.patch"]

ENV PATH=/usr/bin TMPDIR=/tmp

WORKDIR /steps/bash-2.05b/build/bash-2.05b
RUN ["/usr/bin/cp", "../../mk/main.mk", "Makefile"]
RUN ["/usr/bin/cp", "../../mk/builtins.mk", "builtins/Makefile"]
RUN ["/usr/bin/cp", "../../mk/common.mk", "common.mk"]
RUN ["/usr/bin/touch", "config.h"]
RUN ["/usr/bin/touch", "include/version.h"]
RUN ["/usr/bin/touch", "include/pipesize.h"]
RUN ["/usr/bin/touch", "y.tab.c", "y.tab.h"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "../../patches/mes-libc.patch"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "../../patches/tinycc.patch"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "../../patches/missing-defines.patch"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "../../patches/locale.patch"]
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "../../patches/dev-tty.patch"]
RUN ["/usr/bin/make", "mkbuiltins"]

WORKDIR /steps/bash-2.05b/build/bash-2.05b/builtins
RUN ["/usr/bin/make", "libbuiltins.a"]

WORKDIR /steps/bash-2.05b/build/bash-2.05b
RUN ["/usr/bin/make"]
RUN ["/usr/bin/install", "bash", "/usr/bin/sh"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build bash with TinyCC and Mes libc"

COPY --from=build /usr/ /target/usr/
COPY --from=build /usr/bin/sh /target/bin/sh
