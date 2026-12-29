ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-bash
ARG VERSION=5.2.15

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
ENV CC="gcc" CFLAGS="-O2 -fPIC" LDFLAGS="-static" MAKEINFO=true
RUN ./configure --build=x86_64-linux-musl --prefix=/usr --disable-nls --without-bash-malloc --disable-readline --enable-static-link
RUN make -j1 MAKEINFO=true
RUN make -j1 MAKEINFO=true install
RUN rm -rf /usr/share/doc /usr/share/man /usr/share/info
RUN install /usr/bin/bash /bin/sh && ln -sf bash /usr/bin/sh

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build a static Bash for configure scripts"

COPY --from=build /usr/ /target/usr/
COPY --from=build /bin/sh /target/bin/sh
