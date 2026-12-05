ARG NAME=libpcre2
ARG VERSION=10.49
ARG ZLIB_VERSION=1.3.1

ARG BZIP2_VERSION=1.0.8

FROM oci.badsysadm.local:80/src/lib/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/lib/bzip2:${BZIP2_VERSION} AS bzip2_image
FROM oci.badsysadm.local:80/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=zlib_image /target/usr/include/ /usr/local/include/
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/libz.a /usr/local/lib/libz.a

COPY --from=bzip2_image /target/usr/include/bzlib.h /usr/include/bzlib.h
COPY --from=bzip2_image /target/usr/lib/libbz2.a /usr/lib/x86_64-linux-gnu/libbz2.a

COPY --from=src_image /src/ /src/
