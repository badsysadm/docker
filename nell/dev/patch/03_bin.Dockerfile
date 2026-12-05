ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=patch
ARG VERSION=2.8.1

FROM ${REGISTRY}/dep/dev/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/patch

RUN find . -type f \( -name "configure" -o -name "Makefile.in" -o -name "aclocal.m4" \) -exec touch {} +

RUN ./configure \
    --prefix=/usr \
    CPPFLAGS="-I/usr/local/include" \
    LDFLAGS="-static-libgcc -L/usr/local/lib -Wl,-Bstatic" \
    LIBS="-Wl,-Bdynamic"

RUN make -C lib -j$(nproc) && \
    make -C src -j$(nproc)
RUN install -Dm755 src/patch /src/target/usr/bin/patch

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="GNU Patch diff application utility"

COPY --from=build /src/target/ /target/
