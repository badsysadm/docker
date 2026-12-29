ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=20-bs-tcc-0.9.27-mes
ARG VERSION=0.9.27

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
COPY debian/patches /src/patches/
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.27/pass1.kaem", "/src/patches/pass1-1.before", "/src/patches/pass1-1.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.27/pass1.kaem", "/src/patches/pass1-2.before", "/src/patches/pass1-2.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.27/pass1.kaem", "/src/patches/pass1-3.before", "/src/patches/pass1-3.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.27/build/tcc-0.9.27/libtcc.c", "/src/patches/libtcc.c.before", "/src/patches/libtcc.c.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.27/build/tcc-0.9.27/tcctools.c", "/src/patches/tcctools.c.before", "/src/patches/tcctools.c.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.27/build/tcc-0.9.27/tccgen.c", "/src/patches/tccgen.c-1.before", "/src/patches/tccgen.c-1.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.27/build/tcc-0.9.27/tccgen.c", "/src/patches/tccgen.c-2.before", "/src/patches/tccgen.c-2.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.27/build/tcc-0.9.27/x86_64-gen.c", "/src/patches/x86_64-gen.c-1.before", "/src/patches/x86_64-gen.c-1.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.27/build/tcc-0.9.27/x86_64-gen.c", "/src/patches/x86_64-gen.c-2.before", "/src/patches/x86_64-gen.c-2.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.27/build/mes-0.28/include/signal.h", "/src/patches/signal.h.before", "/src/patches/signal.h.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.27/build/mes-0.28/include/setjmp.h", "/src/patches/setjmp.h.before", "/src/patches/setjmp.h.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.27/build/mes-0.28/lib/linux/x86_64-mes-gcc/_exit.c", "/src/patches/_exit.c.before", "/src/patches/_exit.c.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.27/build/mes-0.28/lib/linux/signal.c", "/src/patches/signal.c.before", "/src/patches/signal.c.after"]
RUN ["/usr/bin/simple-patch", "/steps/tcc-0.9.27/build/mes-0.28/lib/stdio/vfprintf.c", "/src/patches/vfprintf.c.before", "/src/patches/vfprintf.c.after"]
RUN ["/usr/bin/catm", "/build.kaem", "/env.kaem", "/steps/tcc-0.9.27/pass1.kaem"]
RUN ["/usr/bin/kaem", "--strict", "--file", "/build.kaem"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build native TinyCC and AMD64 runtime objects"

COPY --from=build /usr/ /target/usr/
