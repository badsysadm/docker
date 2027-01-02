ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=24-bs-gcc-glibc
ARG VERSION=15.2.0
ARG GMP_VERSION=6.2.1
ARG MPFR_VERSION=4.1.0
ARG MPC_VERSION=1.2.1

FROM ${REGISTRY}/src/bootstrap/19-bs-gcc-${VERSION}:${VERSION} AS gcc
FROM ${REGISTRY}/src/bootstrap/12-bs-gmp:${GMP_VERSION} AS gmp
FROM ${REGISTRY}/src/bootstrap/13-bs-mpfr:${MPFR_VERSION} AS mpfr
FROM ${REGISTRY}/src/bootstrap/14-bs-mpc:${MPC_VERSION} AS mpc
FROM scratch
COPY --from=gcc /src/pkg/ /src/pkg/
COPY --from=gmp /src/pkg/ /src/pkg/gmp/
COPY --from=mpfr /src/pkg/ /src/pkg/mpfr/
COPY --from=mpc /src/pkg/ /src/pkg/mpc/
