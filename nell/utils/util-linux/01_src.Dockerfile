ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=util-linux

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.42.2

RUN export UTIL_LINUX_MAJOR=$(echo v${VERSION} | cut -d. -f1-2) && \
	mkdir -p /src/util-linux /src/target && \
    wget --tries=3 -nv -O- "https://mirrors.edge.kernel.org/pub/linux/utils/util-linux/${UTIL_LINUX_MAJOR}/util-linux-${VERSION}.tar.xz" 2>/tmp/util-linux-wget.err | \
    tar -xJf - -C /src/util-linux --strip-components=1 || { cat /tmp/util-linux-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src