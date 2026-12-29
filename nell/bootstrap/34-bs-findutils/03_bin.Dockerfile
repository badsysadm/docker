ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=34-bs-findutils
ARG VERSION=4.2.33

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
COPY debian/patches /src/patches/
RUN patch -s -F0 -Np1 -i /src/patches/_build.patch
ENV CC="gcc" CFLAGS="-O2 -fPIC" LDFLAGS="-static" MAKEINFO=true
RUN ./configure --build=x86_64-linux-gnu --prefix=/usr --disable-nls
RUN make -j1 -C gnulib/lib && make -j1 -C lib && make -j1 -C find find
RUN install find/find /usr/bin/find

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build find for GCC bootstrap comparison"

COPY --from=build /usr/ /target/usr/
COPY --from=build /bin/sh /target/bin/sh
