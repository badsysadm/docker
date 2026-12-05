ARG NAME=kmod
ARG VERSION=34.2
ARG OPENSSL_VERSION=3.6.5

FROM oci.badsysadm.local:80/src/system/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/security/openssl:${OPENSSL_VERSION} AS openssl_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"'

COPY --from=openssl_image \
    /target/usr/lib64/libcrypto.a \
    /usr/local/lib64/
COPY --from=openssl_image \
    /target/usr/lib64/pkgconfig/libcrypto.pc \
    /usr/local/lib64/pkgconfig/
COPY --from=openssl_image \
    /target/usr/include/openssl \
    /usr/local/include/openssl

COPY --from=src_image /src/ /src