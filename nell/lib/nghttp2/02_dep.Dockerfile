ARG NAME=nghttp2
ARG VERSION=1.71.0

FROM oci.badsysadm.local:80/src/lib/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"'

COPY --from=src_image /src/ /src/
