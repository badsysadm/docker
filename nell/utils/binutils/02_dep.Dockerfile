ARG NAME=binutils
ARG VERSION=2.47

ARG LIBJANSSON_VERSION=2.14.1
ARG ZLIB_VERSION=1.3.1
ARG ZSTD_VERSION=1.6.0

FROM oci.badsysadm.local:80/src/utils/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/lib/libjansson:${LIBJANSSON_VERSION} AS libjansson_image
FROM oci.badsysadm.local:80/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM oci.badsysadm.local:80/bin/utils/zstd:${ZSTD_VERSION} AS zstd_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"'

COPY --from=libjansson_image /target/usr/include/ /usr/include/
COPY --from=libjansson_image /target/usr/lib/libjansson.a /usr/lib/x86_64-linux-gnu/libjansson.a
COPY --from=libjansson_image /target/usr/lib/pkgconfig/jansson.pc /usr/lib/pkgconfig/jansson.pc

COPY --from=zlib_image /target/usr/include/ /usr/include/
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/libz.a /usr/lib/x86_64-linux-gnu/libz.a
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc /usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc

COPY --from=zstd_image /target/usr/include/ /usr/include/
COPY --from=zstd_image /target/usr/lib/libzstd.a /usr/lib/x86_64-linux-gnu/libzstd.a
COPY --from=zstd_image /target/usr/lib/pkgconfig/libzstd.pc /usr/lib/pkgconfig/libzstd.pc

COPY --from=src_image /src/ /src/
