ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=coreutils
ARG VERSION=9.13

FROM ${REGISTRY}/dep/utils/${NAME}:${VERSION} AS build
ARG FORCE_UNSAFE_CONFIGURE=1

WORKDIR /src/coreutils

RUN find . -type f \( -name "configure" -o -name "Makefile.in" -o -name "aclocal.m4" -o -name "config.hin" \) -exec touch {} +
RUN CFLAGS="-O2 -fPIC -ffunction-sections -fdata-sections" \
    LDFLAGS="-L/usr/local/lib64 -L/usr/local/lib -static-libgcc -Wl,--gc-sections -Wl,--exclude-libs,ALL" \
    LIBS="/usr/local/lib/libz.a /usr/local/lib/libzstd.a" \
    ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --disable-nls \
    --without-selinux \
    --enable-install-program=arch \
    --with-libgmp \
    --with-openssl=yes \
    --enable-single-binary=symlinks

RUN make -j$(nproc) SUBDIRS=. \
    LIB_ACL=/usr/local/lib/libacl.a \
    FILE_HAS_ACL_LIB=/usr/local/lib/libacl.a \
    LIB_XATTR=-l:libattr.a \
    LIB_CAP=-l:libcap.a \
    LIBGMP=-l:libgmp.a \
    LIB_CRYPTO=/usr/local/lib64/libcrypto.a
RUN make install SUBDIRS=. DESTDIR=/src/target
RUN rm -rf /src/target/usr/share

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="GNU coreutils single binary"

COPY --from=build /src/target/ /target/
