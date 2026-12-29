ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-bzip2
ARG VERSION=1.0.8

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-sed-seed:4.0.9 AS sed-seed-image
FROM scratch AS build
COPY --from=sed-seed-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "patch -Np1", "--replace-with", "patch -s -Np1"]
