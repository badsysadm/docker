ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=ncurses
ARG VERSION=6.6

FROM ${REGISTRY}/dep/lib/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/ncurses

COPY debian/patches /src/patches/
RUN patch -p1 < /src/patches/_static-progs.patch

RUN cf_cv_ar_flags=-crD CFLAGS="-O2 -fPIC" ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --bindir=/usr/bin \
    --libdir=/usr/lib \
    --without-manpages \
    --without-tests \
    --with-normal \
    --with-shared \
    --without-debug \
    --enable-widec \
    --enable-pc-files \
    --with-pkg-config-libdir=/usr/lib/pkgconfig \
    --enable-ext-colors \
    --enable-ext-mouse

RUN make -j$(nproc)
RUN make install DESTDIR=/src/target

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
LABEL org.opencontainers.image.description="ncurses libraries and terminal utilities"

COPY --from=build /src/target/ /target/
