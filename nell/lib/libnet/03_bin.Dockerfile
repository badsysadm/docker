ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=libnet
ARG VERSION=1.3

FROM ${REGISTRY}/dep/lib/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/libnet

RUN ./autogen.sh

RUN ./configure \
    --prefix=/usr \
    --libdir=/usr/lib \
    --enable-static \
    --enable-shared \
    --with-pic \
    --disable-doxygen-doc \
    CFLAGS="-O2 -fPIC -ffunction-sections -fdata-sections" \
    LDFLAGS="-static-libgcc"

RUN make -j$(nproc)
RUN make install DESTDIR=/src/target

RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info
RUN rm -f /src/target/usr/lib/*.la

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Packet construction and injection library"

COPY --from=build /src/target/ /target/
