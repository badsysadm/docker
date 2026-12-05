ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=git
ARG VERSION=2.56.0

FROM ${REGISTRY}/dep/dev/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/git

RUN make -j$(nproc) \
    prefix=/usr \
    NO_RUST=YesPlease \
    NO_GETTEXT=YesPlease \
    NO_TCLTK=YesPlease \
    NO_PERL=YesPlease \
    NO_PYTHON=YesPlease \
    NO_EXPAT=YesPlease \
    NO_GITWEB=YesPlease \
    SKIP_DASHED_BUILT_INS=YesPlease \
    INSTALL_SYMLINKS=YesPlease \
    NO_INSTALL_HARDLINKS=YesPlease \
    CURL_CONFIG=/usr/local/bin/curl-config \
    CURL_CFLAGS=-I/usr/local/include \
    CURL_LDFLAGS="-Wl,-Bstatic -Wl,--start-group \
        /usr/local/lib/libcurl.a \
        /usr/local/lib/libssh2.a \
        /usr/local/lib/libnghttp2.a \
        /usr/local/lib64/libssl.a \
        /usr/local/lib64/libcrypto.a \
        /usr/local/lib/libzstd.a \
        /usr/local/lib/libz.a \
        -Wl,--end-group -Wl,-Bdynamic -ldl -pthread" \
    OPENSSLDIR=/usr/local \
    ZLIB_PATH=/usr/local \
    CFLAGS="-O2 -fPIC -ffunction-sections -fdata-sections -I/usr/local/include" \
    LDFLAGS="-L/usr/local/lib64 -L/usr/local/lib -static-libgcc -Wl,--gc-sections -Wl,--exclude-libs,ALL" \
    LIBS='$(filter-out %.o,$(GITLIBS)) -Wl,-Bstatic $(EXTLIBS) -lzstd -Wl,-Bdynamic'

RUN make install \
    prefix=/usr \
    DESTDIR=/src/target \
    NO_RUST=YesPlease \
    NO_GETTEXT=YesPlease \
    NO_TCLTK=YesPlease \
    NO_PERL=YesPlease \
    NO_PYTHON=YesPlease \
    NO_EXPAT=YesPlease \
    NO_GITWEB=YesPlease \
    SKIP_DASHED_BUILT_INS=YesPlease \
    INSTALL_SYMLINKS=YesPlease \
    NO_INSTALL_HARDLINKS=YesPlease \
    CURL_CONFIG=/usr/local/bin/curl-config \
    CURL_CFLAGS=-I/usr/local/include \
    CURL_LDFLAGS="-Wl,-Bstatic -Wl,--start-group \
        /usr/local/lib/libcurl.a \
        /usr/local/lib/libssh2.a \
        /usr/local/lib/libnghttp2.a \
        /usr/local/lib64/libssl.a \
        /usr/local/lib64/libcrypto.a \
        /usr/local/lib/libzstd.a \
        /usr/local/lib/libz.a \
        -Wl,--end-group -Wl,-Bdynamic -ldl -pthread" \
    OPENSSLDIR=/usr/local \
    ZLIB_PATH=/usr/local \
    CFLAGS="-O2 -fPIC -ffunction-sections -fdata-sections -I/usr/local/include" \
    LDFLAGS="-L/usr/local/lib64 -L/usr/local/lib -static-libgcc -Wl,--gc-sections -Wl,--exclude-libs,ALL" \
    LIBS='$(filter-out %.o,$(GITLIBS)) -Wl,-Bstatic $(EXTLIBS) -lzstd -Wl,-Bdynamic'

RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Git distributed version control system"

COPY --from=build /src/target/ /target/
