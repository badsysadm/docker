ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=11-bs-gmp
ARG VERSION=6.2.1

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/tools:/usr/bin:/bin
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
COPY debian/patches/ /src/patches/
RUN ["/tools/patch", "/src/patches/_build.patch"]
ENV CC=tcc LD=tcc AR="tcc -ar" RANLIB=true
ENV CFLAGS="-O2 -fPIC" LDFLAGS="-static" MAKEINFO=true
RUN ./configure --build=x86_64-linux-musl --prefix=/usr --disable-shared --enable-static --disable-assembly
RUN make -j4 MAKEINFO=true
RUN make -j1 MAKEINFO=true install
RUN rm -rf /usr/share/doc /usr/share/man /usr/share/info

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build static GMP for gcc"

COPY --from=build /usr/ /target/usr/
COPY --from=build /bin/ /target/bin/
