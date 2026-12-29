ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tcc-0.9.26-1147-gee75a10c
ARG VERSION=0.9.26

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-mescc-0.28:0.28 AS mescc-0-28-image
FROM scratch AS build
COPY --from=mescc-0-28-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
COPY build.kaem /enter.kaem
COPY va.h /va.h
RUN ["/usr/bin/catm", "/prepare.kaem", "/env.kaem", "/unpack.kaem"]
RUN ["/usr/bin/kaem", "--strict", "--file", "/prepare.kaem"]
# MesCC stores only the address on aggregate initialization. Assignment copies the value.
RUN ["/usr/bin/replace", "--file", "/steps/tcc-0.9.26/build/tcc-0.9.26-1147-gee75a10c/x86_64-gen.c", "--output", "/steps/tcc-0.9.26/build/tcc-0.9.26-1147-gee75a10c/x86_64-gen.c", "--match-on", "SValue tmp = vtop[0];", "--replace-with", "SValue tmp; tmp = vtop[0];"]
# Static calls resolve directly. This linker only relocates the PLT for dynamic output.
RUN ["/usr/bin/replace", "--file", "/steps/tcc-0.9.26/build/tcc-0.9.26-1147-gee75a10c/x86_64-gen.c", "--output", "/steps/tcc-0.9.26/build/tcc-0.9.26-1147-gee75a10c/x86_64-gen.c", "--match-on", "R_X86_64_PLT32,", "--replace-with", "R_X86_64_PC32,"]
# The CPU masks shift counts. MesCC loses the count in the conditional mask expression.
RUN ["/usr/bin/replace", "--file", "/steps/tcc-0.9.26/build/tcc-0.9.26-1147-gee75a10c/x86_64-gen.c", "--output", "/steps/tcc-0.9.26/build/tcc-0.9.26-1147-gee75a10c/x86_64-gen.c", "--match-on", "g(vtop->c.i & (ll ? 63 : 31));", "--replace-with", "g(vtop->c.i);"]
# Use the AMD64 register save area after MesCC has produced the first compiler.
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "# Recompile the mes C library", "--replace-with", "catm ../${MES_PKG}/include/stdarg.h include/stdarg.h /va.h\ncp ../${MES_PKG}/include/stdarg.h ${INCDIR}/stdarg.h"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "tcc-mes -ar cr ${LIBDIR}/tcc/libtcc1.a libtcc1.o", "--replace-with", "tcc-mes -c -D TCC_TARGET_X86_64=1 -o va.o ../${TCC_PKG}/lib/va_list.c\ntcc-mes -ar cr ${LIBDIR}/tcc/libtcc1.a libtcc1.o va.o"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "tcc-boot0 -ar cr ${LIBDIR}/tcc/libtcc1.a libtcc1.o", "--replace-with", "tcc-boot0 -c -D TCC_TARGET_X86_64=1 -o va.o ../${TCC_PKG}/lib/va_list.c\ntcc-boot0 -ar cr ${LIBDIR}/tcc/libtcc1.a libtcc1.o va.o"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "tcc-boot1 -ar cr ${LIBDIR}/tcc/libtcc1.a libtcc1.o", "--replace-with", "tcc-boot1 -c -D TCC_TARGET_X86_64=1 -o va.o ../${TCC_PKG}/lib/va_list.c\ntcc-boot1 -ar cr ${LIBDIR}/tcc/libtcc1.a libtcc1.o va.o"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "tcc-boot2 -ar cr ${LIBDIR}/tcc/libtcc1.a libtcc1.o", "--replace-with", "tcc-boot2 -c -D TCC_TARGET_X86_64=1 -o va.o ../${TCC_PKG}/lib/va_list.c\ntcc-boot2 -ar cr ${LIBDIR}/tcc/libtcc1.a libtcc1.o va.o"]
