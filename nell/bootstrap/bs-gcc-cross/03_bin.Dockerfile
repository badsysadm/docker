ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gcc-cross
ARG VERSION=15.2.0

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
ENV CC="gcc" CXX="g++" LDFLAGS="-static" MAKEINFO=true
WORKDIR /src/build
RUN ../pkg/configure --build=x86_64-linux-musl --target=x86_64-linux-gnu \
    --prefix=/cross --with-sysroot=/sysroot --with-native-system-header-dir=/usr/include --without-headers --with-newlib --with-glibc-version=2.43 --disable-shared --disable-threads \
    --enable-languages=c,c++ --disable-bootstrap --disable-multilib \
    --disable-nls --disable-werror --disable-libsanitizer --disable-libquadmath \
    --disable-libgomp --disable-libssp --disable-libatomic --disable-libitm \
    --disable-libvtv --disable-lto --without-isl
RUN make -j1 MAKEINFO=true all-gcc all-target-libgcc
RUN make -j1 MAKEINFO=true install-gcc install-target-libgcc DESTDIR=/src/target
RUN rm -rf /src/target/cross/share/info /src/target/cross/share/man /src/target/cross/share/doc

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build GCC and freestanding libgcc before glibc"

COPY --from=build /src/target/ /target/
