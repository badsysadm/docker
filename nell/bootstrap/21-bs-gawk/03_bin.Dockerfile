ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=21-bs-gawk
ARG VERSION=5.4.1

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/tools:/usr/bin:/bin
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
ENV CC=gcc CFLAGS="-Os -g0 -ffunction-sections -fdata-sections" LDFLAGS="-static -Wl,--gc-sections -s"
ENV MAKEINFO=true MAKE=/tools/make M4=/tools/m4
WORKDIR /tmp
WORKDIR /src/pkg
RUN touch command.c awkgram.c awklib/stamp-eg
RUN ./configure --prefix=/usr --build=x86_64-linux-musl \
    --disable-nls --disable-mpfr --disable-pma --disable-extensions \
    --disable-dependency-tracking --without-readline
# GNU Make не передаёт -o через MAKEFLAGS вложенным вызовам.
ENV MAKE="/tools/make -o aclocal.m4 -o configure -o Makefile.in -o configh.in -o ../aclocal.m4 -o ../configure"
RUN ${MAKE} -j4
RUN ${MAKE} -j1 install DESTDIR=/src/target

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build static GNU awk for glibc generators"

COPY --from=build /src/target/usr/bin/gawk /target/usr/bin/gawk
