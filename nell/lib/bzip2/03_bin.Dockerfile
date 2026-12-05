ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bzip2
ARG VERSION=1.0.8

FROM ${REGISTRY}/dep/lib/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/bzip2

COPY debian/patches /src/patches/
RUN patch -p1 -i /src/patches/_build.patch
RUN patch -p1 -i /src/patches/_links.patch

RUN make -j$(nproc) libbz2.a libbz2.so bzip2 bzip2recover CFLAGS="-O2 -fPIC -D_FILE_OFFSET_BITS=64"
RUN make install PREFIX=/src/target/usr CFLAGS="-O2 -fPIC -D_FILE_OFFSET_BITS=64"
RUN rm -rf /src/target/usr/man

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Bzip2 static and shared compression libraries"

COPY --from=build /src/target/ /target/
