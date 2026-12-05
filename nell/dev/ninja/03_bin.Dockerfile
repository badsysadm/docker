ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=ninja
ARG VERSION=1.13.2

FROM ${REGISTRY}/dep/dev/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/ninja

RUN LDFLAGS="-static-libstdc++ -static-libgcc \
    -Wl,-Bstatic -Wl,--whole-archive -lm \
    -Wl,--no-whole-archive -Wl,-Bdynamic" \
    python3 configure.py --bootstrap
RUN install -Dm755 ninja /src/target/usr/bin/ninja

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Ninja build system"

COPY --from=build /src/target/ /target/
