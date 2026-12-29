ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-toolchain
ARG VERSION=15.2.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-binutils:2.41 AS binutils-image
FROM ${REGISTRY}/bin/bootstrap/bs-gcc:15.2.0 AS gcc-image
FROM ${REGISTRY}/bin/bootstrap/bs-glibc:2.43 AS glibc-image
FROM ${REGISTRY}/bin/bootstrap/bs-linux-headers:6.9.1 AS linux-headers-image
FROM ${REGISTRY}/bin/bootstrap/bs-native-gmp:6.2.1 AS native-gmp-image
FROM ${REGISTRY}/bin/bootstrap/bs-native-mpfr:4.1.0 AS native-mpfr-image
FROM ${REGISTRY}/bin/bootstrap/bs-native-mpc:1.2.1 AS native-mpc-image
FROM ${REGISTRY}/bin/bootstrap/bs-gcc-host:9.5.0 AS gcc-host-image
FROM ${REGISTRY}/bin/bootstrap/bs-m4:1.4.19 AS m4-image
FROM ${REGISTRY}/bin/bootstrap/bs-grep:3.11 AS grep-image
FROM ${REGISTRY}/bin/bootstrap/bs-sed:4.8 AS sed-image
FROM ${REGISTRY}/bin/bootstrap/bs-gawk:5.3.0 AS gawk-image
FROM ${REGISTRY}/bin/bootstrap/bs-coreutils:9.4 AS coreutils-image
FROM ${REGISTRY}/bin/bootstrap/bs-bison:3.8.2 AS bison-image
FROM scratch AS build
COPY --from=src_image /src/ /src/
COPY --from=gcc-host-image /target/bin/sh /bin/sh
COPY --from=gcc-host-image /target/usr/bin/ /tools/bin/
COPY --from=gcc-host-image /target/usr/share/ /usr/share/
COPY --from=m4-image /target/ /
COPY --from=grep-image /target/ /
COPY --from=sed-image /target/ /
COPY --from=gawk-image /target/ /
COPY --from=coreutils-image /target/ /
COPY --from=bison-image /target/ /
COPY --from=glibc-image /target/sysroot/ /
COPY --from=linux-headers-image /target/sysroot/ /
COPY --from=binutils-image /target/ /
COPY --from=gcc-image /target/ /
COPY --from=native-gmp-image /target/ /
COPY --from=native-mpfr-image /target/ /
COPY --from=native-mpc-image /target/ /
ENV PATH=/usr/bin:/bin:/tools/bin LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1
ENV CONFIG_SHELL=/bin/sh MAKEINFO=true
WORKDIR /tmp
WORKDIR /src/pkg
RUN sed -i 's/lib64$/lib/' gcc/config/i386/t-linux64
