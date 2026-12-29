ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=05-bs-simple-patch
ARG VERSION=1.0

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
RUN ["/usr/bin/M2-Mesoplanet", "--architecture", "amd64", "-f", "src/simple-patch.c", "-o", "/usr/bin/simple-patch"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Compile simple-patch with M2-Mesoplanet"

COPY --from=build /usr/ /target/usr/
COPY --from=build /steps/mes-0.28/build/ /target/steps/mes-0.28/build/
