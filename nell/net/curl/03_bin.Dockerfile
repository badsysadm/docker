ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=curl
ARG VERSION=8.23.0

FROM ${REGISTRY}/dep/net/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/curl

RUN cmake -S . -B build -G Ninja \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_PREFIX_PATH=/usr/local \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DCMAKE_C_FLAGS="-O2 -fPIC -ffunction-sections -fdata-sections" \
    -DCMAKE_SHARED_LINKER_FLAGS="-Wl,--gc-sections -Wl,--exclude-libs,ALL" \
    -DBUILD_SHARED_LIBS=ON \
    -DBUILD_STATIC_LIBS=ON \
    -DBUILD_STATIC_CURL=ON \
    -DCURL_USE_OPENSSL=ON \
    -DOPENSSL_USE_STATIC_LIBS=TRUE \
    -DOPENSSL_SSL_LIBRARY=/usr/local/lib64/libssl.a \
    -DOPENSSL_CRYPTO_LIBRARY=/usr/local/lib64/libcrypto.a \
    -DCURL_USE_LIBSSH2=ON \
    -DLIBSSH2_LIBRARY=/usr/local/lib/libssh2.a \
    -DUSE_NGHTTP2=ON \
    -DNGHTTP2_LIBRARY=/usr/local/lib/libnghttp2.a \
    -DCURL_ZLIB=ON \
    -DZLIB_LIBRARY=/usr/local/lib/libz.a \
    -DCURL_USE_LIBPSL=OFF \
    -DCURL_BROTLI=OFF \
    -DCURL_ZSTD=ON \
    -DZSTD_USE_STATIC_LIBS=TRUE \
    -DZSTD_INCLUDE_DIR=/usr/local/include \
    -DZSTD_LIBRARY=/usr/local/lib/libzstd.a \
    -DBUILD_TESTING=OFF \
    -DENABLE_CURL_MANUAL=OFF \
    -DBUILD_LIBCURL_DOCS=OFF \
    -DBUILD_MISC_DOCS=OFF \
    -DCMAKE_EXE_LINKER_FLAGS="-static-libgcc -Wl,--gc-sections -Wl,--exclude-libs,ALL" \
    -DCMAKE_C_STANDARD_LIBRARIES=/usr/local/lib/libzstd.a

RUN cmake --build build -j$(nproc)

RUN DESTDIR=/src/target cmake --install build

RUN install -D -m 0755 scripts/wcurl /src/target/usr/bin/wcurl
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
LABEL org.opencontainers.image.description="curl, libcurl and wcurl"

COPY --from=build /src/target/ /target/
