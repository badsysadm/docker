ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=03-bs-scheme-tools
ARG VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/02-bs-mes:0.28 AS mes
FROM scratch AS build
COPY --from=mes /target/usr/bin/mes-m2 /tools/mes-m2
COPY --from=mes /target/steps/mes-0.28/build/mes-0.28/mes/module/ /tools/mes/module/
COPY --from=mes /target/steps/mes-0.28/build/mes-0.28/module/mes/ /tools/module/mes/
COPY --from=src_image /src/run.scm /tools/run.scm
COPY --from=src_image /src/patch.scm /tools/patch.scm
COPY --from=src_image /src/expand.scm /tools/expand.scm
COPY --from=src_image /src/rules.scm /tools/rules.scm
COPY --from=src_image /src/make.scm /tools/make
COPY --from=mes /target/usr/bin/chmod /chmod
RUN ["/chmod", "755", "/tools/make"]
