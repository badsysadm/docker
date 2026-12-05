ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=procps
ARG VERSION=4.0.7

ARG NCURSES_VERSION=6.6

FROM ${REGISTRY}/src/utils/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/lib/ncurses:${NCURSES_VERSION} AS ncurses_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=ncurses_image /target/usr/include/ /usr/include/
COPY --from=ncurses_image /target/usr/lib/libncursesw.a /usr/lib/x86_64-linux-gnu/libncursesw.a
COPY --from=ncurses_image /target/usr/lib/pkgconfig/ncursesw.pc /usr/lib/pkgconfig/ncursesw.pc

COPY --from=src_image /src/ /src/
