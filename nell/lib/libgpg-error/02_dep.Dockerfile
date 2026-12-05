ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=libgpg-error
ARG VERSION=1.61

FROM ${REGISTRY}/src/lib/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=src_image /src/ /src/
