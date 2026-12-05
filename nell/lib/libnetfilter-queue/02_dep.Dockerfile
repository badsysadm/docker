ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=libnetfilter-queue
ARG VERSION=1.0.5
ARG LIBMNL_VERSION=1.0.5
ARG LIBNFNETLINK_VERSION=1.0.2

FROM ${REGISTRY}/src/lib/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/lib/libmnl:${LIBMNL_VERSION} AS libmnl_image
FROM ${REGISTRY}/bin/lib/libnfnetlink:${LIBNFNETLINK_VERSION} AS libnfnetlink_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=libmnl_image /target/usr/include/ /usr/local/include/
COPY --from=libmnl_image /target/usr/lib/libmnl.a /usr/local/lib/libmnl.a
COPY --from=libmnl_image /target/usr/lib/pkgconfig/libmnl.pc /usr/local/lib/pkgconfig/libmnl.pc
COPY --from=libnfnetlink_image /target/usr/include/ /usr/local/include/
COPY --from=libnfnetlink_image /target/usr/lib/libnfnetlink.a /usr/local/lib/libnfnetlink.a
COPY --from=libnfnetlink_image /target/usr/lib/pkgconfig/libnfnetlink.pc /usr/local/lib/pkgconfig/libnfnetlink.pc

COPY --from=src_image /src/ /src/
