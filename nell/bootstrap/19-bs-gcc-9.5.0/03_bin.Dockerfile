ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=19-bs-gcc-9.5.0
ARG VERSION=9.5.0

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
RUN ar x /usr/lib/tcc/libtcc1.a && ar rcs /usr/lib/libgmp.a libtcc1.o alloca86_64.o va_list.o
ENV CC="gcc" CXX="g++" LDFLAGS="-static" MAKEINFO=true
WORKDIR /src/build
RUN ../pkg/configure --prefix=/usr --build=x86_64-linux-musl --disable-shared --with-specs='-static' --disable-threads \
    --enable-languages=c,c++ --disable-libstdcxx-pch --disable-bootstrap --disable-multilib \
    --disable-nls --disable-werror --disable-libsanitizer --disable-libquadmath \
    --disable-libgomp --disable-libssp --disable-libatomic --disable-libitm \
    --disable-libvtv --disable-lto --without-isl
RUN make -j1 MAKEOVERRIDES='MULTILIB_OSDIRNAMES=m64=../lib INSTALL_HEADERS_DIR=install-headers-cp' \
    MAKEINFO=true all-gcc all-target-libgcc all-target-libstdc++-v3
RUN make -j1 MAKEOVERRIDES='MULTILIB_OSDIRNAMES=m64=../lib INSTALL_HEADERS_DIR=install-headers-cp' \
    MAKEINFO=true install-gcc install-target-libgcc install-target-libstdc++-v3
RUN rm -rf /usr/share/info /usr/share/man /usr/share/doc

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build a C++14 compiler for native GCC"

COPY --from=build /usr/ /target/usr/
COPY --from=build /bin/ /target/bin/
