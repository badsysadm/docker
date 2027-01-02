ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=findutils
ARG VERSION=4.11.0

FROM ${REGISTRY}/dep/utils/${NAME}:${VERSION} AS dep_image
FROM ${REGISTRY}/distro/build:latest AS build

COPY --from=dep_image /src/ /src/
WORKDIR /src/findutils

RUN touch aclocal.m4 configure config.h.in \
    Makefile.in */Makefile.in */*/Makefile.in

RUN ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --sbindir=/sbin \
    --libdir=/usr/lib64 \
    --disable-nls

RUN make -j$(nproc) INFO_DEPS=
RUN make install DESTDIR=/src/target INFO_DEPS=
RUN rm -rf \
    /src/target/usr/share/man \
    /src/target/usr/share/info

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="GNU findutils binaries"

COPY --from=build /src/target/ /target/
