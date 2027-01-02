ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=20-bs-bison
ARG VERSION=3.8.2

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/tools:/usr/bin:/bin
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
ENV CC=gcc CFLAGS="-O2 -g0" LDFLAGS=-static MAKEINFO=true
ENV MAKE=/tools/make M4=/tools/m4
WORKDIR /tmp
WORKDIR /src/pkg
RUN ./configure --build=x86_64-linux-musl --prefix=/usr --disable-nls --disable-dependency-tracking
# GNU Make не передаёт -o через MAKEFLAGS вложенным вызовам.
ENV MAKE="/tools/make -o aclocal.m4 -o configure -o Makefile.in -o lib/config.in.h -o doc/bison.info -o doc/bison.info.bak"
RUN ${MAKE} -j4
RUN ${MAKE} -j1 install DESTDIR=/src/target

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build static GNU Bison for the glibc plural expression parser"

COPY --from=build /src/target/usr/bin/ /target/usr/bin/
COPY --from=build /src/target/usr/lib/ /target/usr/lib/
COPY --from=build /src/target/usr/share/aclocal/ /target/usr/share/aclocal/
COPY --from=build /src/target/usr/share/bison/m4sugar/ /target/usr/share/bison/m4sugar/
COPY --from=build /src/target/usr/share/bison/skeletons/ /target/usr/share/bison/skeletons/
COPY --from=build /src/target/usr/share/bison/xslt/ /target/usr/share/bison/xslt/
COPY --from=build /src/target/usr/share/bison/bison-default.css /target/usr/share/bison/
