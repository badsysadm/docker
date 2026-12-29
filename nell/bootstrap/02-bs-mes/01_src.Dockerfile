ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=02-bs-mes
ARG VERSION=0.28

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/steps/mes-0.28/build/mes-0.28 && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/mes/mes-${VERSION}.tar.gz" 2>/tmp/mes-wget.err | \
    tar -xzf - -C /src/steps/mes-0.28/build/mes-0.28 --strip-components=1 || { cat /tmp/mes-wget.err >&2; exit 1; }
RUN printf '#undef SYSTEM_LIBC\n#define MES_VERSION "%s"\n' "${VERSION}" > /src/config.h

FROM scratch
COPY --from=fetch /src/ /src/
