ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=18-bs-mescc
ARG VERSION=0.28

FROM ${REGISTRY}/src/bootstrap/15-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/mes-0.28/pass1.kaem /src/steps/mes-0.28/pass1.kaem
RUN sed -n '/^# Create mescc.scm/,/^# Checksums/p' /src/steps/mes-0.28/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
