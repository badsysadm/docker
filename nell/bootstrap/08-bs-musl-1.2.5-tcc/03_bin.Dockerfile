ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=08-bs-musl-1.2.5-tcc
ARG VERSION=1.2.5

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin TMPDIR=/tmp
WORKDIR /tmp
WORKDIR /src/pkg
COPY debian/patches /src/patches/
COPY syscall.s /src/pkg/src/internal/x86_64/syscall_amd64.s
COPY headers.c /src/headers.c
RUN ["/tools/mes-m2", "/tools/patch.scm", "/src/patches/_build.patch"]
COPY build/libc.scm /src/libc.scm
COPY build/Makefile /src/Makefile
RUN ["/tools/make", "-j1", "-f", "/src/Makefile"]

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
