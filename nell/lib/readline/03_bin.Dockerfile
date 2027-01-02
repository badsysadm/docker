ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=readline
ARG VERSION=8.3.6

FROM ${REGISTRY}/dep/lib/${NAME}:${VERSION} AS build

WORKDIR /src/readline

RUN bash_cv_termcap_lib=libncursesw ./configure \
    --prefix=/usr \
    --libdir=/usr/lib \
    --enable-static \
    --enable-shared \
    --disable-install-examples \
    --with-curses \
    --with-shared-termcap-library=-lncursesw \
    CPPFLAGS="-I/opt/readline-deps/include" \
    CFLAGS="-O2 -fPIC -D_FORTIFY_SOURCE=3 -fstack-protector-strong -fstack-clash-protection -fcf-protection=full -ftrivial-auto-var-init=zero -ffunction-sections -fdata-sections" \
    LDFLAGS="-L/opt/readline-deps/lib -static-libgcc -Wl,--exclude-libs,libncursesw.a -Wl,-z,defs -Wl,-z,relro,-z,now -Wl,--gc-sections"

RUN make -j$(nproc)
RUN make install DESTDIR=/src/target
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
LABEL org.opencontainers.image.description="GNU Readline and History libraries"

COPY --from=build /src/target/ /target/
