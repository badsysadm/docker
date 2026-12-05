ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=chrony
ARG VERSION=4.9

FROM ${REGISTRY}/dep/net/${NAME}:${VERSION} AS dep_image
FROM dep_image AS build
ARG VERSION
ARG SOURCE_DATE_EPOCH=946684800

WORKDIR /src/chrony

RUN SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH}" \
    LDFLAGS="$(pkg-config --static --libs gnutls)" ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --with-user=_chrony \
    --without-nss \
    --disable-readline \
    --enable-scfilter && \
    grep -q '^#define FEAT_NTS' config.h

# Preserve DNS/NSS support in glibc while linking external libraries statically.
# Upstream Makefile links: LDFLAGS, LIBS, then EXTRA_LIBS/EXTRA_CLI_LIBS.
RUN make -j$(nproc) \
    LDFLAGS="-static-libgcc -Wl,-Bstatic" \
    LIBS="$(pkg-config --static --libs nettle gnutls)" \
    EXTRA_LIBS="$(pkg-config --static --libs libcap libseccomp) -Wl,-Bdynamic -lm" \
    EXTRA_CLI_LIBS="-Wl,-Bdynamic -lm"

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
LABEL org.opencontainers.image.description="chronyd time synchronization daemon and chronyc client"

COPY --from=build /src/target/ /target/
