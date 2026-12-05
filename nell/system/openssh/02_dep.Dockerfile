ARG NAME=openssh
ARG VERSION=10.5p1

ARG AUDIT_VERSION=4.2.1
ARG ZLIB_VERSION=1.3.1
ARG ZSTD_VERSION=1.6.0
ARG OPENSSL_VERSION=3.6.5
ARG PAM_VERSION=1.7.2

FROM oci.badsysadm.local:80/src/system/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/system/pam:${PAM_VERSION} AS pam_image
FROM oci.badsysadm.local:80/bin/security/openssl:${OPENSSL_VERSION} AS openssl_image
FROM oci.badsysadm.local:80/bin/security/audit:${AUDIT_VERSION} AS audit_image
FROM oci.badsysadm.local:80/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM oci.badsysadm.local:80/bin/utils/zstd:${ZSTD_VERSION} AS zstd_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=openssl_image \
    /target/usr/lib64/libcrypto.a \
    /usr/local/lib64/
COPY --from=openssl_image \
    /target/usr/include/openssl \
    /usr/local/include/openssl

COPY --from=audit_image /target/usr/include/ /usr/include/
COPY --from=audit_image /target/usr/lib/libaudit.a /usr/lib/x86_64-linux-gnu/libaudit.a
COPY --from=audit_image /target/usr/lib/pkgconfig/audit.pc /usr/lib/pkgconfig/audit.pc

COPY --from=zlib_image /target/usr/include/ /usr/include/
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/libz.a /usr/lib/x86_64-linux-gnu/libz.a
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc /usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc

COPY --from=zstd_image /target/usr/include/ /usr/include/
COPY --from=zstd_image /target/usr/lib/libzstd.a /usr/lib/x86_64-linux-gnu/libzstd.a
COPY --from=zstd_image /target/usr/lib/pkgconfig/libzstd.pc /usr/lib/pkgconfig/libzstd.pc

COPY --from=pam_image /target/usr/include/security/ /usr/include/security/
COPY --from=pam_image /target/usr/lib64/libpam*.so* /usr/lib/x86_64-linux-gnu/
COPY --from=pam_image /target/usr/lib64/pkgconfig/ /usr/lib/x86_64-linux-gnu/pkgconfig/
RUN sed -i 's|^libdir=.*|libdir=/usr/lib/x86_64-linux-gnu|' \
        /usr/lib/x86_64-linux-gnu/pkgconfig/pam*.pc

COPY --from=src_image /src/ /src
