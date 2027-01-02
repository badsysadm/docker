ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=findutils
ARG VERSION=4.11.0

FROM ${REGISTRY}/distro/build:latest AS tools
FROM ${REGISTRY}/dep/utils/${NAME}:${VERSION} AS dep
FROM scratch AS build
COPY --from=tools /target/ /
COPY --from=dep /src/ /src/
ENV PATH=/usr/bin:/bin LC_ALL=C CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/findutils

RUN ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --sbindir=/sbin \
    --libdir=/usr/lib64 \
    --disable-nls

RUN make -j$(nproc)
RUN make install DESTDIR=/src/target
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
