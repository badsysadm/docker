ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=28-bs-musl-1.1.24
ARG VERSION=1.1.24

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN patch -s -Np1 -i /src/recipe/patches/makefile.patch && \
    patch -s -Np1 -i /src/recipe/patches/madvise_preserve_errno.patch
RUN cp /usr/include/mes/stdarg.h include/stdarg.h
COPY syscall.s /src/pkg/src/internal/x86_64/syscall_amd64.s
RUN rm -rf src/complex src/math/x86_64 src/fenv/x86_64 && rm src/string/x86_64/memset.s
COPY debian/patches /src/patches/
RUN patch -s -F0 -Np1 -i /src/patches/_build.patch
RUN CC=tcc ./configure --host=x86_64-linux-musl --prefix=/usr --disable-shared --disable-wrapper
RUN make -j1 CROSS_COMPILE= AR="tcc -ar" RANLIB=true
RUN make -j1 CROSS_COMPILE= AR="tcc -ar" RANLIB=true install-headers install-libs

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build static musl with Mes-hosted TinyCC"

COPY --from=build /usr/ /target/usr/
COPY --from=build /bin/sh /target/bin/sh
