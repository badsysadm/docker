ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=21-bs-make
ARG VERSION=3.82

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/20-bs-tcc-0.9.27-mes:0.9.27 AS tcc-0-9-27-mes-image
FROM scratch AS build
COPY --from=tcc-0-9-27-mes-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "tcc -c ", "--replace-with", "tcc -c -DNO_FLOAT -DHAVE_STRING_H -DHAVE_UNISTD_H -DHAVE_ALLOCA_H -DHAVE_STDLIB_H -include string.h "]
