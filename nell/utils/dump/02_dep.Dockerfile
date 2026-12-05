ARG NAME=dump
ARG VERSION=0.4b56

ARG BZIP2_VERSION=1.0.8
ARG LIBPCRE2_VERSION=10.49
ARG ZLIB_VERSION=1.3.1
ARG UTIL_LINUX_VERSION=2.42.2

FROM oci.badsysadm.local:80/src/utils/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/utils/util-linux:${UTIL_LINUX_VERSION} AS util_linux_image
FROM oci.badsysadm.local:80/bin/lib/bzip2:${BZIP2_VERSION} AS bzip2_image
FROM oci.badsysadm.local:80/bin/lib/libpcre2:${LIBPCRE2_VERSION} AS libpcre2_image
FROM oci.badsysadm.local:80/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"'

COPY --from=bzip2_image /target/usr/include/bzlib.h /usr/include/bzlib.h
COPY --from=bzip2_image /target/usr/lib/libbz2.a /usr/lib/x86_64-linux-gnu/libbz2.a

COPY --from=libpcre2_image /target/usr/include/ /usr/include/
COPY --from=libpcre2_image /target/usr/lib/libpcre2-8.a /usr/lib/x86_64-linux-gnu/libpcre2-8.a
COPY --from=libpcre2_image /target/usr/lib/libpcre2-posix.a /usr/lib/x86_64-linux-gnu/libpcre2-posix.a
COPY --from=libpcre2_image /target/usr/lib/pkgconfig/libpcre2-8.pc /usr/lib/pkgconfig/libpcre2-8.pc
COPY --from=libpcre2_image /target/usr/lib/pkgconfig/libpcre2-posix.pc /usr/lib/pkgconfig/libpcre2-posix.pc

COPY --from=zlib_image /target/usr/include/ /usr/include/
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/libz.a /usr/lib/x86_64-linux-gnu/libz.a
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc /usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc

COPY --from=util_linux_image /target/usr/include/blkid/ /usr/include/blkid/
COPY --from=util_linux_image /target/usr/lib/libblkid.a /usr/lib/x86_64-linux-gnu/libblkid.a
COPY --from=util_linux_image /target/usr/lib/pkgconfig/blkid.pc /usr/lib/pkgconfig/blkid.pc
COPY --from=util_linux_image /target/usr/include/uuid/ /usr/include/uuid/
COPY --from=util_linux_image /target/usr/lib/libuuid.a /usr/lib/x86_64-linux-gnu/libuuid.a
COPY --from=util_linux_image /target/usr/lib/pkgconfig/uuid.pc /usr/lib/pkgconfig/uuid.pc

COPY --from=src_image /src/ /src
