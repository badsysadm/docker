ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=coreutils
ARG VERSION=9.5

FROM ${REGISTRY}/dep/utils/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build
ARG VERSION
ARG FORCE_UNSAFE_CONFIGURE=1

WORKDIR /src/coreutils
RUN find . -type f \( -name "configure" -o -name "Makefile.in" -o -name "aclocal.m4" \) -exec touch {} +
RUN ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --disable-nls \
    --enable-single-binary=symlinks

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
LABEL org.opencontainers.image.description="GNU coreutils single binary"
COPY --from=build /src/target/ /target/
