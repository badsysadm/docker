ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=grep
ARG VERSION=3.12

FROM ${REGISTRY}/dep/utils/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/grep

RUN find . -type f \( -name "configure" -o -name "Makefile.in" -o -name "aclocal.m4" \) -exec touch {} +
RUN ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --libdir=/usr/lib64 \
    --disable-nls \
    LDFLAGS="-static-libgcc" \
    LIBS="-Wl,-Bstatic -lpcre2-8 -Wl,-Bdynamic"

RUN make -j$(nproc)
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
LABEL org.opencontainers.image.description="GNU grep text search utilities"

COPY --from=build /src/target/ /target/
