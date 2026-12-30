ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=03-bs-scheme-tools
ARG VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/02-bs-mes:0.28 AS mes
FROM scratch AS build
COPY --from=mes /target/usr/bin/ /usr/bin/
COPY --from=mes /target/bootstrap/mes/ /bootstrap/mes/
COPY --from=mes /target/bootstrap/mes/mes/module/ /tools/mes/module/
COPY --from=mes /target/bootstrap/mes/module/mes/ /tools/module/mes/
COPY --from=src_image /src/run.scm /tools/run.scm
COPY --from=src_image /src/patch.scm /tools/patch.scm
COPY --from=src_image /src/expand.scm /tools/expand.scm
COPY --from=src_image /src/rules.scm /tools/rules.scm
COPY --from=src_image /src/jobs.scm /tools/jobs.scm
COPY --from=src_image /src/make.scm /tools/make
RUN ["/usr/bin/chmod", "755", "/tools/make"]
