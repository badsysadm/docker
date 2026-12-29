ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=22-bs-musl-1.1.24
ARG VERSION=1.1.24

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin TMPDIR=/tmp
WORKDIR /tmp
WORKDIR /src/pkg
RUN ["/usr/bin/patch", "-s", "-Np1", "-i", "/src/recipe/madvise_preserve_errno.patch"]
RUN ["/usr/bin/cp", "/usr/include/mes/stdarg.h", "include/stdarg.h"]
COPY syscall.s /src/pkg/src/internal/x86_64/syscall_amd64.s
COPY debian/patches /src/patches/
RUN ["/usr/bin/patch", "-s", "-F0", "-Np1", "-i", "/src/patches/_build.patch"]
COPY headers.c /src/headers.c
WORKDIR /src/pkg/obj/include/bits
WORKDIR /src/pkg/obj/src/internal
WORKDIR /src/pkg
RUN ["/usr/bin/tcc", "-static", "/src/headers.c", "-o", "/tmp/headers"]
RUN ["/tmp/headers"]
RUN ["/usr/bin/rm", "include/alltypes.h.in"]
RUN ["/usr/bin/cp", "/src/version.h", "obj/src/internal/version.h"]
RUN ["/usr/bin/make", "-j1", "ARCH=x86_64", "CC=tcc", "AR=tcc -ar", "CFLAGS_AUTO=", "lib/libc.a", "lib/crt1.o", \
    "lib/crti.o", "lib/crtn.o"]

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
