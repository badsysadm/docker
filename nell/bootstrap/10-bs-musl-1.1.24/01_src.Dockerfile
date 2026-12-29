ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=10-bs-musl-1.1.24
ARG VERSION=1.1.24

FROM ${REGISTRY}/src/bootstrap/02-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://musl.libc.org/releases/musl-${VERSION}.tar.gz" 2>/tmp/musl-wget.err | \
    tar -xzf - -C /src/pkg --strip-components=1 || { cat /tmp/musl-wget.err >&2; exit 1; }
COPY --from=recipes /src/steps/musl-1.1.24/patches/madvise_preserve_errno.patch /src/recipe/madvise_preserve_errno.patch

RUN printf '#define VERSION "%s"\n' "${VERSION}" > /src/version.h

FROM scratch
COPY --from=fetch /src/ /src/
