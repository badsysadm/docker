ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-glibc
ARG VERSION=2.43

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
ENV MAKEINFO=true
WORKDIR /src/build
RUN BUILD_CC=gcc CC=x86_64-linux-gnu-gcc AR=x86_64-linux-gnu-ar \
    RANLIB=x86_64-linux-gnu-ranlib CFLAGS="-O2 -fPIC" \
    ../pkg/configure --prefix=/usr --libdir=/usr/lib --build=x86_64-linux-musl \
    --host=x86_64-linux-gnu --with-headers=/sysroot/usr/include \
    --disable-werror --disable-profile --disable-nscd \
    libc_cv_slibdir=/lib64 libc_cv_rtlddir=/lib64
RUN make -j1
RUN make -j1 install_root=/src/target/sysroot install
RUN rm -rf /src/target/sysroot/usr/share/info /src/target/sysroot/usr/share/man

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build glibc, dynamic loader, startup objects and development files"

COPY --from=build /src/target/ /target/
