ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=15-bs-gcc-4.0.4
ARG VERSION=4.0.4

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
COPY debian/patches /src/patches/
RUN patch -s -F0 -Np1 -i /src/patches/_build.patch
# The seed musl printf uses TinyCC's variadic helper until GCC rebuilds musl.
RUN ar rc /usr/lib/libm.a
RUN cd /tmp && ar x /usr/lib/tcc/libtcc1.a va_list.o && ar rcs /usr/lib/libc.a va_list.o
RUN mkdir build && cd build && ln -s . build-x86_64-linux-gnu
RUN set -e; for part in libiberty libcpp gcc; do \
    mkdir "build/$part" && (cd "build/$part" && CC=tcc LDFLAGS=-static CFLAGS=-DHAVE_ALLOCA_H \
        "../../$part/configure" --prefix=/usr --libdir=/usr/lib \
        --build=x86_64-linux-gnu --host=x86_64-linux-gnu --target=x86_64-linux-gnu \
        --disable-shared --disable-multilib --disable-nls --program-transform-name=); done
RUN mkdir -p build/gcc/include && ln -s ../../../gcc/gsyslimits.h build/gcc/include/syslimits.h
RUN set -e; for part in libiberty libcpp gcc; do \
    make -j1 -C "build/$part" LIBGCC2_INCLUDES=-I/usr/include STMP_FIXINC= MAKEINFO=true; done
RUN mkdir -p /usr/lib/gcc/x86_64-linux-gnu/4.0.4/install-tools/include
RUN make -j1 INSTALL_HEADERS_DIR=install-headers-cp -C build/gcc install STMP_FIXINC= MAKEINFO=true
RUN rm -f /usr/lib/gcc/x86_64-linux-gnu/4.0.4/include/syslimits.h && cp gcc/gsyslimits.h /usr/lib/gcc/x86_64-linux-gnu/4.0.4/include/syslimits.h && \
    ln -sf gcc /usr/bin/cc && rm -rf /usr/share/info /usr/share/man

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build the first GNU C compiler using TinyCC"

COPY --from=build /usr/ /target/usr/
COPY --from=build /bin/ /target/bin/
