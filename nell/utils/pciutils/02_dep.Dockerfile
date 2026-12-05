ARG NAME=pciutils
ARG VERSION=3.15.0

ARG LIBLZ4_VERSION=1.10.0
ARG OPENSSL_VERSION=3.6.5
ARG XZUTILS_VERSION=5.8.5
ARG ZSTD_VERSION=1.6.0
ARG SYSTEMD_VERSION=261
ARG ZLIB_VERSION=1.3.1
ARG UTIL_LINUX_VERSION=2.42.2

FROM oci.badsysadm.local:80/src/utils/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/utils/util-linux:${UTIL_LINUX_VERSION} AS util_linux_image
FROM oci.badsysadm.local:80/bin/system/systemd:${SYSTEMD_VERSION} AS systemd_image
FROM oci.badsysadm.local:80/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM oci.badsysadm.local:80/bin/lib/liblz4:${LIBLZ4_VERSION} AS liblz4_image
FROM oci.badsysadm.local:80/bin/security/openssl:${OPENSSL_VERSION} AS openssl_image
FROM oci.badsysadm.local:80/bin/utils/xzutils:${XZUTILS_VERSION} AS xzutils_image
FROM oci.badsysadm.local:80/bin/utils/zstd:${ZSTD_VERSION} AS zstd_image
FROM oci.badsysadm.local:80/dep/system/kmod:34.2 AS kmod_build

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

RUN archive="$(find build -name libkmod-internal.a -print -quit)" && \
    shared="$(find build -name libshared.a -print -quit)" && \
    test -n "$archive" && test -n "$shared" && \
    printf 'CREATE /src/libkmod.a\nADDLIB %s\nADDLIB %s\nSAVE\nEND\n' "$archive" "$shared" | ar -M && \
    objcopy \
        --redefine-sym memdup=kmod_memdup \
        --redefine-sym path_make_absolute_cwd=kmod_path_make_absolute_cwd \
        --redefine-sym mkdir_p=kmod_mkdir_p \
        /src/libkmod.a && \
    ranlib /src/libkmod.a

FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"'

COPY --from=kmod_build /src/libkmod.a \
    /usr/lib/x86_64-linux-gnu/libkmod.a
COPY --from=systemd_image \
    /target/usr/lib/x86_64-linux-gnu/libudev.a \
    /usr/lib/x86_64-linux-gnu/libudev.a

COPY --from=zlib_image /target/usr/include/ /usr/include/
COPY --from=zlib_image \
    /target/usr/lib/x86_64-linux-gnu/libz.a \
    /usr/lib/x86_64-linux-gnu/libz.a

COPY --from=liblz4_image /target/usr/include/ /usr/include/
COPY --from=liblz4_image /target/usr/lib/liblz4.a /usr/lib/x86_64-linux-gnu/liblz4.a
COPY --from=liblz4_image /target/usr/lib/pkgconfig/liblz4.pc /usr/lib/pkgconfig/liblz4.pc

COPY --from=openssl_image /target/usr/include/openssl/ /usr/include/openssl/
COPY --from=openssl_image /target/usr/lib64/libssl.a /usr/lib/x86_64-linux-gnu/libssl.a
COPY --from=openssl_image /target/usr/lib64/libcrypto.a /usr/lib/x86_64-linux-gnu/libcrypto.a

COPY --from=xzutils_image /target/usr/include/ /usr/include/
COPY --from=xzutils_image /target/usr/lib/x86_64-linux-gnu/liblzma.a /usr/lib/x86_64-linux-gnu/liblzma.a
COPY --from=xzutils_image /target/usr/lib/x86_64-linux-gnu/pkgconfig/liblzma.pc /usr/lib/x86_64-linux-gnu/pkgconfig/liblzma.pc

COPY --from=zstd_image /target/usr/include/ /usr/include/
COPY --from=zstd_image /target/usr/lib/libzstd.a /usr/lib/x86_64-linux-gnu/libzstd.a
COPY --from=zstd_image /target/usr/lib/pkgconfig/libzstd.pc /usr/lib/pkgconfig/libzstd.pc

COPY --from=util_linux_image /target/usr/include/blkid/ /usr/include/blkid/
COPY --from=util_linux_image /target/usr/lib/libblkid.a /usr/lib/x86_64-linux-gnu/libblkid.a
COPY --from=util_linux_image /target/usr/lib/pkgconfig/blkid.pc /usr/lib/pkgconfig/blkid.pc

COPY --from=src_image /src/ /src/
