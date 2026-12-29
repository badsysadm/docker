ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=25-bs-bash
ARG VERSION=2.05b

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/24-bs-coreutils:5.0 AS coreutils-image
FROM scratch AS build
COPY --from=coreutils-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
RUN ["/usr/bin/replace", "--file", "/steps/bash-2.05b/mk/common.mk", "--output", "/steps/bash-2.05b/mk/common.mk", "--match-on", "i386", "--replace-with", "x86_64"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "patch -Np1", "--replace-with", "patch -s -Np1"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "rm y.tab.c y.tab.h parser-built", "--replace-with", "touch y.tab.c y.tab.h"]
