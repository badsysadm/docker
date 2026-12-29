ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-musl
ARG VERSION=1.2.5

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN CC="gcc -static" ./configure --host=x86_64-linux-musl --prefix=/usr --disable-shared --disable-wrapper
RUN make -j1 CROSS_COMPILE=
RUN make -j1 CROSS_COMPILE= install-libs install-headers

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build the full bootstrap libc using GCC"

COPY --from=build /usr/ /target/usr/
COPY --from=build /bin/sh /target/bin/sh
