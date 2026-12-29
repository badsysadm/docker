(load "/steps/mes-0.28/build/run.scm")

(run "tcc-mes"
    "-g" "-v" "-static" "-o" "tcc" "-D" "BOOTSTRAP=1" "-D" "HAVE_FLOAT=1" "-D"
    "HAVE_BITFIELD=1" "-D" "HAVE_LONG_LONG=1" "-D" "HAVE_SETJMP=1" "-I" "." "-I"
    "/usr/include/mes" "-D" "TCC_TARGET_X86_64=1" "-D" "CONFIG_TCCDIR=\"/usr/lib/mes/tcc\""
    "-D" "CONFIG_TCC_CRTPREFIX=\"/usr/lib/mes\"" "-D" "CONFIG_TCC_ELFINTERP=\"/mes/loader\""
    "-D" "CONFIG_TCC_LIBPATHS=\"/usr/lib/mes:/usr/lib/mes/tcc\"" "-D"
    "CONFIG_TCC_SYSINCLUDEPATHS=\"/usr/include/mes\"" "-D"
    "TCC_LIBGCC=\"/usr/lib/mes/libc.a\"" "-D" "TCC_LIBTCC1=\"libtcc1.a\"" "-D"
    "CONFIG_TCCBOOT=1" "-D" "CONFIG_TCC_STATIC=1" "-D" "CONFIG_USE_LIBGCC=1" "-D"
    "TCC_VERSION=\"0.9.26\"" "-D" "ONE_SOURCE=1" "-L" "." "-L" "/usr/lib/mes" "tcc.c")
(run "cp" "tcc" "/usr/bin/tcc")
(run "chmod" "755" "/usr/bin/tcc")
(run "cp" "/usr/bin/tcc" "/usr/bin/tcc-0.9.26")
(run "chmod" "755" "/usr/bin/tcc-0.9.26")
