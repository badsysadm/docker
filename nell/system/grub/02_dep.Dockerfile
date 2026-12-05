ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=grub
ARG VERSION=2.14

ARG XZUTILS_VERSION=5.8.5

FROM ${REGISTRY}/src/system/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/utils/xzutils:${XZUTILS_VERSION} AS xzutils_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=xzutils_image /target/usr/include/ /usr/include/
COPY --from=xzutils_image /target/usr/lib/x86_64-linux-gnu/liblzma.a /usr/lib/x86_64-linux-gnu/liblzma.a
COPY --from=xzutils_image /target/usr/lib/x86_64-linux-gnu/pkgconfig/liblzma.pc /usr/lib/x86_64-linux-gnu/pkgconfig/liblzma.pc

COPY --from=src_image /src/ /src/
