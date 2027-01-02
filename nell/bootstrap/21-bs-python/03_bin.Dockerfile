ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=21-bs-python
ARG VERSION=3.11.17

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/tools:/usr/bin:/bin
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
ENV CC=gcc CFLAGS="-Os -g0 -ffunction-sections -fdata-sections" LDFLAGS="-static -Wl,--gc-sections -s"
ENV MAKE=/tools/make M4=/tools/m4
WORKDIR /tmp
WORKDIR /src/pkg
COPY build/Setup.local /src/pkg/Modules/Setup.local
RUN ./configure --prefix=/usr --build=x86_64-linux-musl \
    --without-ensurepip --without-static-libpython --without-doc-strings \
    --disable-test-modules
RUN make -j4 python
RUN make -j1 altbininstall DESTDIR=/src/target
COPY build/stdlib.list /src/stdlib.list
WORKDIR /src/pkg/Lib
RUN mkdir -p /src/target/usr/lib/python3.11/lib-dynload && \
    while read -r file; do \
        install -D -m 644 "$file" "/src/target/usr/lib/python3.11/$file" || exit 1; \
    done < /src/stdlib.list

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build minimal static CPython for glibc generators"

COPY --from=build /src/target/usr/bin/python3.11 /target/usr/bin/python3
COPY --from=build /src/target/usr/lib/python3.11/ /target/usr/lib/python3.11/
