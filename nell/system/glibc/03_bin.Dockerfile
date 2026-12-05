ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=glibc
ARG VERSION=2.44

FROM ${REGISTRY}/dep/system/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build
ARG VERSION

WORKDIR /src/glibc/build
RUN ../configure --prefix=/usr
RUN make -j$(nproc)
RUN make install DESTDIR=/src/target

ARG LOCALES="C.UTF-8/UTF-8 en_US.UTF-8/UTF-8 ru_RU.UTF-8/UTF-8 de_DE.UTF-8/UTF-8 fr_FR.UTF-8/UTF-8 es_ES.UTF-8/UTF-8 kk_KZ.UTF-8/UTF-8 uk_UA.UTF-8/UTF-8 tr_TR.UTF-8/UTF-8"
RUN echo "SUPPORTED-LOCALES=\\" > ../localedata/SUPPORTED && \
    for loc in ${LOCALES}; do echo "$loc \\" >> ../localedata/SUPPORTED; done
RUN make localedata/install-locale-files DESTDIR=/src/target

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="glibc bundle"
COPY --from=build /src/target/ /target/
