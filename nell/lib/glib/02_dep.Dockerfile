ARG VERSION=2.84.4
ARG LIBPCRE2_VERSION=10.49
ARG ZLIB_VERSION=1.3.1

FROM oci.badsysadm.local:80/src/lib/glib:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/lib/libpcre2:${LIBPCRE2_VERSION} AS libpcre2_image
FROM oci.badsysadm.local:80/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=libpcre2_image /target/usr/include/ /usr/include/
COPY --from=libpcre2_image /target/usr/lib/libpcre2-8.a /usr/lib/libpcre2-8.a
COPY --from=libpcre2_image /target/usr/lib/pkgconfig/libpcre2-8.pc /usr/lib/pkgconfig/libpcre2-8.pc

COPY --from=zlib_image /target/usr/include/ /usr/include/
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/libz.a /usr/lib/x86_64-linux-gnu/libz.a
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc /usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc

RUN ln -sf libffi_pic.a /usr/lib/x86_64-linux-gnu/libffi.a

COPY --from=src_image /src/ /src/
