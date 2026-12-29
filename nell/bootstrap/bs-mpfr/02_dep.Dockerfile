ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-mpfr
ARG VERSION=4.1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-gmp:6.2.1 AS gmp-image
FROM scratch AS build
COPY --from=gmp-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
WORKDIR /src/pkg
RUN printf '%s\n' \
    'mpfr_cv_c_double_format="IEEE double, little endian"' \
    'mpfr_cv_c_long_double_format="IEEE extended, little endian (16 bytes)"' > /src/pkg/config.site
ENV CONFIG_SITE=/src/pkg/config.site
