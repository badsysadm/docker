ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=suricata
ARG VERSION=8.0.8

FROM ${REGISTRY}/dep/security/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/suricata
ENV CARGO_NET_OFFLINE=true
ENV CARGO_BUILD_OFFLINE=true
ENV RUSTFLAGS="-C debuginfo=0 -C link-arg=-static-libgcc"

RUN autoreconf -fvi

RUN PKG_CONFIG_PATH=/usr/local/lib/pkgconfig ac_cv_lib_unwind_unw_backtrace=no ./configure \
    --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --disable-unittests \
    --disable-gccmarch-native \
    --disable-python \
    --enable-nfqueue \
    --enable-nflog \
    --enable-ebpf \
    --enable-ebpf-build \
    --with-clang=/usr/bin/clang \
    --disable-af-xdp \
    --disable-dpdk \
    --disable-pfring \
    --enable-libmagic \
    --enable-geoip \
    CFLAGS="-O2 -fPIC -ffunction-sections -fdata-sections" \
    CPPFLAGS="-I/usr/local/include" \
    LDFLAGS="-L/usr/local/lib -static-libgcc -Wl,-z,relro,-z,now -Wl,--gc-sections -Wl,-Bstatic" \
    LIBS="-Wl,-Bstatic -Wl,--start-group \
    /usr/lib/x86_64-linux-gnu/libpcap.a \
    /usr/local/lib/libyaml.a \
    /usr/local/lib/libjansson.a \
    /usr/local/lib/libpcre2-8.a \
    /usr/local/lib/libbpf.a \
    /usr/local/lib/libelf.a /usr/local/lib/libzstd.a /usr/local/lib/libz.a \
    /usr/local/lib/libcap-ng.a \
    /usr/local/lib/libnet.a \
    /usr/local/lib/libnetfilter_log.a /usr/local/lib/libnetfilter_queue.a \
    /usr/local/lib/libnfnetlink.a /usr/local/lib/libmnl.a \
    /usr/local/lib/liblz4.a \
    /usr/lib/x86_64-linux-gnu/libmagic.a \
    /usr/local/lib/libmaxminddb.a \
    /usr/local/lib/libcrypto.a \
    /usr/local/lib/libxxhash.a \
    /usr/local/lib/libdbus-1.a \
    -lm -ldl -lpthread \
    -Wl,--end-group -Wl,-Bdynamic"

RUN make -j$(nproc)
RUN make install DESTDIR=/src/target
RUN make install-conf DESTDIR=/src/target

RUN install -d /src/target/usr/libexec/suricata/ebpf && \
    install -m 0644 ebpf/*.bpf /src/target/usr/libexec/suricata/ebpf/

# Only runtime artifacts and real configuration files belong in the bundle.
RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info \
    /src/target/usr/share/locale \
    /src/target/usr/lib/*.la \
    /src/target/usr/lib64/*.la

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Suricata network intrusion detection and prevention engine"

COPY --from=build /src/target/ /target/
