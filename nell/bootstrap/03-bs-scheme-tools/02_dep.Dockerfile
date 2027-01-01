ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=03-bs-scheme-tools
ARG VERSION=1.0
ARG MES_VERSION=0.28

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/02-bs-mes:${MES_VERSION} AS mes
FROM scratch AS build
COPY --from=mes /target/usr/bin/ /usr/bin/
COPY --from=mes /target/usr/bin/mes-m2 /tools/mes-m2
COPY --from=mes /target/bootstrap/mes/ /bootstrap/mes/
COPY --from=mes /target/bootstrap/mes/mes/module/ /tools/mes/module/
COPY --from=mes /target/bootstrap/mes/module/mes/ /tools/module/mes/
COPY --from=src_image /src/common/run.scm /tools/run.scm
COPY --from=src_image /src/m4/m4.scm /tools/m4
COPY --from=src_image /src/m4/m4-*.scm /tools/
COPY --from=src_image /src/patch/patch.scm /tools/patch
COPY --from=src_image /src/make/expand.scm /tools/expand.scm
COPY --from=src_image /src/make/rules.scm /tools/rules.scm
COPY --from=src_image /src/make/jobs.scm /tools/jobs.scm
COPY --from=src_image /src/make/make.scm /tools/make
RUN ["/usr/bin/chmod", "755", "/tools/m4"]
RUN ["/usr/bin/chmod", "755", "/tools/patch"]
RUN ["/usr/bin/chmod", "755", "/tools/make"]
