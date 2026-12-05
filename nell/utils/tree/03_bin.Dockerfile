ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=tree
ARG VERSION=2.3.2

FROM ${REGISTRY}/dep/utils/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/tree

RUN make -j$(nproc) \
    CFLAGS="-O2 -std=c11 -Wall -Wextra" \
    LDFLAGS="-static-libgcc"

RUN install -Dm755 tree /src/target/usr/bin/tree

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Directory tree listing utility"

COPY --from=build /src/target/ /target/
