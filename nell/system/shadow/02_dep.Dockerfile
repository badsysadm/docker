ARG NAME=shadow
ARG VERSION=4.20.3

ARG ACL_VERSION=2.4.0
ARG AUDIT_VERSION=4.2.1

ARG LIBCAP_NG_VERSION=0.8.5
ARG PAM_VERSION=1.7.2

FROM oci.badsysadm.local:80/src/system/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/system/pam:${PAM_VERSION} AS pam_image
FROM oci.badsysadm.local:80/bin/lib/libcap-ng:${LIBCAP_NG_VERSION} AS libcap_ng_image
FROM oci.badsysadm.local:80/bin/security/acl:${ACL_VERSION} AS acl_image
FROM oci.badsysadm.local:80/bin/security/audit:${AUDIT_VERSION} AS audit_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"'

COPY --from=acl_image /target/usr/include/ /usr/include/
COPY --from=acl_image /target/usr/lib/x86_64-linux-gnu/libacl.a /usr/lib/x86_64-linux-gnu/libacl.a
COPY --from=acl_image /target/usr/lib/x86_64-linux-gnu/pkgconfig/libacl.pc /usr/lib/x86_64-linux-gnu/pkgconfig/libacl.pc

COPY --from=audit_image /target/usr/include/ /usr/include/
COPY --from=audit_image /target/usr/lib/libaudit.a /usr/lib/x86_64-linux-gnu/libaudit.a
COPY --from=audit_image /target/usr/lib/pkgconfig/audit.pc /usr/lib/pkgconfig/audit.pc

COPY --from=libcap_ng_image /target/usr/include/ /usr/include/
COPY --from=libcap_ng_image /target/usr/lib/libcap-ng.a /usr/lib/x86_64-linux-gnu/libcap-ng.a
COPY --from=libcap_ng_image /target/usr/lib/pkgconfig/libcap-ng.pc /usr/lib/pkgconfig/libcap-ng.pc

COPY --from=pam_image /target/usr/include/security/ /usr/include/security/
COPY --from=pam_image /target/usr/lib64/libpam*.so* /usr/lib/x86_64-linux-gnu/
COPY --from=pam_image /target/usr/lib64/pkgconfig/ /usr/lib/x86_64-linux-gnu/pkgconfig/
RUN sed -i 's|^libdir=.*|libdir=/usr/lib/x86_64-linux-gnu|' \
        /usr/lib/x86_64-linux-gnu/pkgconfig/pam*.pc

COPY --from=src_image /src/ /src/
