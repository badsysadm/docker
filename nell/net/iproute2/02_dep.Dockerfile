ARG NAME=iproute2
ARG VERSION=7.2.0
ARG ELFUTILS_VERSION=0.196

ARG LIBBPF_VERSION=1.8.0
ARG LIBMNL_VERSION=1.0.5
ARG ZLIB_VERSION=1.3.1
ARG ZSTD_VERSION=1.6.0

FROM oci.badsysadm.local:80/src/net/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/lib/libbpf:${LIBBPF_VERSION} AS libbpf_image
FROM oci.badsysadm.local:80/bin/lib/libmnl:${LIBMNL_VERSION} AS libmnl_image
FROM oci.badsysadm.local:80/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM oci.badsysadm.local:80/bin/utils/zstd:${ZSTD_VERSION} AS zstd_image
FROM oci.badsysadm.local:80/bin/utils/elfutils:${ELFUTILS_VERSION} AS elfutils_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"'

COPY --from=elfutils_image /target/usr/include/ /usr/include/
COPY --from=elfutils_image /target/usr/lib/x86_64-linux-gnu/libelf.a /usr/lib/x86_64-linux-gnu/libelf.a
COPY --from=elfutils_image /target/usr/lib/x86_64-linux-gnu/pkgconfig/libelf.pc /usr/lib/x86_64-linux-gnu/pkgconfig/libelf.pc
COPY --from=libbpf_image /target/usr/include/bpf/ /usr/include/bpf/
COPY --from=libbpf_image /target/usr/lib/libbpf.a /usr/lib/x86_64-linux-gnu/libbpf.a
COPY --from=libbpf_image /target/usr/lib/pkgconfig/libbpf.pc /usr/lib/pkgconfig/libbpf.pc

COPY --from=libmnl_image /target/usr/include/libmnl/ /usr/include/libmnl/
COPY --from=libmnl_image /target/usr/lib/libmnl.a /usr/lib/x86_64-linux-gnu/libmnl.a
COPY --from=libmnl_image /target/usr/lib/pkgconfig/libmnl.pc /usr/lib/pkgconfig/libmnl.pc

COPY --from=zlib_image /target/usr/include/ /usr/include/
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/libz.a /usr/lib/x86_64-linux-gnu/libz.a
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc /usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc

COPY --from=zstd_image /target/usr/include/ /usr/include/
COPY --from=zstd_image /target/usr/lib/libzstd.a /usr/lib/x86_64-linux-gnu/libzstd.a
COPY --from=zstd_image /target/usr/lib/pkgconfig/libzstd.pc /usr/lib/pkgconfig/libzstd.pc

COPY --from=src_image /src/ /src
