ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=krb5

FROM ${REGISTRY}/get/source:latest AS build

ARG VERSION=1.22.2

RUN SERIES=$(printf '%s' "$VERSION" | cut -d. -f1-2) && \
    mkdir -p /src/krb5 && \
    wget --tries=3 -nv -O- "https://web.mit.edu/kerberos/dist/krb5/${SERIES}/krb5-${VERSION}.tar.gz" 2>/tmp/krb5-wget.err | \
    tar -xzf - -C /src/krb5 --strip-components=1 || { cat /tmp/krb5-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/krb5/ /src/
