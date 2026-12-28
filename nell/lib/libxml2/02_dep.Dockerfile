ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=libxml2
ARG VERSION=2.15.4
ARG NCURSES_VERSION=6.6
ARG READLINE_VERSION=8.3.6
ARG ZLIB_VERSION=1.3.1

FROM ${REGISTRY}/src/lib/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/lib/ncurses:${NCURSES_VERSION} AS ncurses_image
FROM ${REGISTRY}/bin/lib/readline:${READLINE_VERSION} AS readline_image
FROM ${REGISTRY}/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=ncurses_image /target/usr/lib/libncursesw.a /opt/xml-deps/lib/libncursesw.a
COPY --from=readline_image /target/usr/include/readline/ /opt/xml-deps/include/readline/
COPY --from=readline_image /target/usr/lib/libreadline.a /opt/xml-deps/lib/libreadline.a
COPY --from=readline_image /target/usr/lib/libhistory.a /opt/xml-deps/lib/libhistory.a
COPY --from=zlib_image /target/usr/include/ /opt/xml-deps/include/
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/libz.a /opt/xml-deps/lib/libz.a

COPY --from=src_image /src/ /src/
