ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-binutils-2.30
ARG VERSION=2.30

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN set -e; for part in intl libiberty opcodes bfd binutils gas gprof ld zlib; do \
    (cd "$part" && CC=tcc LD=true AR="tcc -ar" RANLIB=true ./configure \
        --prefix=/usr --build=x86_64-linux-gnu --host=x86_64-linux-gnu \
        --target=x86_64-linux-gnu --program-prefix= --enable-64-bit-bfd \
        --disable-nls --disable-werror --enable-deterministic-archives \
        --with-sysroot= lt_cv_sys_max_cmd_len=32768); done
RUN make -j1 -C bfd headers MAKEINFO=true
RUN set -e; for part in libiberty zlib bfd opcodes binutils gas ld; do \
    make -j1 -C "$part" tooldir=/usr CPPFLAGS=-DPLUGIN_LITTLE_ENDIAN MAKEINFO=true; done
RUN set -e; for part in binutils gas ld; do \
    make -j1 -C "$part" tooldir=/usr MAKEINFO=true install DESTDIR=/src/target; done
RUN rm -rf /src/target/usr/share/doc /src/target/usr/share/man /src/target/usr/share/info

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build GNU as, ld and ar with TinyCC"

COPY --from=build /src/target/ /target/
