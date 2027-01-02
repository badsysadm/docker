ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=20-bs-glibc
ARG VERSION=2.44

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/tools:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
ENV MAKE=/tools/make M4=/tools/m4 AWK=awk
ENV BUILD_CC="gcc -static" CC="gcc -B/usr/bin/ -specs=/src/bootstrap/glibc.specs -mglibc" CXX=false
ENV CFLAGS="-O2 -g0"
WORKDIR /src/build
RUN ../pkg/configure --build=x86_64-linux-musl --host=x86_64-linux-gnu \
    --prefix=/usr --libdir=/usr/lib --with-headers=/src/target/usr/include \
    --disable-werror --disable-nscd --disable-mathvec --without-selinux \
    libc_cv_have_libgcc_s=no libc_cv_slibdir=/usr/lib libc_cv_rtlddir=/lib64
WORKDIR /src/pkg
RUN make -j4 objdir=/src/build build-programs=no no_deps=t lib
RUN make -j1 objdir=/src/build build-programs=no no_deps=t INSTALL_UNCOMPRESSED=yes install_root=/src/target install

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build a temporary GNU C Library sysroot with Linux UAPI headers"

COPY --from=build /src/target/usr/include/ /target/usr/include/
COPY --from=build /src/target/usr/lib/ /target/usr/lib/
COPY --from=build /src/target/lib64/ /target/lib64/
