ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=07-bs-musl-1.2.5-tcc
ARG VERSION=1.2.5

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin TMPDIR=/tmp
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
WORKDIR /src/pkg
COPY debian/patches/ /src/patches/
COPY src/syscall.s /src/pkg/src/internal/x86_64/syscall_amd64.s
COPY src/headers.c /src/headers.c
RUN ["/tools/patch", "/src/patches/_build.patch"]
COPY build/Makefile ./Makefile
RUN ["/tools/make", "-j1"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build static musl with Mes-hosted TinyCC"

COPY --from=build /usr/ /target/usr/
COPY --from=build /src/pkg/include/ /target/usr/include/
COPY --from=build /src/pkg/arch/generic/bits/ /target/usr/include/bits/
COPY --from=build /src/pkg/arch/x86_64/bits/*.h /target/usr/include/bits/
COPY --from=build /src/pkg/obj/include/bits/ /target/usr/include/bits/
COPY --from=build /src/pkg/lib/ /target/usr/lib/
