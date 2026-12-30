ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=10-bs-binutils
ARG VERSION=2.30

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/tools:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
ENV CC=tcc AR="tcc -ar" CFLAGS=-O2 MAKEINFO=true
ENV lt_cv_sys_max_cmd_len=32768
WORKDIR /tmp
WORKDIR /src/pkg
RUN ./configure --prefix=/usr --build=x86_64-linux-musl \
    --disable-nls --disable-intl --disable-plugins --disable-dependency-tracking \
    --enable-deterministic-archives --with-sysroot=
RUN make -j4 MAKEINFO=true all-gas configure-binutils configure-ld
RUN make -j4 -C binutils ar ranlib nm-new objdump readelf
RUN make -j4 -C ld MAKEINFO=true tooldir=/usr
RUN install -D gas/as-new /src/target/usr/bin/as && \
    install -D ld/ld-new /src/target/usr/bin/ld && \
    install -D binutils/nm-new /src/target/usr/bin/nm && \
    install binutils/ar binutils/ranlib binutils/objdump binutils/readelf /src/target/usr/bin/

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build GNU Binutils for the GCC bootstrap with TinyCC"

COPY --from=build /src/target/ /target/
