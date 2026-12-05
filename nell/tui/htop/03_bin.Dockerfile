ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=htop
ARG VERSION=3.5.3

FROM ${REGISTRY}/dep/tui/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/htop

RUN find . -type f \( -name "configure" -o -name "Makefile.in" -o -name "aclocal.m4" \) -exec touch {} +

RUN ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --enable-unicode \
    --disable-affinity \
    --enable-hwloc \
    --enable-capabilities \
    --disable-sensors \
    --disable-delayacct \
    --enable-backtrace=unwind-ptrace \
    --with-libunwind=yes \
    --disable-pcp \
    CURSES_CFLAGS="-I/usr/local/include" \
    CURSES_LIBS="-L/usr/local/lib -Wl,-Bstatic -lncursesw -Wl,-Bdynamic" \
    LDFLAGS="-L/usr/local/lib -static-libgcc" \
    LIBUNWIND_CFLAGS="-I/usr/local/include" \
    LIBUNWIND_LIBS="-Wl,-Bstatic -lunwind-ptrace -lunwind-generic -lunwind -Wl,-Bdynamic" \
    LIBS="-Wl,-Bstatic -Wl,--start-group -lcap -lhwloc -ludev -lnuma -lltdl -lxml2 -lunwind-ptrace -lunwind-generic -lunwind-x86_64 -lunwind -llzma -lz -lm -Wl,--end-group -Wl,-Bdynamic"

RUN make -j$(nproc)
RUN make install DESTDIR=/src/target
RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info \
    /src/target/usr/share/applications \
    /src/target/usr/share/pixmaps \
    /src/target/usr/share/icons

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Interactive process viewer"

COPY --from=build /src/target/ /target/
