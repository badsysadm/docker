ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=kbd
ARG VERSION=2.10.0

FROM ${REGISTRY}/dep/usr/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/kbd

RUN ./configure \
    --prefix=/usr \
    --disable-vlock \
    --disable-nls \
    --disable-tests \
    --disable-compress

RUN touch aclocal.m4 && \
    touch configure config.h.in && \
    find . -type f -name "Makefile.in" -exec touch {} + && \
    ./config.status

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
LABEL org.opencontainers.image.description="Linux keyboard and console utilities"

COPY --from=build /src/target/ /target/
