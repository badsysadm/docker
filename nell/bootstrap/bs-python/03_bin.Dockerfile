ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-python
ARG VERSION=3.8.16

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN LDFLAGS=-static ./configure --prefix=/usr --build=x86_64-linux-musl --without-ensurepip --disable-shared
RUN make -j1 python
RUN install -D python /src/target/usr/bin/python3 && \
    mkdir -p /src/target/usr/lib/python3.8 && cp -r Lib/. /src/target/usr/lib/python3.8/
RUN rm -rf /src/target/usr/lib/python3.8/test /src/target/usr/lib/python3.8/idlelib

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Provide Python for glibc generators"

COPY --from=build /src/target/ /target/
