ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=jq
ARG VERSION=1.8.2

FROM ${REGISTRY}/dep/utils/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/jq

RUN ./configure \
    --prefix=/usr \
    --disable-docs \
    --disable-shared \
    --enable-static \
    --with-oniguruma=builtin \
    LDFLAGS="-static-libgcc"

RUN make -j1
RUN install -D -m 0755 jq /src/target/usr/bin/jq

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Command-line JSON processor"

COPY --from=build /src/target/ /target/
