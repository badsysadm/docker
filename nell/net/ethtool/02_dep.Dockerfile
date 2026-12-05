ARG NAME=ethtool
ARG VERSION=7.2

ARG LIBMNL_VERSION=1.0.5

FROM oci.badsysadm.local:80/src/net/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/lib/libmnl:${LIBMNL_VERSION} AS libmnl_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

RUN mkdir -p /usr/local/lib && \
    cp /usr/lib/x86_64-linux-gnu/libmnl.a /usr/local/lib/

COPY --from=libmnl_image /target/usr/include/libmnl/ /usr/include/libmnl/
COPY --from=libmnl_image /target/usr/lib/libmnl.a /usr/lib/x86_64-linux-gnu/libmnl.a
COPY --from=libmnl_image /target/usr/lib/pkgconfig/libmnl.pc /usr/lib/pkgconfig/libmnl.pc

COPY --from=src_image /src/ /src/
