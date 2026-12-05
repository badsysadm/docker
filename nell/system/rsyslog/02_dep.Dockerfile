ARG NAME=rsyslog
ARG VERSION=8.2608.0
ARG CURL_VERSION=8.23.0
ARG LIBSSH2_VERSION=1.11.1
ARG NGHTTP2_VERSION=1.71.0
ARG ZLIB_VERSION=1.3.1
ARG ZSTD_VERSION=1.6.0
ARG OPENSSL_VERSION=3.6.5

FROM oci.badsysadm.local:80/src/system/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/security/openssl:${OPENSSL_VERSION} AS openssl_image
FROM oci.badsysadm.local:80/bin/net/curl:${CURL_VERSION} AS curl_image
FROM oci.badsysadm.local:80/bin/lib/libssh2:${LIBSSH2_VERSION} AS libssh2_image
FROM oci.badsysadm.local:80/bin/lib/nghttp2:${NGHTTP2_VERSION} AS nghttp2_image
FROM oci.badsysadm.local:80/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM oci.badsysadm.local:80/bin/utils/zstd:${ZSTD_VERSION} AS zstd_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=curl_image /target/usr/include/curl/ /usr/local/include/curl/
COPY --from=curl_image /target/usr/lib/libcurl.a /usr/local/lib/libcurl.a
COPY --from=libssh2_image /target/usr/lib/libssh2.a /usr/local/lib/libssh2.a
COPY --from=nghttp2_image /target/usr/lib/libnghttp2.a /usr/local/lib/libnghttp2.a

COPY --from=zlib_image /target/usr/include/zlib.h /target/usr/include/zconf.h /usr/local/static/include/
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/libz.a /usr/local/static/lib/libz.a
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc /usr/local/static/lib/pkgconfig/zlib.pc
RUN sed -i -e 's|^prefix=/usr$|prefix=/usr/local/static|' \
        -e 's|^libdir=.*$|libdir=${exec_prefix}/lib|' \
        /usr/local/static/lib/pkgconfig/zlib.pc

COPY --from=zstd_image /target/usr/include/ /usr/local/static/include/
COPY --from=zstd_image /target/usr/lib/libzstd.a /usr/local/static/lib/libzstd.a
COPY --from=zstd_image /target/usr/lib/pkgconfig/libzstd.pc /usr/local/static/lib/pkgconfig/libzstd.pc
RUN sed -i 's|^prefix=/usr$|prefix=/usr/local/static|' \
        /usr/local/static/lib/pkgconfig/libzstd.pc

COPY --from=openssl_image \
    /target/usr/lib64/libcrypto.a \
    /target/usr/lib64/libssl.a \
    /usr/local/lib64/

COPY --from=openssl_image \
    /target/usr/include/openssl \
    /usr/local/include/openssl

COPY --from=openssl_image \
    /target/usr/lib64/pkgconfig \
    /usr/local/lib64/pkgconfig

RUN sed -i \
        -e 's|^prefix=/usr$|prefix=/usr/local|' \
        -e 's|/usr/lib/x86_64-linux-gnu/libz\.a|-lz|g' \
        -e 's|/usr/lib/x86_64-linux-gnu/libzstd\.a|-lzstd|g' \
        /usr/local/lib64/pkgconfig/*.pc


COPY --from=src_image /src/ /src/

COPY debian/rsyslog.service /src/rsyslog/debian/rsyslog.service
