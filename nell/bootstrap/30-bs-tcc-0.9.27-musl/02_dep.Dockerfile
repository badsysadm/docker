ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=30-bs-tcc-0.9.27-musl
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/29-bs-musl-1.1.24:1.1.24 AS musl-1-1-24-image
FROM scratch AS build
COPY --from=musl-1-1-24-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN set -e; for file in /src/recipe/patches/*.patch; do patch -s -Np1 -i "$file"; done
RUN touch config.h
RUN sed -i 's/R_X86_64_PLT32,/R_X86_64_PC32,/' x86_64-gen.c
RUN sed -i 's|greloca(cur_text_section, sym, ind, R_X86_64_GOTPCREL, -4);|if (!nocode_wanted) cur_text_section->data[ind-2] = 0x8d; greloca(cur_text_section, sym, ind, R_X86_64_PC32, -4);|' x86_64-gen.c
# Avoid lowering unary minus on constants to a subtraction from negative zero.
RUN sed -i '/In IEEE negate/i\            if ((vtop->r \& (VT_VALMASK | VT_LVAL | VT_SYM)) == VT_CONST) { if (t == VT_FLOAT) vtop->c.f = -vtop->c.f; else if (t == VT_DOUBLE) vtop->c.d = -vtop->c.d; else vtop->c.ld = -vtop->c.ld; break; }' tccgen.c
# libtcc1 calls abort. Search static libc again after loading the helper archive.
RUN sed -i '/tcc_add_support(s1, TCC_LIBTCC1);/a\        tcc_add_library_err(s1, "c");' tccelf.c
