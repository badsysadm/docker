ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=grep
ARG VERSION=3.12

ARG LIBPCRE2_VERSION=10.49

FROM ${REGISTRY}/src/utils/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/lib/libpcre2:${LIBPCRE2_VERSION} AS libpcre2_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=libpcre2_image /target/usr/include/ /usr/include/
COPY --from=libpcre2_image /target/usr/lib/libpcre2-8.a /usr/lib/x86_64-linux-gnu/libpcre2-8.a
COPY --from=libpcre2_image /target/usr/lib/libpcre2-posix.a /usr/lib/x86_64-linux-gnu/libpcre2-posix.a
COPY --from=libpcre2_image /target/usr/lib/pkgconfig/libpcre2-8.pc /usr/lib/pkgconfig/libpcre2-8.pc
COPY --from=libpcre2_image /target/usr/lib/pkgconfig/libpcre2-posix.pc /usr/lib/pkgconfig/libpcre2-posix.pc

COPY --from=src_image /src/ /src/
