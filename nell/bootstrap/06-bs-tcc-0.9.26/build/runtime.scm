(load "/steps/mes-0.28/build/run.scm")

(define (compile cc output source . flags)
  (apply run cc "-c" "-D" "HAVE_CONFIG_H=1" "-I" "include" "-I" "include/linux/x86_64"
         "-o" output (append flags (list source))))

(define (runtime cc)
  (compile cc "unified-libc.o" "unified-libc.c")
  (run cc "-ar" "cr" "/usr/lib/mes/libc.a" "unified-libc.o")
  (compile cc "libtcc1.o" "lib/libtcc1.c" "-D" "HAVE_LONG_LONG=1" "-D" "HAVE_FLOAT=1")
  (run cc "-ar" "cr" "/usr/lib/mes/tcc/libtcc1.a" "libtcc1.o" "va.o"))

(if (file-exists? "/usr/bin/tcc")
    (runtime "tcc")
    (begin
      (compile "tcc-mes" "/usr/lib/mes/crt1.o" "lib/linux/x86_64-mes-gcc/crt1.c")
      (run "catm" "/usr/lib/mes/crtn.o")
      (run "catm" "/usr/lib/mes/crti.o")
      (run "mkdir" "/usr/lib/mes/tcc")
      (run "tcc-mes" "-c" "-D" "TCC_TARGET_X86_64=1" "-o" "va.o"
           "../tcc-0.9.26-1147-gee75a10c/lib/va_list.c")
      (runtime "tcc-mes")))
