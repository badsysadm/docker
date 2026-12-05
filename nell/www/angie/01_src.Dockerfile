ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=angie

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.12.6

RUN git clone -q --single-branch --branch "Angie-${VERSION}" --depth 1 \
    https://github.com/webserver-llc/angie.git /src/angie

WORKDIR /src/angie

RUN git clone -q --single-branch --branch "v0.3.4" --depth 1 \
    https://github.com/vision5/ngx_devel_kit.git ngx_devel_kit

RUN git clone -q --single-branch --branch "pcre2-10.49" --depth 1 --recurse-submodules \
    https://github.com/PCRE2Project/pcre2.git pcre2

RUN git clone -q --single-branch --branch "v1.4" --depth 1 \
    https://github.com/madler/zlib.git zlib

RUN git clone -q --single-branch --branch "v0.66" --depth 1 \
    https://github.com/openresty/echo-nginx-module.git echo-nginx-module

RUN git clone -q --single-branch --branch "v0.34" --depth 1 \
    https://github.com/openresty/set-misc-nginx-module.git set-misc-nginx-module

RUN git clone -q --single-branch --branch "v0.41" --depth 1 \
    https://github.com/openresty/headers-more-nginx-module.git headers-more-nginx-module

RUN git clone -q --single-branch --branch "v0.07" --depth 1 \
    https://github.com/openresty/xss-nginx-module.git xss-nginx-module

RUN git clone -q --single-branch --branch "v0.4.0" --depth 1 \
    https://github.com/yaoweibin/nginx_upstream_check_module.git check_module

RUN git clone -q --single-branch --branch "3.4" --depth 1 \
    https://github.com/leev/ngx_http_geoip2_module.git geoip2_module

FROM scratch
COPY --from=build /src/ /src/
