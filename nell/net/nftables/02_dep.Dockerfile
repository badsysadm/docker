ARG NAME=nftables
ARG VERSION=1.1.7
ARG LIBNFTNL_VERSION=1.3.2

ARG LIBJANSSON_VERSION=2.14.1
ARG LIBMNL_VERSION=1.0.5

FROM oci.badsysadm.local:80/src/net/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/lib/libjansson:${LIBJANSSON_VERSION} AS libjansson_image
FROM oci.badsysadm.local:80/bin/lib/libmnl:${LIBMNL_VERSION} AS libmnl_image
FROM oci.badsysadm.local:80/bin/lib/libnftnl:${LIBNFTNL_VERSION} AS libnftnl_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=libnftnl_image /target/usr/ /usr/
COPY --from=libjansson_image /target/usr/include/ /usr/include/
COPY --from=libjansson_image /target/usr/lib/libjansson.a /usr/lib/x86_64-linux-gnu/libjansson.a
COPY --from=libjansson_image /target/usr/lib/pkgconfig/jansson.pc /usr/lib/pkgconfig/jansson.pc

COPY --from=libmnl_image /target/usr/include/libmnl/ /usr/include/libmnl/
COPY --from=libmnl_image /target/usr/lib/libmnl.a /usr/lib/x86_64-linux-gnu/libmnl.a
COPY --from=libmnl_image /target/usr/lib/pkgconfig/libmnl.pc /usr/lib/pkgconfig/libmnl.pc

COPY --from=src_image /src/ /src/
