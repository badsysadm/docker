ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=17-bs-nyacc
ARG VERSION=1.00.2-lb1

FROM ${REGISTRY}/src/bootstrap/15-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/mes-0.28/pass1.kaem /src/steps/mes-0.28/pass1.kaem
RUN sed -n '/^# Rebuild pregenerated files/,/^# Create mescc.scm/p' /src/steps/mes-0.28/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
