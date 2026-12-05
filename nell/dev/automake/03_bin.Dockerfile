ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=automake
ARG VERSION=1.19

FROM ${REGISTRY}/dep/dev/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/automake

RUN find . -type f \( -name "configure" -o -name "Makefile.in" -o -name "aclocal.m4" \) -exec touch {} +

RUN ./configure --prefix=/usr

RUN make -j$(nproc) MAKEINFO=true HELP2MAN=true
RUN make install DESTDIR=/src/target MAKEINFO=true HELP2MAN=true

RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="GNU Automake Makefile.in generator"

COPY --from=build /src/target/ /target/
