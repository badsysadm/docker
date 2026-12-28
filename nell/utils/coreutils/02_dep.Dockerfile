ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=coreutils
ARG VERSION=9.13
ARG ACL_VERSION=2.4.0
ARG OPENSSL_VERSION=3.6.5
ARG ZLIB_VERSION=1.3.1
ARG ZSTD_VERSION=1.6.0

FROM ${REGISTRY}/src/utils/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/security/acl:${ACL_VERSION} AS acl_image
FROM ${REGISTRY}/bin/security/openssl:${OPENSSL_VERSION} AS openssl_image
FROM ${REGISTRY}/bin/utils/zstd:${ZSTD_VERSION} AS zstd_image
FROM ${REGISTRY}/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM ${REGISTRY}/get/dep:latest AS build
ARG VERSION

COPY debian ./debian/
RUN sed -i "1s/@VERSION@/${VERSION}/" debian/changelog
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=acl_image /target/usr/include/acl/libacl.h /usr/local/include/acl/libacl.h
COPY --from=acl_image /target/usr/include/sys/acl.h /usr/local/include/sys/acl.h
COPY --from=acl_image /target/usr/lib/x86_64-linux-gnu/libacl.a /usr/local/lib/libacl.a
COPY --from=openssl_image /target/usr/include/openssl/ /usr/local/include/openssl/
COPY --from=openssl_image /target/usr/lib64/libcrypto.a /usr/local/lib64/libcrypto.a
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/libz.a /usr/local/lib/libz.a
COPY --from=zstd_image /target/usr/lib/libzstd.a /usr/local/lib/libzstd.a

COPY --from=src_image /src/ /src/
