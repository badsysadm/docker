ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=pam
ARG VERSION=1.7.2

ARG AUDIT_VERSION=4.2.1
ARG LIBCAP_NG_VERSION=0.8.5

FROM ${REGISTRY}/src/system/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/security/audit:${AUDIT_VERSION} AS audit_image
FROM ${REGISTRY}/bin/lib/libcap-ng:${LIBCAP_NG_VERSION} AS libcap_ng_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=audit_image /target/usr/include/ /usr/include/
COPY --from=audit_image /target/usr/lib/libaudit.a /usr/lib/x86_64-linux-gnu/libaudit.a
COPY --from=audit_image /target/usr/lib/pkgconfig/audit.pc /usr/lib/pkgconfig/audit.pc

COPY --from=libcap_ng_image /target/usr/include/ /usr/include/
COPY --from=libcap_ng_image /target/usr/lib/libcap-ng.a /usr/lib/x86_64-linux-gnu/libcap-ng.a
COPY --from=libcap_ng_image /target/usr/lib/pkgconfig/libcap-ng.pc /usr/lib/pkgconfig/libcap-ng.pc

COPY --from=src_image /src/ /src/
