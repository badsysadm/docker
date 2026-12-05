ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=debootstrap
ARG VERSION=1.0.145

FROM ${REGISTRY}/src/dev/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/get/dep:latest AS build
ARG VERSION

WORKDIR /src/debootstrap
COPY --from=src_image /src/debootstrap/ /src/debootstrap/
COPY debian ./debian/
RUN sed -i "1s/@VERSION@/${VERSION}/" debian/changelog
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control
