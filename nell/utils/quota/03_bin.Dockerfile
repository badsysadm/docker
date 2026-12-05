ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=quota
ARG VERSION=4.11

FROM ${REGISTRY}/dep/utils/${NAME}:${VERSION} AS dep_image
FROM dep_image AS build
ARG VERSION

WORKDIR /src/quota

RUN find . -type f \( \
        -name "configure" \
        -o -name "Makefile.in" \
        -o -name "aclocal.m4" \
        -o -name "config.h.in" \
    \) -exec touch {} +

RUN ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --disable-nls \
    --disable-rpc \
    --disable-netlink \
    --disable-ldapmail \
    --disable-libwrap \
    --enable-ext2direct \
    LDFLAGS="-static-libgcc"

RUN make -j$(nproc) \
    quotacheck_LDADD="libquota.a \
      -Wl,-Bstatic \
      $(pkg-config --static --libs ext2fs com_err) \
      -Wl,-Bdynamic"
RUN make install DESTDIR=/src/target

RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info \
    /src/target/usr/share/locale

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Linux filesystem disk quota utilities"

COPY --from=build /src/target/ /target/
