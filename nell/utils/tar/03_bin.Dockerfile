ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=tar
ARG VERSION=1.35

FROM ${REGISTRY}/dep/utils/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build
ARG FORCE_UNSAFE_CONFIGURE=1

WORKDIR /src/tar

COPY debian/patches /src/patches/
RUN patch -p0 < /src/patches/_build.patch

RUN autoreconf -f -i
RUN ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --disable-nls \
    --without-selinux \
    --with-gzip=gzip \
    --with-bzip2=bzip2 \
    --with-xz=xz \
    --with-lzma=lzma \
    --with-lzop=lzop \
    --with-zstd=zstd

RUN make -j$(nproc) V=1
RUN make install DESTDIR=/src/target

RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="GNU Tape Archiver"

COPY --from=build /src/target/ /target/
