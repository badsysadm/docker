ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=cmake
ARG VERSION=4.5.1

FROM ${REGISTRY}/dep/dev/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/cmake

RUN mkdir build
WORKDIR /src/cmake/build

RUN PKG_CONFIG_PATH="/usr/local/lib/pkgconfig" \
    CFLAGS="-O2 -fPIC" \
    CXXFLAGS="-O2 -fPIC" \
    LDFLAGS="-static-libstdc++ -static-libgcc" \
    ../bootstrap \
    --prefix=/usr \
    --parallel=$(nproc) \
    --no-system-libs \
    -- \
    -DBUILD_TESTING=OFF \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DCMAKE_USE_OPENSSL=ON \
    -DOPENSSL_ROOT_DIR=/usr/local \
    -DOPENSSL_USE_STATIC_LIBS=ON \
    -DCMAKE_EXE_LINKER_FLAGS="-static-libstdc++ -static-libgcc" \
    -DCMAKE_C_STANDARD_LIBRARIES="/usr/local/lib/libz.a /usr/local/lib/libzstd.a" \
    -DCMAKE_CXX_STANDARD_LIBRARIES="/usr/local/lib/libz.a /usr/local/lib/libzstd.a" \
    -DSPHINX_HTML=OFF \
    -DSPHINX_MAN=OFF

RUN make -j$(nproc)
RUN make install DESTDIR=/src/target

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
LABEL org.opencontainers.image.description="CMake build tools including CTest and CPack"

COPY --from=build /src/target/ /target/
