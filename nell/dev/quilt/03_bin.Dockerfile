ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=quilt
ARG VERSION=0.69

FROM ${REGISTRY}/dep/dev/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/quilt

# quilt is primarily a Bash script suite; retain upstream entrypoints and
# installed runtime helpers rather than converting scripts into PAR binaries.
RUN autoconf && \
    ./configure --prefix=/usr --disable-nls

RUN make -j$(nproc) && \
    make install BUILD_ROOT=/src/target && \
    test -f /src/target/usr/bin/quilt && \
    test -d /src/target/usr/share/quilt

# Remove documentation only; retain upstream runtime files and completions.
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
LABEL org.opencontainers.image.description="Quilt patch stack management tools"

COPY --from=build /src/target/ /target/
