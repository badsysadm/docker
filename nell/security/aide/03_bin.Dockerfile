ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=aide
ARG VERSION=0.19.4

FROM ${REGISTRY}/dep/security/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build
ARG VERSION

WORKDIR /src/aide

RUN find . -type f \( -name "configure" -o -name "Makefile.in" -o -name "aclocal.m4" \) -exec touch {} +

RUN ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --enable-static \
    --with-nettle \
    --without-gcrypt \
    --with-zlib \
    --with-posix-acl \
    --without-selinux \
    --with-xattr \
    --with-capabilities \
    --with-e2fsattrs \
    --without-curl \
    --without-audit \
    --without-locale

RUN make -j$(nproc)
RUN make install DESTDIR=/src/target

RUN rm -rf /src/target/usr/share

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="AIDE static bundle"

COPY --from=build /src/target/ /target/
