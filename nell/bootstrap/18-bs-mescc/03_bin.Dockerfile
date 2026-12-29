ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=18-bs-mescc
ARG VERSION=0.28

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
COPY debian/patches /src/patches/
RUN ["/usr/bin/simple-patch", "/steps/mes-0.28/pass1.kaem", "/src/patches/pass1.before", "/src/patches/pass1.after"]
RUN ["/usr/bin/simple-patch", "/steps/mes-0.28/build/mes-0.28/scripts/mescc.scm.in", "/src/patches/mescc.scm.in-1.before", "/src/patches/mescc.scm.in-1.after"]
RUN ["/usr/bin/simple-patch", "/steps/mes-0.28/build/mes-0.28/scripts/mescc.scm.in", "/src/patches/mescc.scm.in-2.before", "/src/patches/mescc.scm.in-2.after"]
RUN ["/usr/bin/catm", "/build.kaem", "/env.kaem", "/steps/mes-0.28/pass1.kaem"]
RUN ["/usr/bin/kaem", "--strict", "--file", "/build.kaem"]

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
