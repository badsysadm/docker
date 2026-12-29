ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-simple-patch-1.0
ARG VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/bs-checksum-transcriber-1.0:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/simple-patch-1.0/ /src/steps/simple-patch-1.0/
RUN sed -n '1,/^# Checksums/p' /src/steps/simple-patch-1.0/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
