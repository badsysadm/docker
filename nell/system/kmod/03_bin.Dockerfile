ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=kmod
ARG VERSION=34.2

FROM ${REGISTRY}/dep/system/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/kmod

RUN PKG_CONFIG_PATH="/usr/local/lib64/pkgconfig:/usr/lib/pkgconfig:/usr/lib/x86_64-linux-gnu/pkgconfig" \
    meson setup build \
    --prefix=/usr \
    --sysconfdir=/etc \
    --bindir=/bin \
    --sbindir=/sbin \
    --libdir=/lib/x86_64-linux-gnu \
    -Ddefault_library=static \
    -Dprefer_static=true \
    -Dzstd=enabled \
    -Dxz=enabled \
    -Dzlib=enabled \
    -Dopenssl=enabled \
    -Dmanpages=false \
    -Dc_args="-I/usr/local/include" \
    -Dc_link_args="-static-libgcc -Wl,-Bstatic /usr/lib/x86_64-linux-gnu/libzstd.a /usr/lib/x86_64-linux-gnu/liblzma.a /usr/lib/x86_64-linux-gnu/libz.a /usr/local/lib64/libcrypto.a -pthread -Wl,-Bdynamic"

RUN ninja -C build
RUN DESTDIR=/src/target ninja -C build install

RUN cd /src/target/bin && \
    ln -sf kmod lsmod && \
    ln -sf kmod modprobe && \
    ln -sf kmod insmod && \
    ln -sf kmod rmmod && \
    ln -sf kmod depmod && \
    ln -sf kmod modinfo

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
LABEL org.opencontainers.image.description="kernel module tools"

COPY --from=build /src/target/ /target/
