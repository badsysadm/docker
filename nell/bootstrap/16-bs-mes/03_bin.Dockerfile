ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=16-bs-mes
ARG VERSION=0.28

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
COPY debian/patches /src/patches/
RUN ["/usr/bin/simple-patch", "/steps/mes-0.28/pass1.kaem", "/src/patches/pass1-1.before", "/src/patches/pass1-1.after"]
RUN ["/usr/bin/simple-patch", "/steps/mes-0.28/pass1.kaem", "/src/patches/pass1-2.before", "/src/patches/pass1-2.after"]
RUN ["/usr/bin/simple-patch", "/steps/mes-0.28/pass1.kaem", "/src/patches/pass1-3.before", "/src/patches/pass1-3.after"]
RUN ["/usr/bin/simple-patch", "/steps/mes-0.28/pass1.kaem", "/src/patches/pass1-4.before", "/src/patches/pass1-4.after"]
RUN ["/usr/bin/simple-patch", "/steps/mes-0.28/build/mes-0.28/kaem.run", "/src/patches/kaem.run.before", "/src/patches/kaem.run.after"]
RUN ["/usr/bin/catm", "/build.kaem", "/env.kaem", "/steps/mes-0.28/pass1.kaem"]
RUN ["/usr/bin/kaem", "--strict", "--file", "/build.kaem"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Compile the GNU Mes interpreter with M2-Planet"

COPY --from=build /usr/ /target/usr/
COPY --from=build /steps/mes-0.28/build/ /target/steps/mes-0.28/build/
COPY --from=build /steps/mes-0.28/pass1.kaem /target/steps/mes-0.28/pass1.kaem
