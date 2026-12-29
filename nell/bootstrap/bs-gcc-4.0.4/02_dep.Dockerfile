ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gcc-4.0.4
ARG VERSION=4.0.4

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-m4-1.4.7:1.4.7 AS m4-1-4-7-image
FROM ${REGISTRY}/bin/bootstrap/bs-binutils-2.30:2.30 AS binutils-2-30-image
FROM scratch AS build
COPY --from=m4-1-4-7-image /target/ /
COPY --from=binutils-2-30-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN sed -i 's/ix86_attribute_table\[\]/ix86_attribute_table[10]/' gcc/config/i386/i386.c
RUN sed -i 's/struct siginfo/siginfo_t/' gcc/config/i386/linux-unwind.h
RUN sed -i 's/C_alloca/alloca/g' libiberty/alloca.c include/libiberty.h
# Skip fixincludes in recursive makes.
RUN sed -i 's/^STMP_FIXINC = @STMP_FIXINC@/STMP_FIXINC =/' gcc/Makefile.in
