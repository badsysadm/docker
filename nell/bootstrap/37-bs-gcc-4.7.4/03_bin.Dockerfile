ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=37-bs-gcc-4.7.4
ARG VERSION=4.7.4

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN set -e; for file in /src/recipe/patches/000[2-8]-*.patch; do patch -s -Np1 -i "$file"; done
RUN cp /src/config.sub ./config.sub
RUN touch gcc/configure
COPY debian/patches /src/patches/
RUN patch -s -F0 -Np1 -i /src/patches/_build.patch
ENV CC="gcc" LDFLAGS="-static" MAKEINFO=true
WORKDIR /src/build
RUN gcc_cv_libc_provides_ssp=yes gcc_cv_target_dl_iterate_phdr=yes ../pkg/configure --prefix=/usr --build=x86_64-linux-musl --disable-shared --with-specs='-static' --disable-build-with-cxx --disable-threads \
    --enable-languages=c,c++ --disable-bootstrap --disable-multilib \
    --disable-nls --disable-werror --disable-libsanitizer --disable-libquadmath \
    --disable-libgomp --disable-libssp --disable-libatomic --disable-libitm \
    --disable-libvtv --disable-lto --without-isl
RUN make -j1 INSTALL_HEADERS_DIR=install-headers-cp MAKEINFO=true all-gcc all-target-libgcc all-target-libstdc++-v3
RUN make -j1 INSTALL_HEADERS_DIR=install-headers-cp MAKEINFO=true install-gcc install-target-libgcc install-target-libstdc++-v3
RUN rm -rf /usr/share/info /usr/share/man /usr/share/doc

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build the first GNU C++ compiler with GCC in C mode"

COPY --from=build /usr/ /target/usr/
COPY --from=build /bin/sh /target/bin/sh
