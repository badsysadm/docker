FROM oci.badsysadm.local:80/get/source:latest AS build

ARG VERSION=8.2608.0
ARG CIVETWEB_VERSION=1.16
ARG LIBFASTJSON_VERSION=1.2609.0
ARG APR_VERSION=1.7.5
ARG APR_UTIL_VERSION=1.6.3
ARG LIBXCRYPT_VERSION=4.4.38

RUN mkdir -p /src/rsyslog /src/target && \
    wget -qO- \
        https://www.rsyslog.com/files/download/rsyslog/rsyslog-${VERSION}.tar.gz \
        | tar -xzf - -C /src/rsyslog --strip-components=1 && \
    git clone -q --single-branch \
        --branch v${CIVETWEB_VERSION} \
        --depth 1 \
        https://github.com/civetweb/civetweb.git \
        /src/civetweb && \
    mkdir -p /src/libfastjson /src/apr /src/apr-util /src/libxcrypt && \
    wget -qO- \
        https://github.com/rsyslog/libfastjson/releases/download/v${LIBFASTJSON_VERSION}/libfastjson-${LIBFASTJSON_VERSION}.tar.gz \
        | tar -xzf - -C /src/libfastjson --strip-components=1 && \
    wget -qO- \
        https://archive.apache.org/dist/apr/apr-${APR_VERSION}.tar.gz \
        | tar -xzf - -C /src/apr --strip-components=1 && \
    wget -qO- \
        https://archive.apache.org/dist/apr/apr-util-${APR_UTIL_VERSION}.tar.gz \
        | tar -xzf - -C /src/apr-util --strip-components=1 && \
    wget -qO- \
        https://github.com/besser82/libxcrypt/releases/download/v${LIBXCRYPT_VERSION}/libxcrypt-${LIBXCRYPT_VERSION}.tar.xz \
        | tar -xJf - -C /src/libxcrypt --strip-components=1

FROM scratch
COPY --from=build /src/ /src
