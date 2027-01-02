ARG REGISTRY=oci.badsysadm.local:80

FROM ${REGISTRY}/distro/debian:trixie

RUN apt-get update && apt-get install -y -qq --no-install-recommends \
    ca-certificates git wget quilt xz-utils
RUN mkdir -p /src/target
