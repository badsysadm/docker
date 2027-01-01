ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=04-bs-mescc
ARG VERSION=0.28

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build

ENV PATH=/usr/bin TMPDIR=/tmp
ENV MES_PREFIX=/bootstrap/mes
ENV GUILE_LOAD_PATH=/bootstrap/mes/mes/module:/bootstrap/mes/module:/bootstrap/nyacc/module
ENV MES_ARENA=20000000 MES_MAX_ARENA=20000000

WORKDIR /bootstrap/nyacc
COPY build/nyacc.mk /src/nyacc.mk
RUN ["/tools/make", "-j1", "-f", "/src/nyacc.mk"]

WORKDIR /bootstrap/mes
COPY build/Makefile ./Makefile
RUN ["/tools/make", "-j1"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build MesCC and its x86_64 C runtime"

COPY --from=build /usr/ /target/usr/
COPY --from=build /bootstrap/mes/mes/module/ /target/bootstrap/mes/mes/module/
COPY --from=build /bootstrap/mes/module/ /target/bootstrap/mes/module/
COPY --from=build /bootstrap/mes/include/ /target/bootstrap/mes/include/
COPY --from=build /bootstrap/mes/lib/ /target/bootstrap/mes/lib/
COPY --from=build /bootstrap/nyacc/module/ /target/bootstrap/nyacc/module/
COPY --from=build /bootstrap/mes/include/*.h /target/usr/include/mes/
COPY --from=build /bootstrap/mes/include/arch/*.h /target/usr/include/mes/arch/
COPY --from=build /bootstrap/mes/include/linux/syscall.h /target/usr/include/mes/linux/
COPY --from=build /bootstrap/mes/include/linux/x86_64/syscall.h /target/usr/include/mes/linux/x86_64/
COPY --from=build /bootstrap/mes/include/mes/builtins.h /target/usr/include/mes/mes/
COPY --from=build /bootstrap/mes/include/mes/constants.h /target/usr/include/mes/mes/
COPY --from=build /bootstrap/mes/include/mes/lib*.h /target/usr/include/mes/mes/
COPY --from=build /bootstrap/mes/include/mes/mes.h /target/usr/include/mes/mes/
COPY --from=build /bootstrap/mes/include/mes/symbols.h /target/usr/include/mes/mes/
COPY --from=build /bootstrap/mes/include/sys/cdefs.h \
    /bootstrap/mes/include/sys/dir.h \
    /bootstrap/mes/include/sys/file.h \
    /bootstrap/mes/include/sys/ioctl.h \
    /bootstrap/mes/include/sys/mman.h \
    /bootstrap/mes/include/sys/param.h \
    /bootstrap/mes/include/sys/resource.h \
    /bootstrap/mes/include/sys/select.h \
    /bootstrap/mes/include/sys/stat.h \
    /bootstrap/mes/include/sys/timeb.h \
    /bootstrap/mes/include/sys/time.h \
    /bootstrap/mes/include/sys/times.h \
    /bootstrap/mes/include/sys/types.h \
    /bootstrap/mes/include/sys/ucontext.h \
    /bootstrap/mes/include/sys/user.h \
    /bootstrap/mes/include/sys/wait.h /target/usr/include/mes/sys/
COPY --from=build /bootstrap/mes/lib/x86_64-mes/crt1.* /target/usr/lib/x86_64-mes/
COPY --from=build /bootstrap/mes/lib/x86_64-mes/libc.* /target/usr/lib/x86_64-mes/
COPY --from=build /bootstrap/mes/lib/x86_64-mes/libc+tcc.* /target/usr/lib/x86_64-mes/
COPY --from=build /bootstrap/mes/lib/x86_64-mes/libmescc.* /target/usr/lib/x86_64-mes/
COPY --from=build /bootstrap/mes/lib/x86_64-mes/x86_64.M1 /target/usr/lib/x86_64-mes/
COPY --from=build /bootstrap/mes/lib/linux/x86_64-mes/elf64-header.hex2 /target/usr/lib/linux/x86_64-mes/
COPY --from=build /bootstrap/mes/lib/linux/x86_64-mes/elf64-footer-single-main.hex2 /target/usr/lib/linux/x86_64-mes/
