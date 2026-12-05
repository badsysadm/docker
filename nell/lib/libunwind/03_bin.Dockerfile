ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=libunwind
ARG VERSION=1.8.3

FROM ${REGISTRY}/dep/lib/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/libunwind

RUN autoreconf -i

RUN ./configure \
    --prefix=/usr \
    --libdir=/usr/lib/x86_64-linux-gnu \
    --enable-static \
    --enable-shared \
    --with-pic \
    --enable-ptrace \
    --disable-minidebuginfo \
    --disable-tests \
    CFLAGS="-O2 -fPIC"

RUN make -j$(nproc)
RUN make install DESTDIR=/src/target
RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info \
    /src/target/usr/libexec/libunwind

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Portable stack unwinding libraries"

COPY --from=build /src/target/ /target/
