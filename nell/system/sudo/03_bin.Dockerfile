ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=sudo
ARG VERSION=1.9.17p2

FROM ${REGISTRY}/dep/system/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build
ARG VERSION

WORKDIR /src/sudo

RUN mkdir -p /src/static-libs && \
    cp /usr/lib/x86_64-linux-gnu/libaudit.a \
       /usr/lib/x86_64-linux-gnu/libcap-ng.a \
       /src/static-libs/

COPY debian/patches /src/patches/
RUN patch -p1 < /src/patches/static-audit-deps.patch

RUN LDFLAGS="-L/src/static-libs -L/usr/lib64 -Wl,--as-needed" \
    ./configure \
        --prefix=/usr \
        --sysconfdir=/etc \
        --localstatedir=/var \
        --with-rundir=/run/sudo \
        --with-pam \
        --with-pam-login \
        --with-linux-audit \
        --with-logging=syslog \
        --with-logfac=authpriv \
        --enable-static-sudoers \
        --disable-shared-libutil \
        --enable-zlib=static \
        --disable-log-server \
        --disable-log-client \
        --disable-openssl \
        --disable-nls \
        --disable-rpath

RUN make -j$(nproc)
RUN make install DESTDIR=/src/target

RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/info \
    /src/target/usr/share/man

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="sudo privilege management utilities"

COPY --from=build /src/target/ /target/
