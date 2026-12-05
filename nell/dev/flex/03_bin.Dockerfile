ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=flex
ARG VERSION=2.6.4

FROM ${REGISTRY}/dep/dev/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/flex

RUN ./autogen.sh

RUN ./configure \
    --prefix=/usr \
    --disable-nls \
    LDFLAGS="-static-libgcc" \
    LIBS="-Wl,-Bstatic -lm -Wl,-Bdynamic"

RUN make -C src -j$(nproc)
RUN make -C src install DESTDIR=/src/target

RUN ln -s flex /src/target/usr/bin/flex++ && \
    rm -f /src/target/usr/lib/libfl.la

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Fast lexical analyzer generator"

COPY --from=build /src/target/ /target/
