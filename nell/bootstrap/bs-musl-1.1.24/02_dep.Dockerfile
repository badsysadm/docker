ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-musl-1.1.24
ARG VERSION=1.1.24

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-diffutils-2.7:2.7 AS diffutils-2-7-image
FROM scratch AS build
COPY --from=diffutils-2-7-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN patch -s -Np1 -i /src/recipe/patches/makefile.patch && \
    patch -s -Np1 -i /src/recipe/patches/madvise_preserve_errno.patch
RUN rm -rf src/complex
RUN cp /usr/include/mes/stdarg.h include/stdarg.h
RUN sed -i '/^TYPEDEF __builtin_va_list va_list;/c\#include <stdarg.h>' arch/x86_64/bits/alltypes.h.in && \
    sed -i 's/TYPEDEF __builtin_va_list __isoc_va_list;/TYPEDEF va_list __isoc_va_list;/' arch/x86_64/bits/alltypes.h.in
# TinyCC cannot allocate the fixed registers for these inline syscalls.
COPY syscall.s /src/pkg/src/internal/syscall_amd64.s
RUN sed -i '/^static __inline long __syscall[456]/,/^}/ { /^static/ { s/static __inline //; s/$/;/; b; }; d; }' arch/x86_64/syscall_arch.h
RUN mkdir -p src/internal/x86_64 && mv src/internal/syscall_amd64.s src/internal/x86_64/syscall_amd64.s
RUN rm -r src/math/x86_64 src/fenv/x86_64
RUN sed -i 's/setjmp@PLT/setjmp/g' src/signal/x86_64/sigsetjmp.s
# Fold powers of two into the hexadecimal exponents for the seed compiler.
RUN sed -i '20,21{s/p-2 \* -2/p-1/;s/^/-/;s/^--//;};22,23s/p-3 \* 4/p-1/;24,25{s/p-3 \* -8/p+0/;s/^/-/;s/^--//;}' src/math/pow_data.c
# On AMD64 without TOINT_INTRINSICS the scaling factor is one.
RUN sed -i 's/ \* POWF_SCALE//g' src/math/powf_data.c
# TinyCC truncates the 64-bit fill pattern in the optimized assembler.
RUN rm src/string/x86_64/memset.s
