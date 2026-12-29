(load "/steps/mes-0.28/build/run.scm")

(run "catm" "mes-0.28/include/mes/config.h")
(run "catm" "tcc-0.9.26-1147-gee75a10c/config.h")
(run "mes-m2"
    "--no-auto-compile" "-e" "main" "/usr/bin/mescc.scm" "--" "-S" "-o" "tcc.s" "-I"
    "/usr/include/mes" "-D" "BOOTSTRAP=1" "-D" "HAVE_LONG_LONG=1" "-I"
    "tcc-0.9.26-1147-gee75a10c" "-D" "TCC_TARGET_X86_64=1" "-D" "inline=" "-D"
    "CONFIG_TCCDIR=\"/usr/lib/mes/tcc\"" "-D" "CONFIG_SYSROOT=\"/\"" "-D"
    "CONFIG_TCC_CRTPREFIX=\"/usr/lib/mes\"" "-D" "CONFIG_TCC_ELFINTERP=\"/mes/loader\"" "-D"
    "CONFIG_TCC_SYSINCLUDEPATHS=\"/usr/include/mes\"" "-D"
    "TCC_LIBGCC=\"/usr/lib/mes/libc.a\"" "-D" "CONFIG_TCC_LIBTCC1_MES=0" "-D"
    "CONFIG_TCCBOOT=1" "-D" "CONFIG_TCC_STATIC=1" "-D" "CONFIG_USE_LIBGCC=1" "-D"
    "TCC_VERSION=\"0.9.26\"" "-D" "ONE_SOURCE=1" "tcc-0.9.26-1147-gee75a10c/tcc.c")
(run "mes-m2"
    "--no-auto-compile" "-e" "main" "/usr/bin/mescc.scm" "--" "--base-address" "0x08048000"
    "-o" "tcc-mes" "-L" "/usr/lib" "tcc.s" "-l" "c+tcc")
(run "cp" "tcc-mes" "/usr/bin/")
(run "chmod" "755" "/usr/bin/tcc-mes")
(run "catm" "mes-0.28/include/stdarg.h" "tcc-0.9.26-1147-gee75a10c/include/stdarg.h" "/va.h")
(run "cp" "mes-0.28/include/stdarg.h" "/usr/include/mes/stdarg.h")
