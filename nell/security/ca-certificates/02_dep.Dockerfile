ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=ca-certificates
ARG VERSION=2026-11-05

FROM ${REGISTRY}/src/security/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=src_image /src/ /src/
