ARG NAME=tar
ARG VERSION=1.35

ARG ACL_VERSION=2.4.0
ARG BZIP2_VERSION=1.0.8
ARG XZUTILS_VERSION=5.8.5
ARG ZLIB_VERSION=1.3.1
ARG ZSTD_VERSION=1.6.0

FROM oci.badsysadm.local:80/src/utils/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/security/acl:${ACL_VERSION} AS acl_image
FROM oci.badsysadm.local:80/bin/lib/bzip2:${BZIP2_VERSION} AS bzip2_image
FROM oci.badsysadm.local:80/bin/utils/xzutils:${XZUTILS_VERSION} AS xzutils_image
FROM oci.badsysadm.local:80/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM oci.badsysadm.local:80/bin/utils/zstd:${ZSTD_VERSION} AS zstd_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"'

COPY --from=acl_image /target/usr/include/ /usr/include/
COPY --from=acl_image /target/usr/lib/x86_64-linux-gnu/libacl.a /usr/lib/x86_64-linux-gnu/libacl.a
COPY --from=acl_image /target/usr/lib/x86_64-linux-gnu/pkgconfig/libacl.pc /usr/lib/x86_64-linux-gnu/pkgconfig/libacl.pc

COPY --from=bzip2_image /target/usr/include/bzlib.h /usr/include/bzlib.h
COPY --from=bzip2_image /target/usr/lib/libbz2.a /usr/lib/x86_64-linux-gnu/libbz2.a

COPY --from=xzutils_image /target/usr/include/ /usr/include/
COPY --from=xzutils_image /target/usr/lib/x86_64-linux-gnu/liblzma.a /usr/lib/x86_64-linux-gnu/liblzma.a
COPY --from=xzutils_image /target/usr/lib/x86_64-linux-gnu/pkgconfig/liblzma.pc /usr/lib/x86_64-linux-gnu/pkgconfig/liblzma.pc

COPY --from=zlib_image /target/usr/include/ /usr/include/
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/libz.a /usr/lib/x86_64-linux-gnu/libz.a
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc /usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc

COPY --from=zstd_image /target/usr/include/ /usr/include/
COPY --from=zstd_image /target/usr/lib/libzstd.a /usr/lib/x86_64-linux-gnu/libzstd.a
COPY --from=zstd_image /target/usr/lib/pkgconfig/libzstd.pc /usr/lib/pkgconfig/libzstd.pc

COPY --from=src_image /src/ /src