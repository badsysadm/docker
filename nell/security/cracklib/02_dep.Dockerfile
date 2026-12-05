ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=cracklib
ARG VERSION=2.10.3
ARG ZLIB_VERSION=1.3.1

FROM ${REGISTRY}/src/security/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=zlib_image \
    /target/usr/include/ \
    /usr/local/include/

COPY --from=zlib_image \
    /target/usr/lib/x86_64-linux-gnu/libz.a \
    /usr/local/lib/libz.a

COPY --from=src_image /src/ /src/
