ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tcc
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-tcc-mes:0.9.26 AS tcc-mes-image
FROM scratch AS build
COPY --from=tcc-mes-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "TCC_TARGET_I386", "--replace-with", "TCC_TARGET_X86_64"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "linux/x86", "--replace-with", "linux/x86_64"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", " x86-mes-gcc", "--replace-with", " x86_64-mes-gcc"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "HAVE_LONG_LONG_STUB", "--replace-with", "HAVE_LONG_LONG"]
