ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=17-bs-nyacc
ARG VERSION=1.00.2-lb1

FROM scratch
COPY env.kaem /src/env.kaem
