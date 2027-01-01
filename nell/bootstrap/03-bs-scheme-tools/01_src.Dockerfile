ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=03-bs-scheme-tools

FROM scratch
COPY src/common/*.scm /src/common/
COPY src/m4/*.scm /src/m4/
COPY src/make/*.scm /src/make/
COPY src/patch/*.scm /src/patch/
