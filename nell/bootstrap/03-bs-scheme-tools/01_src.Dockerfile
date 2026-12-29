ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=03-bs-scheme-tools
ARG VERSION=1.0

FROM scratch
COPY src/ /src/
