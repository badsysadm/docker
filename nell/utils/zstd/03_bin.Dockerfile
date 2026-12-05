ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=zstd
ARG VERSION=1.6.0

FROM ${REGISTRY}/dep/utils/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/zstd

RUN make -j$(nproc) \
    CFLAGS="-O2 -fPIC -I/usr/local/include" \
    HAVE_ZLIB=1 \
    HAVE_LZMA=1 \
    HAVE_LZ4=0 \
    ZLIBLD=/usr/local/lib/libz.a \
    LZMALD=/usr/local/lib/liblzma.a

RUN make install \
    PREFIX=/usr \
    LIBDIR=/usr/lib \
    DESTDIR=/src/target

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
LABEL org.opencontainers.image.description="Zstandard compressor and compression library"

COPY --from=build /src/target/ /target/
