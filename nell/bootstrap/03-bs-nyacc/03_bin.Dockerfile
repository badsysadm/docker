ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=03-bs-nyacc
ARG VERSION=1.00.2-lb1

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build

ENV PATH=/usr/bin TMPDIR=/tmp
ENV MES_PREFIX=/steps/mes-0.28/build/mes-0.28
ENV GUILE_LOAD_PATH=/steps/mes-0.28/build/mes-0.28/mes/module:/steps/mes-0.28/build/mes-0.28/module:/steps/mes-0.28/build/nyacc-1.00.2/module
ENV MES_ARENA=20000000 MES_MAX_ARENA=20000000

WORKDIR /steps/mes-0.28/build/nyacc-1.00.2
RUN ["/usr/bin/rm", "module/nyacc/lang/c99/mach.d/c99-act.scm", "module/nyacc/lang/c99/mach.d/c99-tab.scm", \
    "module/nyacc/lang/c99/mach.d/c99cx-act.scm", "module/nyacc/lang/c99/mach.d/c99cx-tab.scm", \
    "module/nyacc/lang/c99/mach.d/c99x-act.scm", "module/nyacc/lang/c99/mach.d/c99x-tab.scm", \
    "module/nyacc/lang/c99/mach.d/cpp-act.scm", "module/nyacc/lang/c99/mach.d/cpp-tab.scm"]
RUN ["/usr/bin/mes-m2", "-L", "module", "gen-cpp-files.scm"]
ENV MES_ARENA=32000000
RUN ["/usr/bin/mes-m2", "-L", "module", "gen-c99-files.scm"]
ENV MES_ARENA=20000000
RUN ["/usr/bin/mes-m2", "-L", "module", "gen-c99cx-files.scm"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Regenerate the Nyacc C parser using GNU Mes"

COPY --from=build /usr/ /target/usr/
COPY --from=build /steps/mes-0.28/build/ /target/steps/mes-0.28/build/
