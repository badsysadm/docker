ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=readline
ARG VERSION=8.3.6
ARG NCURSES_VERSION=6.6

FROM ${REGISTRY}/src/lib/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/lib/ncurses:${NCURSES_VERSION} AS ncurses_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=ncurses_image /target/usr/include/ /opt/readline-deps/include/
COPY --from=ncurses_image /target/usr/lib/libncursesw.a /opt/readline-deps/lib/libncursesw.a
COPY --from=src_image /src/ /src/
WORKDIR /src/readline
RUN for file in /src/patches/readline*; do patch -p0 < "$file" || exit 1; done
