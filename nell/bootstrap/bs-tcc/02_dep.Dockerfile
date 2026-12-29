ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tcc
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-tcc-mes:0.9.26 AS tcc-mes-image
FROM scratch AS build
COPY --from=tcc-mes-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "TCC_TARGET_I386", "--replace-with", "TCC_TARGET_X86_64"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "linux/x86", "--replace-with", "linux/x86_64"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", " x86-mes-gcc", "--replace-with", " x86_64-mes-gcc"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "HAVE_LONG_LONG_STUB", "--replace-with", "HAVE_LONG_LONG"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "# Create config.h", "--replace-with", "cp ${INCDIR}/stdarg.h ../${MES_PKG}/include/stdarg.h\nreplace --file x86_64-gen.c --output x86_64-gen.c --match-on R_X86_64_PLT32, --replace-with R_X86_64_PC32,"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "tcc -ar cr ${LIBDIR}/tcc/libtcc1.a libtcc1.o", "--replace-with", "tcc -c -o va.o ../${pkg}/lib/va_list.c\ntcc -c -o alloca.o ../${pkg}/lib/alloca86_64.S\ntcc -ar cr ${LIBDIR}/tcc/libtcc1.a libtcc1.o va.o alloca.o"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "linux/waitpid.c", "--replace-with", "linux/wait4.c linux/waitpid.c"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "R_X86_64_PC32,\n", "--replace-with", "R_X86_64_PC32,\nreplace --file x86_64-gen.c --output x86_64-gen.c --match-on \"greloca(cur_text_section, sym, ind, R_X86_64_GOTPCREL, -4);\" --replace-with \"if (!nocode_wanted) cur_text_section->data[ind-2] = 0x8d; greloca(cur_text_section, sym, ind, R_X86_64_PC32, -4);\"\n"]
COPY restore.S /restore.S
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "# Create unified libc file", "--replace-with", "replace --file include/signal.h --output include/signal.h --match-on \"#if __i386__ || __x86_64__\" --replace-with \"#if __i386__\"\ncp include/signal.h ${INCDIR}/signal.h\nreplace --file lib/linux/x86_64-mes-gcc/_exit.c --output lib/linux/x86_64-mes-gcc/_exit.c --match-on \"(code)\" --replace-with \"(code) : \\\"rax\\\"\"\nreplace --file lib/linux/signal.c --output lib/linux/signal.c --match-on \"setup_action.sa_flags |= SA_RESTORER;\" --replace-with \"extern void mes_rt_sigreturn(void); setup_action.sa_restorer = mes_rt_sigreturn; setup_action.sa_flags |= SA_RESTORER;\"\ntcc -c -o restore.o /restore.S"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "libc.a unified-libc.o", "--replace-with", "libc.a unified-libc.o restore.o"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "libc.a unified-libc.o restore.o", "--replace-with", "libc.a unified-libc.o restore.o\ntcc -c -D HAVE_CONFIG_H=1 -I include -I include/linux/x86_64 lib/posix/getopt.c\ntcc -ar cr ${LIBDIR}/libgetopt.a getopt.o"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "tcc -c -o restore.o /restore.S", "--replace-with", "replace --file lib/stdio/vfprintf.c --output lib/stdio/vfprintf.c --match-on \"long d = va_arg (ap, long);\" --replace-with \"long d = p[-1] == 'l' ? va_arg (ap, long) : (c == 'd' || c == 'i') ? (long) va_arg (ap, int) : (long) va_arg (ap, unsigned int);\"\ntcc -c -o restore.o /restore.S"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", " x86_64-mes-gcc/setjmp.c", "--replace-with", " "]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "cp include/signal.h", "--replace-with", "replace --file include/setjmp.h --output include/setjmp.h --match-on \"long __bp;\" --replace-with \"long __bp, __saved[5];\"\ncp include/setjmp.h ${INCDIR}/setjmp.h\ncp include/signal.h"]
