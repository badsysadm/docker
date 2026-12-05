ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=debootstrap
ARG VERSION=1.0.145

FROM ${REGISTRY}/dep/dev/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/debootstrap
COPY patches/nell-inrelease-trailing-whitespace.patch /src/patches/nell-inrelease-trailing-whitespace.patch
COPY patches/nell-newest-debian-version.patch /src/patches/nell-newest-debian-version.patch
COPY patches/nell-normalize-package-list.patch /src/patches/nell-normalize-package-list.patch
COPY patches/nell-normalize-resolved-packages.patch /src/patches/nell-normalize-resolved-packages.patch
RUN patch -p1 < /src/patches/nell-inrelease-trailing-whitespace.patch
RUN patch -p1 < /src/patches/nell-newest-debian-version.patch
RUN patch -p1 < /src/patches/nell-normalize-package-list.patch
RUN patch -p1 < /src/patches/nell-normalize-resolved-packages.patch
RUN make install DESTDIR=/src/target

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="debootstrap shell scripts and runtime helpers"

COPY --from=build /src/target/ /target/
