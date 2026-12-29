ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-coreutils
ARG VERSION=9.4

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
ENV CC="gcc" CXX="g++" CFLAGS="-O2 -fPIC" LDFLAGS="-static" MAKEINFO=true
ENV FORCE_UNSAFE_CONFIGURE=1
RUN ./configure --build=x86_64-linux-musl --prefix=/usr --disable-nls --without-selinux --disable-acl --disable-xattr --without-gmp
RUN make -j1 MAKEINFO=true
RUN make -j1 MAKEINFO=true install DESTDIR=/src/target
RUN rm -rf /src/target/usr/share/doc /src/target/usr/share/man /src/target/usr/share/info

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build coreutils for the temporary GNU build environment"

COPY --from=build /src/target/ /target/
