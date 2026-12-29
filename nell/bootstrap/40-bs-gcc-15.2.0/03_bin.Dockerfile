ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=40-bs-gcc-15.2.0
ARG VERSION=15.2.0

FROM ${REGISTRY}/bin/bootstrap/31-bs-binutils:2.30 AS binutils-image
FROM ${REGISTRY}/bin/bootstrap/33-bs-musl-1.2.5:1.2.5 AS musl-1-2-5-image
FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
COPY debian/patches /src/patches/
RUN patch -s -F0 -Np1 -i /src/patches/_build.patch
ENV CC=gcc CXX=g++ LDFLAGS=-static MAKEINFO=true
WORKDIR /src/build
RUN ../pkg/configure --prefix=/usr --libdir=/usr/lib --build=x86_64-linux-musl \
    --enable-threads=posix --disable-shared --enable-bootstrap \
    --with-specs='-static' --with-stage1-ldflags=-static --with-boot-ldflags=-static \
    --enable-languages=c,c++ --disable-multilib --disable-nls --disable-werror \
    --disable-libsanitizer --disable-libquadmath --disable-libgomp \
    --disable-libssp --disable-libatomic --disable-libitm --disable-lto --without-isl
RUN make -j1 INSTALL_HEADERS_DIR=install-headers-cp bootstrap
RUN make -j1 INSTALL_HEADERS_DIR=install-headers-cp install DESTDIR=/src/target
RUN ln -s gcc /src/target/usr/bin/cc
RUN rm -rf /src/target/usr/share/doc /src/target/usr/share/man /src/target/usr/share/info

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Bootstrap static GCC and G++ on x86_64 musl"

COPY --from=binutils-image /target/ /target/
COPY --from=musl-1-2-5-image /target/ /target/
COPY --from=build /src/target/ /target/
