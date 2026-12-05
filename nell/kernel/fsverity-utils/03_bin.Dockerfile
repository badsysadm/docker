ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=fsverity-utils
ARG VERSION=1.7

FROM ${REGISTRY}/dep/kernel/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/fsverity-utils

# Build the upstream CLI together with both library variants.
# Link crypto/compression dependencies statically, leaving libc dynamic.
RUN make -j$(nproc) \
    PREFIX=/usr LIBDIR=/usr/lib PKGCONF=false \
    CFLAGS="-O2 -fPIC -ffunction-sections -fdata-sections" \
    LDFLAGS="-static-libgcc -L/usr/lib -L/usr/lib64 -Wl,--gc-sections -Wl,--exclude-libs,ALL" \
    LDLIBS="-Wl,-Bstatic -lcrypto -lz -lzstd -Wl,-Bdynamic"

RUN make install \
    PREFIX=/usr LIBDIR=/usr/lib DESTDIR=/src/target \
    PKGCONF=false \
    CFLAGS="-O2 -fPIC -ffunction-sections -fdata-sections" \
    LDFLAGS="-static-libgcc -L/usr/lib -L/usr/lib64 -Wl,--gc-sections -Wl,--exclude-libs,ALL" \
    LDLIBS="-Wl,-Bstatic -lcrypto -lz -lzstd -Wl,-Bdynamic"

RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info \
    /src/target/usr/share/locale

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="fs-verity command-line utility and libfsverity"

COPY --from=build /src/target/ /target/
