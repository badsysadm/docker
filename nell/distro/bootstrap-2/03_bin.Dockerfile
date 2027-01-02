ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bootstrap-2
ARG VERSION=1.0

FROM ${REGISTRY}/dep/distro/${NAME}:${VERSION} AS build

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Draft x86_64 build environment from NELL distribution packages"

COPY --from=build /src/glibc/ /target/
COPY --from=build /src/binutils/ /target/
COPY --from=build /src/gcc/ /target/
COPY --from=build /src/bash/ /target/
COPY --from=build /src/bash/bin/bash /target/bin/sh
COPY --from=build /src/coreutils/ /target/
COPY --from=build /src/findutils/ /target/
COPY --from=build /src/diffutils/ /target/
COPY --from=build /src/grep/ /target/
COPY --from=build /src/sed/ /target/
COPY --from=build /src/gawk/ /target/
COPY --from=build /src/make/ /target/
COPY --from=build /src/patch/ /target/
COPY --from=build /src/m4/ /target/
COPY --from=build /src/bison/ /target/
