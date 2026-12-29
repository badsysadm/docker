ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=19-bs-tcc-0.9.26
ARG VERSION=0.9.26

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
COPY debian/patches /src/patches/
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.26/pass1.kaem", "/src/patches/pass1-1.before", "/src/patches/pass1-1.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.26/pass1.kaem", "/src/patches/pass1-2.before", "/src/patches/pass1-2.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.26/pass1.kaem", "/src/patches/pass1-3.before", "/src/patches/pass1-3.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.26/pass1.kaem", "/src/patches/pass1-4.before", "/src/patches/pass1-4.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.26/pass1.kaem", "/src/patches/pass1-5.before", "/src/patches/pass1-5.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.26/pass1.kaem", "/src/patches/pass1-6.before", "/src/patches/pass1-6.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.26/pass1.kaem", "/src/patches/pass1-7.before", "/src/patches/pass1-7.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.26/pass1.kaem", "/src/patches/pass1-8.before", "/src/patches/pass1-8.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.26/pass1.kaem", "/src/patches/pass1-9.before", "/src/patches/pass1-9.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.26/pass1.kaem", "/src/patches/pass1-10.before", "/src/patches/pass1-10.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.26/build/tcc-0.9.26-1147-gee75a10c/x86_64-gen.c", "/src/patches/x86_64-gen.c-1.before", "/src/patches/x86_64-gen.c-1.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.26/build/tcc-0.9.26-1147-gee75a10c/x86_64-gen.c", "/src/patches/x86_64-gen.c-2.before", "/src/patches/x86_64-gen.c-2.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.26/build/tcc-0.9.26-1147-gee75a10c/x86_64-gen.c", "/src/patches/x86_64-gen.c-3.before", "/src/patches/x86_64-gen.c-3.after"]
RUN ["/usr/bin/catm", "/build.kaem", "/env.kaem", "/steps/tcc-0.9.26/pass1.kaem"]
RUN ["/usr/bin/kaem", "--strict", "--file", "/build.kaem"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Bootstrap TinyCC from MesCC and rebuild it with Mes libc"

COPY --from=build /usr/ /target/usr/
