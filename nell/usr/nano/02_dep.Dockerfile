ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=nano
ARG VERSION=9.2
ARG NCURSES_VERSION=6.6

FROM ${REGISTRY}/src/usr/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/lib/ncurses:${NCURSES_VERSION} AS ncurses_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=ncurses_image /target/usr/include/ /usr/local/include/
COPY --from=ncurses_image /target/usr/lib/ /usr/local/lib/

COPY --from=src_image /src/ /src/
