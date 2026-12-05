ARG NAME=mc
ARG VERSION=4.8.33
ARG GLIB_VERSION=2.91.0
ARG NCURSES_VERSION=6.6
ARG ZLIB_VERSION=1.3.1

ARG LIBPCRE2_VERSION=10.49

FROM oci.badsysadm.local:80/src/tui/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/lib/libpcre2:${LIBPCRE2_VERSION} AS libpcre2_image
FROM oci.badsysadm.local:80/bin/lib/glib:${GLIB_VERSION} AS glib_image
FROM oci.badsysadm.local:80/bin/lib/ncurses:${NCURSES_VERSION} AS ncurses_image
FROM oci.badsysadm.local:80/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=glib_image /target/usr/include/glib-2.0/ /usr/local/include/glib-2.0/
COPY --from=glib_image /target/usr/lib/ /usr/local/lib/
RUN sed -i \
    -e 's|^prefix=.*|prefix=/usr/local|' \
    -e 's|^libdir=.*|libdir=/usr/local/lib|' \
    -e 's|^includedir=.*|includedir=/usr/local/include|' \
    /usr/local/lib/pkgconfig/glib-2.0.pc \
    /usr/local/lib/pkgconfig/gmodule-2.0.pc \
    /usr/local/lib/pkgconfig/gmodule-no-export-2.0.pc

COPY --from=ncurses_image /target/usr/include/ /usr/local/include/
COPY --from=ncurses_image /target/usr/lib/libncursesw.a /usr/local/lib/libncursesw.a
RUN mkdir -p /usr/local/include/ncursesw && \
    ln -s ../curses.h /usr/local/include/ncursesw/curses.h && \
    ln -s ../term.h /usr/local/include/ncursesw/term.h

RUN for lib in libe2p.a libpcre2-8.a; do \
        install -D "/usr/lib/x86_64-linux-gnu/$lib" "/usr/local/lib/$lib" || exit 1; \
    done

COPY --from=zlib_image /target/usr/include/zlib.h /usr/local/include/zlib.h
COPY --from=zlib_image /target/usr/include/zconf.h /usr/local/include/zconf.h
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/libz.a /usr/local/lib/libz.a

COPY --from=libpcre2_image /target/usr/include/ /usr/include/
COPY --from=libpcre2_image /target/usr/lib/libpcre2-8.a /usr/lib/x86_64-linux-gnu/libpcre2-8.a
COPY --from=libpcre2_image /target/usr/lib/libpcre2-posix.a /usr/lib/x86_64-linux-gnu/libpcre2-posix.a
COPY --from=libpcre2_image /target/usr/lib/pkgconfig/libpcre2-8.pc /usr/lib/pkgconfig/libpcre2-8.pc
COPY --from=libpcre2_image /target/usr/lib/pkgconfig/libpcre2-posix.pc /usr/lib/pkgconfig/libpcre2-posix.pc

COPY --from=src_image /src/ /src/
