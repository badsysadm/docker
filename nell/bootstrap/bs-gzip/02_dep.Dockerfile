ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gzip
ARG VERSION=1.2.4

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-patch:2.5.9 AS patch-image
FROM scratch AS build
COPY --from=patch-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "patch -Np1", "--replace-with", "patch -s -Np1"]
RUN ["/usr/bin/replace", "--file", "/steps/gzip-1.2.4/files/stat_override.c", "--output", "/steps/gzip-1.2.4/files/stat_override.c", "--match-on", "linux/x86/", "--replace-with", "linux/x86_64/"]
