ARG NAME=chrony
ARG VERSION=4.9
ARG GNUTLS_VERSION=3.8.13

FROM oci.badsysadm.local:80/src/net/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/security/gnutls:${GNUTLS_VERSION} AS gnutls_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"'

COPY --from=gnutls_image \
    /target/usr/include/gnutls/ \
    /usr/include/gnutls/

COPY --from=gnutls_image \
    /target/usr/lib/libgnutls.a \
    /usr/lib/libgnutls.a
COPY --from=gnutls_image \
    /target/usr/lib/pkgconfig/gnutls.pc \
    /usr/lib/pkgconfig/gnutls.pc

COPY --from=src_image /src/ /src/
