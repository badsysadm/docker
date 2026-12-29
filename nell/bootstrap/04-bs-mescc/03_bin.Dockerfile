ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=04-bs-mescc
ARG VERSION=0.28

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build

ENV PATH=/usr/bin TMPDIR=/tmp
ENV MES_PREFIX=/steps/mes-0.28/build/mes-0.28
ENV GUILE_LOAD_PATH=/steps/mes-0.28/build/mes-0.28/mes/module:/steps/mes-0.28/build/mes-0.28/module:/steps/mes-0.28/build/nyacc-1.00.2/module
ENV MES_ARENA=20000000 MES_MAX_ARENA=20000000

WORKDIR /steps/mes-0.28/build/nyacc-1.00.2
COPY build/nyacc.scm /src/nyacc.scm
RUN ["/usr/bin/mes-m2", "/src/nyacc.scm"]

WORKDIR /steps/mes-0.28/build/mes-0.28
COPY build/build.scm /src/build.scm
RUN ["/usr/bin/mes-m2", "/src/build.scm"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build MesCC and its x86_64 C runtime"

COPY --from=build /usr/ /target/usr/
COPY --from=build /steps/mes-0.28/build/ /target/steps/mes-0.28/build/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/*.h /target/usr/include/mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/arch/*.h /target/usr/include/mes/arch/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/linux/syscall.h /target/usr/include/mes/linux/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/linux/x86_64/syscall.h /target/usr/include/mes/linux/x86_64/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/mes/builtins.h /target/usr/include/mes/mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/mes/constants.h /target/usr/include/mes/mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/mes/lib*.h /target/usr/include/mes/mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/mes/mes.h /target/usr/include/mes/mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/mes/symbols.h /target/usr/include/mes/mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/sys/cdefs.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/dir.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/file.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/ioctl.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/mman.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/param.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/resource.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/select.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/stat.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/timeb.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/time.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/times.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/types.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/ucontext.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/user.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/wait.h /target/usr/include/mes/sys/
COPY --from=build /steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/crt1.* /target/usr/lib/x86_64-mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc.* /target/usr/lib/x86_64-mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc+tcc.* /target/usr/lib/x86_64-mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libmescc.* /target/usr/lib/x86_64-mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/x86_64.M1 /target/usr/lib/x86_64-mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/lib/linux/x86_64-mes/elf64-header.hex2 /target/usr/lib/linux/x86_64-mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/lib/linux/x86_64-mes/elf64-footer-single-main.hex2 /target/usr/lib/linux/x86_64-mes/
