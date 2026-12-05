ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=nano
ARG VERSION=9.2

FROM ${REGISTRY}/dep/usr/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/nano

RUN find . -type f \( -name "configure" -o -name "Makefile.in" -o -name "aclocal.m4" \) -exec touch {} +
RUN ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --disable-nls \
    LDFLAGS="-L/usr/local/lib -static-libgcc" \
    NCURSESW_CFLAGS="-I/usr/local/include" \
    NCURSESW_LIBS="-L/usr/local/lib -Wl,-Bstatic -lncursesw -Wl,-Bdynamic"

RUN make -j$(nproc)
RUN make install DESTDIR=/src/target

RUN install -D -m 0644 -t /src/target/usr/share/nano-syntax-highlighting \
    /src/nano-syntax-highlighting/*.nanorc

RUN mkdir -p /src/target/etc && \
    printf '\ninclude "/usr/share/nano-syntax-highlighting/*.nanorc"\n' >> /src/target/etc/nanorc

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
LABEL org.opencontainers.image.description="GNU nano text editor"

COPY --from=build /src/target/ /target/
