ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=dpkg-cvecheck
ARG VERSION=0.1.0

FROM ${REGISTRY}/src/dev/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/get/dep:latest AS build
ARG VERSION

COPY --from=src_image /src/ /src/
WORKDIR /src/dpkg-cvecheck
COPY debian/ ./debian/
RUN sed -i "1s/@VERSION@/${VERSION}/" debian/changelog

RUN apt-get -qq update && \
    mk-build-deps --install --remove \
        --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' \
        debian/control

RUN make build
