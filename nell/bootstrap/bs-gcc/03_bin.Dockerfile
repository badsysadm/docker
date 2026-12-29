ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gcc
ARG VERSION=15.2.0

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
ENV CC=x86_64-linux-gnu-gcc CXX=x86_64-linux-gnu-g++ CC_FOR_BUILD=gcc
ENV AR=x86_64-linux-gnu-ar RANLIB=x86_64-linux-gnu-ranlib
ENV CC_FOR_TARGET=x86_64-linux-gnu-gcc CXX_FOR_TARGET=x86_64-linux-gnu-g++
ENV AR_FOR_TARGET=x86_64-linux-gnu-ar RANLIB_FOR_TARGET=x86_64-linux-gnu-ranlib
ENV CC="x86_64-linux-gnu-gcc" CXX="x86_64-linux-gnu-g++" LDFLAGS="-static-libgcc -static-libstdc++" MAKEINFO=true
WORKDIR /src/build
RUN ../pkg/configure --prefix=/usr --build=x86_64-linux-musl --host=x86_64-linux-gnu \
    --target=x86_64-linux-gnu --with-build-sysroot=/sysroot --enable-shared \
    --enable-threads=posix --with-gmp=/native --with-mpfr=/native --with-mpc=/native \
    --enable-languages=c,c++ --disable-bootstrap --disable-multilib \
    --disable-nls --disable-werror --disable-libsanitizer --disable-libquadmath \
    --disable-libgomp --disable-libssp --disable-libatomic --disable-libitm \
    --disable-libvtv --disable-lto --without-isl
RUN make -j1 MAKEINFO=true
RUN make -j1 MAKEINFO=true install DESTDIR=/src/target
RUN rm -rf /src/target/usr/share/doc /src/target/usr/share/man /src/target/usr/share/info
RUN ln -s gcc /src/target/usr/bin/cc

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build native GCC, G++ and target runtime libraries"

COPY --from=build /src/target/ /target/
