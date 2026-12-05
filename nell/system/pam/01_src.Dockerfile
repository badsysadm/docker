ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=pam

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.7.2

RUN mkdir -p /src/pam /src/target && \
    wget --tries=3 -nv -O- "https://github.com/linux-pam/linux-pam/releases/download/v${VERSION}/Linux-PAM-${VERSION}.tar.xz" 2>/tmp/pam-wget.err | \
    tar -xJf - -C /src/pam --strip-components=1 || { cat /tmp/pam-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
