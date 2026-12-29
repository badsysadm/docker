ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=23-bs-sed
ARG VERSION=4.0.9

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/22-bs-patch:2.5.9 AS patch-image
FROM scratch AS build
COPY --from=patch-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
# Mes encodes stdin as a null FILE pointer, which sed treats as end of input.
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "catm config.h", "--replace-with", "catm config.h\nreplace --file sed/execute.c --output sed/execute.c --match-on \"input->fp = stdin;\" --replace-with \"input->fp = fdopen(dup(0), 0);\""]
