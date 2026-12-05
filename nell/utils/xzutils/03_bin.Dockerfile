ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=xzutils
ARG VERSION=5.8.5

FROM ${REGISTRY}/dep/utils/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/xzutils

RUN cmake -B build \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DCMAKE_C_FLAGS="-O2 -fPIC -ffunction-sections -fdata-sections" \
    -DBUILD_SHARED_LIBS=OFF \
    -DXZ_NLS=OFF \
    -DXZ_DOC=OFF \
    -DXZ_DOXYGEN=OFF

RUN cmake --build build -j$(nproc)
RUN DESTDIR=/src/target cmake --install build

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
LABEL org.opencontainers.image.description="XZ and LZMA binaries and libs"

COPY --from=build /src/target/ /target/
