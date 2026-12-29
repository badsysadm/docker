ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-toolchain
ARG VERSION=15.2.0

FROM ${REGISTRY}/bin/bootstrap/bs-glibc:2.43 AS glibc-image
FROM ${REGISTRY}/bin/bootstrap/bs-linux-headers:6.9.1 AS linux-headers-image
FROM ${REGISTRY}/bin/bootstrap/bs-binutils:2.41 AS binutils-image
FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin:/bin:/tools/bin LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1
ENV CONFIG_SHELL=/bin/sh MAKEINFO=true
WORKDIR /tmp
WORKDIR /src/pkg
WORKDIR /src/build
RUN ../pkg/configure --prefix=/usr --build=x86_64-linux-gnu \
    --with-gmp=/native --with-mpfr=/native --with-mpc=/native \
    --enable-threads=posix --enable-shared --enable-bootstrap \
    --with-stage1-ldflags="-static-libgcc -static-libstdc++" \
    --with-boot-ldflags="-static-libgcc -static-libstdc++" \
    --enable-languages=c,c++ --disable-multilib \
    --disable-nls --disable-werror --disable-libsanitizer --disable-libquadmath \
    --disable-libgomp --disable-libssp --disable-libatomic --disable-libitm \
    --disable-libvtv --disable-lto --without-isl
RUN make -j1 bootstrap
RUN make -j1 install DESTDIR=/src/target
RUN ln -s gcc /src/target/usr/bin/cc
RUN rm -rf /src/target/usr/share/doc /src/target/usr/share/man /src/target/usr/share/info

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Self-hosted GNU C and C++ toolchain for Linux x86_64"

COPY --from=glibc-image /target/sysroot/ /target/
COPY --from=linux-headers-image /target/sysroot/ /target/
COPY --from=binutils-image /target/ /target/
COPY --from=build /src/target/ /target/
