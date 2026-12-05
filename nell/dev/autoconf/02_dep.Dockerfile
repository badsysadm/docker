ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=autoconf
ARG VERSION=2.73
ARG M4_VERSION=1.4.21

FROM ${REGISTRY}/src/dev/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/dev/m4:${M4_VERSION} AS m4_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=m4_image /target/usr/bin/m4 /usr/bin/m4
COPY --from=src_image /src/ /src/
