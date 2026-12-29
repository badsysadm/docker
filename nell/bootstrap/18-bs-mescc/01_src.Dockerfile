ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=18-bs-mescc
ARG VERSION=0.28

FROM scratch
COPY env.kaem /src/env.kaem
