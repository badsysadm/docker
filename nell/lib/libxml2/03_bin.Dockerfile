ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=libxml2
ARG VERSION=2.15.4

FROM ${REGISTRY}/dep/lib/${NAME}:${VERSION} AS build

WORKDIR /src/libxml2

RUN touch aclocal.m4 configure config.h.in && \
    find . -type f -name Makefile.in -exec touch {} +

RUN ./configure \
    --prefix=/usr \
    --libdir=/usr/lib \
    --enable-static \
    --enable-shared \
    --with-pic \
    --without-docs \
    --without-python \
    --with-zlib \
    --without-icu \
    --with-readline \
    --with-history \
    RDL_CFLAGS="-I/opt/xml-deps/include" \
    RDL_LIBS="-lreadline -lncursesw" \
    HISTORY_CFLAGS="-I/opt/xml-deps/include" \
    HISTORY_LIBS="-lhistory" \
    Z_CFLAGS="-I/opt/xml-deps/include" \
    Z_LIBS="-lz" \
    CFLAGS="-O2 -fPIC -D_FORTIFY_SOURCE=3 -fstack-protector-strong -fstack-clash-protection -fcf-protection=full -ftrivial-auto-var-init=zero -ffunction-sections -fdata-sections" \
    LDFLAGS="-L/opt/xml-deps/lib -static-libgcc -Wl,--exclude-libs,libz.a -Wl,-z,defs -Wl,-z,relro,-z,now -Wl,--gc-sections"

RUN make -j$(nproc) all-am LDADDS="-static libxml2.la"
RUN make install-am DESTDIR=/src/target && \
    make -C include install DESTDIR=/src/target
RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info
RUN rm -f /src/target/usr/lib/*.la

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="XML parsing library, xmllint and xmlcatalog"

COPY --from=build /src/target/ /target/
