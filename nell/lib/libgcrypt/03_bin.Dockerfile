ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=libgcrypt
ARG VERSION=1.12.4

FROM ${REGISTRY}/dep/lib/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/libgcrypt

RUN ./autogen.sh
RUN ./configure \
    --prefix=/usr \
    --libdir=/usr/lib \
    --enable-static \
    --enable-shared \
    --with-pic \
    --disable-doc \
    CFLAGS="-O2 -fPIC -ffunction-sections -fdata-sections" \
    LDFLAGS="-Wl,--gc-sections -Wl,-z,relro,-z,now"

RUN make -j$(nproc) mpicalc_LDADD=".libs/libgcrypt.a -lgpg-error"
RUN make install DESTDIR=/src/target
RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info \
    /src/target/usr/share/locale \
    /src/target/usr/share/gtk-doc && \
    find /src/target -type f -name '*.la' -delete

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="libgcrypt static and shared libraries"

COPY --from=build /src/target/ /target/
