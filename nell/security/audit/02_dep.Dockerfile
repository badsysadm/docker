ARG NAME=audit
ARG VERSION=4.2.1

ARG LIBCAP_NG_VERSION=0.8.5

FROM oci.badsysadm.local:80/src/security/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/lib/libcap-ng:${LIBCAP_NG_VERSION} AS libcap_ng_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=libcap_ng_image /target/usr/include/ /usr/include/
COPY --from=libcap_ng_image /target/usr/lib/libcap-ng.a /usr/lib/x86_64-linux-gnu/libcap-ng.a
COPY --from=libcap_ng_image /target/usr/lib/pkgconfig/libcap-ng.pc /usr/lib/pkgconfig/libcap-ng.pc

COPY --from=src_image /src/ /src/
