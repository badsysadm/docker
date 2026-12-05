ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=rsyslog
ARG VERSION=8.2608.0

FROM ${REGISTRY}/dep/system/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build
ARG VERSION

WORKDIR /src/rsyslog

RUN find . -type f \( \
        -name "configure" \
        -o -name "Makefile.in" \
        -o -name "aclocal.m4" \
        -o -name "config.h.in" \
    \) -exec touch {} +

# CivetWeb is required by rsyslog imhttp as a PIC static archive.
RUN make -C /src/civetweb lib \
        WITH_CFLAGS="-I/usr/local/include -DNO_SSL_DL" && \
    install -Dm644 \
        /src/civetweb/include/civetweb.h \
        /usr/local/include/civetweb.h

RUN find /src/apr /src/apr-util /src/libxcrypt -type f \( \
        -name "configure" \
        -o -name "Makefile.in" \
        -o -name "aclocal.m4" \
        -o -name "config.h.in" \
    \) -exec touch {} +

RUN cd /src/libxcrypt && \
    CFLAGS="-O2 -fPIC" \
    ./configure \
        --prefix=/usr/local/static \
        --disable-shared \
        --enable-static && \
    make -j$(nproc) && \
    make install

RUN cd /src/apr && \
    CFLAGS="-O2 -fPIC" \
    CPPFLAGS="-I/usr/local/static/include" \
    LDFLAGS="-L/usr/local/static/lib" \
    LIBS="-lcrypt" \
    ./configure \
        --prefix=/usr/local/static \
        --disable-shared \
        --enable-static && \
    make -j$(nproc) && \
    make install

RUN cd /src/apr-util && \
    CFLAGS="-O2 -fPIC" \
    CPPFLAGS="-I/usr/local/static/include" \
    LDFLAGS="-L/usr/local/static/lib" \
    LIBS="-lcrypt" \
    ./configure \
        --prefix=/usr/local/static \
        --with-apr=/usr/local/static \
        --with-expat=/usr \
        --disable-shared \
        --enable-static && \
    make -j$(nproc) && \
    make install

RUN find /src/libfastjson -type f \( \
        -name "configure" \
        -o -name "Makefile.in" \
        -o -name "aclocal.m4" \
        -o -name "config.h.in" \
    \) -exec touch {} +

RUN cd /src/libfastjson && \
    CFLAGS="-O2 -fPIC" \
    ./configure \
        --disable-shared \
        --enable-static && \
    make -j$(nproc)

RUN mkdir -p /src/static-libs && \
    cp \
        /src/civetweb/libcivetweb.a \
        /usr/local/static/lib/libz.a \
        /usr/local/static/lib/libzstd.a \
        /usr/lib/x86_64-linux-gnu/libestr.a \
        /src/libfastjson/.libs/libfastjson.a \
        /usr/local/static/lib/libaprutil-1.a \
        /usr/local/static/lib/libapr-1.a \
        /usr/local/static/lib/libcrypt.a \
        /src/static-libs/

RUN PKG_CONFIG="pkg-config --static" \
    PKG_CONFIG_PATH="/usr/local/static/lib/pkgconfig:/usr/local/lib64/pkgconfig" \
    CURL_CFLAGS="-I/usr/local/include" \
    CURL_LIBS="-Wl,-Bstatic -Wl,--start-group \
        /usr/local/lib/libcurl.a \
        /usr/local/lib/libssh2.a \
        /usr/local/lib/libnghttp2.a \
        /usr/local/lib64/libssl.a \
        /usr/local/lib64/libcrypto.a \
        /usr/local/static/lib/libzstd.a \
        /usr/local/static/lib/libz.a \
        -Wl,--end-group -Wl,-Bdynamic -ldl -pthread" \
    APU_CFLAGS="$(/usr/local/static/bin/apu-1-config --includes)" \
    APU_LIBS="/src/static-libs/libaprutil-1.a /src/static-libs/libapr-1.a /src/static-libs/libcrypt.a" \
    CFLAGS="-I/usr/local/include" \
    CPPFLAGS="-I/usr/local/include" \
    LDFLAGS="-L/usr/local/static/lib -L/src/static-libs -L/usr/local/lib64 -Wl,--as-needed" \
    LIBS="-lssl -lcrypto -lz -lzstd" \
    ./configure \
        --prefix=/usr \
        --sbindir=/usr/sbin \
        --libdir=/usr/lib/x86_64-linux-gnu \
        --sysconfdir=/etc \
        --localstatedir=/var \
        --disable-libsystemd \
        --disable-imjournal \
        --disable-relp \
        --disable-rfc3195 \
        --disable-omruleset \
        --disable-libyaml \
        --disable-uuid \
        --disable-libgcrypt \
        --disable-liblogging-stdlog \
        --disable-fmhttp \
        --disable-fmhash \
        --disable-mmleefparse \
        --enable-imfile \
        --enable-imkubernetes \
        --enable-imhttp \
        --enable-omhttp \
        --disable-omotel \
        --disable-impstats-push \
        --disable-testbench \
        --disable-default-tests \
        --disable-imtcp-tests \
        --disable-imfile-tests \
        --disable-gnutls-tests \
        --disable-generate-man-pages

RUN make -j$(nproc)

RUN make install DESTDIR=/src/target

RUN install -Dm644 \
        debian/rsyslog.service \
        /src/target/usr/lib/systemd/system/rsyslog.service && \
    install -d -m755 \
        /src/target/etc/rsyslog.d \
        /src/target/var/lib/rsyslog

RUN find /src/target -type f -name '*.la' -delete && \
    rm -rf \
        /src/target/usr/share/doc \
        /src/target/usr/share/man \
        /src/target/usr/share/info \
        /src/target/usr/share/locale

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="system and network logging daemon"

COPY --from=build /src/target/ /target/
