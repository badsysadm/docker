ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=coreutils
ARG VERSION=9.13

FROM ${REGISTRY}/dep/utils/${NAME}:${VERSION} AS build
ARG FORCE_UNSAFE_CONFIGURE=1

WORKDIR /src/coreutils

RUN find . -type f \( -name "configure" -o -name "Makefile.in" -o -name "aclocal.m4" -o -name "config.hin" \) -exec touch {} +
RUN CFLAGS="-O2 -fPIC" \
    LDFLAGS="-L/usr/local/lib64 -L/usr/local/lib -static-libgcc" \
    LIBS="-Wl,-Bstatic -lz -lzstd -Wl,-Bdynamic" \
    ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --disable-nls \
    --with-libgmp \
    --with-openssl=yes \
    --enable-single-binary=symlinks

RUN make -j$(nproc) \
    LIBGMP="-Wl,-Bstatic -lgmp -Wl,-Bdynamic" \
    LIB_CRYPTO="-Wl,-Bstatic -lcrypto -Wl,-Bdynamic"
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
