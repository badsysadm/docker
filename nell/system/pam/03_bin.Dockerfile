ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=pam
ARG VERSION=1.7.2

FROM ${REGISTRY}/dep/system/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build
ARG VERSION

WORKDIR /src/pam

RUN meson setup build \
    --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --sbindir=/sbin \
    --libdir=/usr/lib64 \
    -Dprefer_static=true \
    -Dselinux=disabled \
    -Dopenssl=disabled \
    -Dpam_userdb=disabled \
    -Ddocs=disabled \
    -Di18n=disabled \
    -Dexamples=false \
    -Dxtests=false

RUN ninja -C build
RUN DESTDIR=/src/target ninja -C build install

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Linux-PAM binaries and modules"

COPY --from=build /src/target/ /target/
