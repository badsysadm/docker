ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=libtool
ARG VERSION=2.6.2

FROM ${REGISTRY}/dep/dev/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/libtool

RUN find . -type f \( -name "configure" -o -name "Makefile.in" -o -name "aclocal.m4" \) -exec touch {} +

RUN ./configure \
    --prefix=/usr \
    --enable-ltdl-install \
    --enable-static \
    --enable-shared \
    LDFLAGS="-static-libgcc"

# The release already contains generated Autotools files.  In particular,
# libltdl/Makefile.am must not trigger automake regeneration.
RUN touch libltdl/config-h.in libltdl/Makefile.am && \
    touch libltdl/Makefile.in libltdl/configure && \
    touch Makefile

RUN make -j$(nproc) MAKEINFO=true HELP2MAN=true
RUN make install DESTDIR=/src/target MAKEINFO=true HELP2MAN=true

RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info && \
    find /src/target -type f -name '*.la' -delete

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="GNU Libtool and libltdl"

COPY --from=build /src/target/ /target/
