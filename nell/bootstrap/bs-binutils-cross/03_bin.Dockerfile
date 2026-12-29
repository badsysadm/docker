ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-binutils-cross
ARG VERSION=2.41

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
ENV MAKEINFO=true
WORKDIR /src/build
RUN LDFLAGS=-static ../pkg/configure --prefix=/cross --build=x86_64-linux-musl \
    --target=x86_64-linux-gnu --with-sysroot=/sysroot \
    --disable-nls --disable-werror --disable-gdb --disable-gdbserver \
    --disable-gprofng --disable-sim --disable-multilib --disable-shared \
    --enable-deterministic-archives --without-zstd
RUN make -j1 MAKEINFO=true
RUN make -j1 MAKEINFO=true install DESTDIR=/src/target
RUN rm -rf /src/target/cross/share/info /src/target/cross/share/man

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build GNU binutils targeting the glibc sysroot"

COPY --from=build /src/target/ /target/
