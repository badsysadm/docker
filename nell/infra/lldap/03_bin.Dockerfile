ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=lldap
ARG VERSION=0.6.3

FROM ${REGISTRY}/dep/infra/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

ENV CARGO_HOME=/opt/cargo RUSTUP_HOME=/opt/rustup
ENV PATH=/opt/cargo/bin:${PATH}
ENV CARGO_NET_OFFLINE=true

WORKDIR /src/lldap

RUN OPENSSL_STATIC=1 \
    OPENSSL_INCLUDE_DIR=/usr/local/include \
    OPENSSL_LIB_DIR=/usr/local/lib64 \
    OPENSSL_LIBS=ssl:crypto:z:zstd \
    cargo build --offline --locked --release \
    -p lldap -p lldap_migration_tool -p lldap_set_password

WORKDIR /src/lldap/app

RUN wasm-pack build --mode no-install --target web --release \
    && gzip -9 -n -k -f pkg/lldap_app_bg.wasm

WORKDIR /src/lldap

RUN install -D -m 0755 target/release/lldap /src/target/usr/sbin/lldap \
    && install -D -m 0755 target/release/lldap_migration_tool /src/target/usr/bin/lldap_migration_tool \
    && install -D -m 0755 target/release/lldap_set_password /src/target/usr/bin/lldap_set_password \
    && install -D -m 0644 app/index_local.html /src/target/usr/share/lldap/app/index.html \
    && cp -a app/static app/pkg /src/target/usr/share/lldap/app/ \
    && rm -f /src/target/usr/share/lldap/app/pkg/*.d.ts \
        /src/target/usr/share/lldap/app/pkg/package.json \
        /src/target/usr/share/lldap/app/static/libraries.txt \
        /src/target/usr/share/lldap/app/static/fonts/fonts.txt

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Light LDAP directory server and Web UI"

COPY --from=build /src/target/ /target/
