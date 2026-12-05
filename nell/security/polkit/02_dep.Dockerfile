ARG NAME=polkit
ARG VERSION=127

ARG LIBPCRE2_VERSION=10.49
ARG ZLIB_VERSION=1.3.1
ARG PAM_VERSION=1.7.2
ARG SYSTEMD_VERSION=261
ARG GLIB_VERSION=2.91.0

FROM oci.badsysadm.local:80/src/security/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/system/pam:${PAM_VERSION} AS pam_image
FROM oci.badsysadm.local:80/bin/system/systemd:${SYSTEMD_VERSION} AS systemd_image
FROM oci.badsysadm.local:80/bin/lib/glib:${GLIB_VERSION} AS glib_image
FROM oci.badsysadm.local:80/bin/lib/libpcre2:${LIBPCRE2_VERSION} AS libpcre2_image
FROM oci.badsysadm.local:80/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=pam_image \
    /target/usr/include/security \
    /usr/include/security

COPY --from=pam_image \
    /target/usr/lib64/libpam.so.0.85.1 \
    /usr/lib/x86_64-linux-gnu/libpam.so

COPY --from=systemd_image \
    /target/usr/include/systemd \
    /usr/include/systemd

COPY --from=systemd_image \
    /target/usr/lib/x86_64-linux-gnu/libsystemd.so.0.44.0 \
    /usr/lib/x86_64-linux-gnu/libsystemd.so

COPY --from=systemd_image \
    /target/usr/lib/x86_64-linux-gnu/pkgconfig/libsystemd.pc \
    /usr/lib/x86_64-linux-gnu/pkgconfig/libsystemd.pc

COPY --from=glib_image \
    /target/usr/include/ \
    /usr/include/

COPY --from=glib_image \
    /target/usr/lib/ \
    /usr/lib/

COPY --from=glib_image \
    /target/usr/bin/glib-mkenums \
    /target/usr/bin/glib-genmarshal \
    /usr/bin/

COPY --from=libpcre2_image /target/usr/include/ /usr/include/
COPY --from=libpcre2_image /target/usr/lib/libpcre2-8.a /usr/lib/x86_64-linux-gnu/libpcre2-8.a
COPY --from=libpcre2_image /target/usr/lib/libpcre2-posix.a /usr/lib/x86_64-linux-gnu/libpcre2-posix.a
COPY --from=libpcre2_image /target/usr/lib/pkgconfig/libpcre2-8.pc /usr/lib/pkgconfig/libpcre2-8.pc
COPY --from=libpcre2_image /target/usr/lib/pkgconfig/libpcre2-posix.pc /usr/lib/pkgconfig/libpcre2-posix.pc

COPY --from=zlib_image /target/usr/include/ /usr/include/
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/libz.a /usr/lib/x86_64-linux-gnu/libz.a
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc /usr/lib/x86_64-linux-gnu/pkgconfig/zlib.pc

COPY --from=src_image /src/ /src/
