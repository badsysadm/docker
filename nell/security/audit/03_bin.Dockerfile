ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=audit
ARG VERSION=4.2.1

FROM ${REGISTRY}/dep/security/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/audit

# Pass libcap-ng as a static linker dependency so it is not stored
# as a nested archive member inside libaudit.a.
RUN sed -i \
    's|CAPNG_LDADD=-lcap-ng|CAPNG_LDADD="-Xlinker -Bstatic -lcap-ng -Xlinker -Bdynamic"|' \
    m4/cap-ng.m4
RUN autoreconf -f -i

RUN ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --runstatedir=/run \
    --libdir=/usr/lib \
    --enable-static \
    --enable-shared \
    --with-libcap-ng=yes \
    --disable-zos-remote \
    --without-python3 \
    --without-golang \
    LDFLAGS="-static-libgcc"

# Link executables against libtool static archives while retaining
# both static and shared variants of the installed libraries.
RUN make -j$(nproc) \
    LDFLAGS="-static-libgcc -static-libtool-libs"
RUN make install DESTDIR=/src/target

RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info \
    /src/target/usr/lib/x86_64-linux-gnu/*.la

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Linux Audit userspace daemon, tools and static libraries"

COPY --from=build /src/target/ /target/
