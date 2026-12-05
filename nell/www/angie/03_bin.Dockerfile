ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=angie
ARG VERSION=1.12.6

FROM ${REGISTRY}/dep/www/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build
ARG SOURCE_DATE_EPOCH=1700000000

WORKDIR /src/angie

RUN sed -i "s/date +%s/printf %s ${SOURCE_DATE_EPOCH}/" auto/make
RUN ./configure \
    --build=badsysadm_openresty_build \
    --builddir=/src/angie/buildbadsysadm \
    --prefix= \
    --sbin-path=/usr/sbin/angie \
    --modules-path=/usr/lib/modules \
    --conf-path=/etc/angie/angie.conf \
    --error-log-path=/var/log/angie/error.log \
    --http-log-path=/var/log/angie/accept.log \
    --pid-path=/var/run/angie/angie.pid \
    --lock-path=/var/run/angie/angie.lock \
    --http-client-body-temp-path=/tmp/client-body \
    --http-proxy-temp-path=/tmp/proxy \
    --http-uwsgi-temp-path=/tmp/uwsgi \
    --with-threads \
    --with-file-aio \
    --with-http_addition_module \
    --with-http_auth_request_module \
    --with-http_degradation_module \
    --with-http_flv_module \
    --with-http_gunzip_module \
    --with-http_gzip_static_module \
    --with-http_mp4_module \
    --with-http_random_index_module \
    --with-http_realip_module \
    --with-http_secure_link_module \
    --with-http_ssl_module \
    --with-http_stub_status_module \
    --with-http_sub_module \
    --with-http_v2_module \
    --with-http_v3_module \
    --without-http_fastcgi_module \
    --without-http_memcached_module \
    --without-http_scgi_module \
    --with-stream \
    --with-stream_realip_module \
    --with-stream_ssl_module \
    --with-stream_ssl_preread_module \
    --with-mail \
    --with-mail_ssl_module \
    --with-zlib=/src/angie/zlib \
    --with-pcre=/src/angie/pcre2 \
    --with-pcre-jit \
    --add-module=/src/angie/ngx_devel_kit \
    --add-module=/src/angie/echo-nginx-module \
    --add-module=/src/angie/set-misc-nginx-module \
    --add-module=/src/angie/headers-more-nginx-module \
    --add-module=/src/angie/xss-nginx-module \
    --add-module=/src/angie/check_module \
    --add-module=/src/angie/geoip2_module \
    --with-cc-opt="-I/usr/local/include" \
    --with-ld-opt="-Wl,--as-needed -L/usr/local/lib64 -Wl,-Bstatic -lmaxminddb -lssl -lcrypto -lzstd -lz -lcrypt -Wl,-Bdynamic" \
    --with-compat

RUN make -j 1
RUN make install DESTDIR=/src/target

RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/html

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Angie HTTP and reverse proxy server"

COPY --from=build /src/target/ /target/
