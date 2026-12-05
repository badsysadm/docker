ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=dialog
ARG VERSION=1.3-20260721

FROM ${REGISTRY}/dep/usr/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/dialog

COPY debian/patches /src/patches/
RUN patch -p1 < /src/patches/_static-dialog.patch

RUN ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --bindir=/usr/bin \
    --libdir=/usr/lib \
    --mandir=/usr/share/man \
    --with-ncursesw \
    --enable-widec \
    --with-shared \
    --with-libtool \
    --disable-rpath-hack \
    CPPFLAGS="-I/usr/local/include" \
    LDFLAGS="-L/usr/local/lib -static-libgcc" \
    LIBS="-Wl,-Bstatic -lncursesw -Wl,-Bdynamic"
RUN make -j$(nproc)
RUN make install install-lib DESTDIR=/src/target
RUN find /src/target -name '*.la' -delete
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
LABEL org.opencontainers.image.description="dialog bundle"

COPY --from=build /src/target/ /target/
