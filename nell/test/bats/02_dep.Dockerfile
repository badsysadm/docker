ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bats
ARG VERSION=1.14.0

FROM ${REGISTRY}/src/test/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=src_image /src/ /src/
