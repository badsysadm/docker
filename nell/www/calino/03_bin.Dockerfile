ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=calino
ARG VERSION=0.42.0

FROM ${REGISTRY}/dep/www/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build
ARG CALINO_SELF_HOSTED=true

COPY debian/patches /src/patches/
RUN git -C /src/calino apply /src/patches/_remove-product-metadata.patch
RUN git -C /src/calino apply /src/patches/_runtime-config.patch

WORKDIR /src/calino

RUN pnpm exec vite build

RUN mkdir -p /src/target/usr/share/calino
RUN cp -a /src/calino/dist/. /src/target/usr/share/calino/
COPY debian/config.json /src/target/usr/share/calino/config.json

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Static CalDAV and CardDAV web client"

COPY --from=build /src/target/ /target/
