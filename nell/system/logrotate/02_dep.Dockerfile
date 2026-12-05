ARG NAME=logrotate
ARG VERSION=3.22.0
ARG ACL_VERSION=2.4.0

FROM oci.badsysadm.local:80/src/system/${NAME}:${VERSION} AS src_image
FROM oci.badsysadm.local:80/bin/security/acl:${ACL_VERSION} AS acl_image
FROM oci.badsysadm.local:80/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=acl_image \
    /target/usr/include/ \
    /usr/include/

COPY --from=acl_image \
    /target/usr/lib/x86_64-linux-gnu/libacl.a \
    /usr/lib/x86_64-linux-gnu/libacl.a

COPY --from=src_image /src/ /src/
