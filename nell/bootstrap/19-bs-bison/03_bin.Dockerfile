ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=19-bs-bison
ARG VERSION=3.8.2

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/tools:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
ENV CC=gcc CFLAGS="-O2 -g0" LDFLAGS=-static MAKEINFO=true
ENV MAKE=/tools/make M4=/tools/m4
WORKDIR /tmp
WORKDIR /src/pkg
RUN ./configure --build=x86_64-linux-musl --prefix=/usr --disable-nls --disable-dependency-tracking
RUN /tools/make -j4
RUN install -D src/bison /src/target/usr/bin/bison && \
    install -d /src/target/usr/share/bison/m4sugar /src/target/usr/share/bison/skeletons && \
    install -m 644 data/m4sugar/*.m4 /src/target/usr/share/bison/m4sugar/ && \
    install -m 644 data/skeletons/bison.m4 data/skeletons/c-skel.m4 data/skeletons/c.m4 \
        data/skeletons/c-like.m4 data/skeletons/yacc.c /src/target/usr/share/bison/skeletons/

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build static GNU Bison for the glibc plural expression parser"

COPY --from=build /src/target/ /target/
