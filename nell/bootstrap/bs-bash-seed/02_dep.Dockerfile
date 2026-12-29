ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-bash-seed
ARG VERSION=2.05b

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-oyacc:6.6 AS oyacc-image
FROM scratch AS build
COPY --from=oyacc-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
RUN ["/usr/bin/replace", "--file", "/steps/bash-2.05b/mk/common.mk", "--output", "/steps/bash-2.05b/mk/common.mk", "--match-on", "i386", "--replace-with", "x86_64"]
