ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=acl
ARG VERSION=2.4.0

FROM ${REGISTRY}/dep/security/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build
ARG VERSION

WORKDIR /src/acl

RUN find . -type f \( \
        -name "configure" \
        -o -name "Makefile.in" \
        -o -name "aclocal.m4" \
        -o -name "config.h.in" \
    \) -exec touch {} +

RUN ./configure \
        --prefix=/usr \
        --libdir=/usr/lib/x86_64-linux-gnu \
        --enable-static \
        --enable-shared \
        --disable-nls

RUN make -j$(nproc) \
    LDFLAGS="-static-libgcc -Wl,-Bstatic" \
    LIBS="-Wl,-Bdynamic"

RUN rm -f chacl getfacl setfacl && \
    make -j$(nproc) chacl getfacl setfacl \
        LDFLAGS="-static-libgcc -Wl,-Bstatic -static-libtool-libs" \
        LIBS="-Wl,-Bdynamic"

RUN make install DESTDIR=/src/target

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
LABEL org.opencontainers.image.description="POSIX access control list utilities and library"

COPY --from=build /src/target/ /target/
