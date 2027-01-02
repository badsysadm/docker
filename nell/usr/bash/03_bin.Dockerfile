ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bash
ARG VERSION=5.3

FROM ${REGISTRY}/dep/usr/${NAME}:${VERSION} AS dep_image
FROM ${REGISTRY}/distro/build:latest AS build

COPY --from=dep_image /src/ /src/
WORKDIR /src/bash

RUN touch configure y.tab.c

RUN ./configure \
    --prefix=/usr \
    --bindir=/bin \
    --without-bash-malloc \
    --enable-static-link \
    --enable-mem-scramble \
    --enable-net-redirections \
    --enable-xpg-echo-default \
    --disable-help-builtin \
    --enable-year2038 \
    --disable-nls \
    --disable-rpath \
    bash_cv_dev_fd=standard \
    bash_cv_dev_stdin=present \
    CC="gcc -static" \
    LDFLAGS="-static"
RUN make -j$(nproc)
RUN make install DESTDIR=/src/target INFOFILES=

RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Bourne-Again SHell statically linked"

COPY --from=build /src/target/ /target/
