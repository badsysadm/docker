ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=libmd
ARG VERSION=1.3.0

FROM ${REGISTRY}/dep/lib/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/libmd

RUN ./autogen
RUN CFLAGS="-O2 -fPIC" ./configure \
    --prefix=/usr \
    --libdir=/usr/lib \
    --enable-static \
    --enable-shared

RUN make -j$(nproc) SUBDIRS="include src"
RUN make install DESTDIR=/src/target SUBDIRS="include src"
RUN find /src/target -type f -name '*.la' -delete

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="BSD message digest static and shared libraries"

COPY --from=build /src/target/ /target/
