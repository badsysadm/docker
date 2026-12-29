ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tar
ARG VERSION=1.12

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-gzip:1.2.4 AS gzip-image
FROM scratch AS build
COPY --from=gzip-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
RUN ["/usr/bin/replace", "--file", "/steps/tar-1.12/files/stat_override.c", "--output", "/steps/tar-1.12/files/stat_override.c", "--match-on", "linux/x86/", "--replace-with", "linux/x86_64/"]
