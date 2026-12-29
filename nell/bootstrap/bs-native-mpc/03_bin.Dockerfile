ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-native-mpc
ARG VERSION=1.2.1

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
ENV CC=x86_64-linux-gnu-gcc CXX=x86_64-linux-gnu-g++ CC_FOR_BUILD=gcc
ENV AR=x86_64-linux-gnu-ar RANLIB=x86_64-linux-gnu-ranlib
RUN ./configure --prefix=/native --build=x86_64-linux-musl --host=x86_64-linux-gnu \
    --enable-static --disable-shared --with-pic --with-gmp=/native --with-mpfr=/native
RUN make -j1 MAKEINFO=true
RUN make -j1 MAKEINFO=true install DESTDIR=/src/target
RUN rm -rf /src/target/native/share/info /src/target/native/share/man

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build MPC for the glibc compiler"

COPY --from=build /src/target/ /target/
