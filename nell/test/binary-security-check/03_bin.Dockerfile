ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=binary-security-check
ARG VERSION=1.3.1

FROM ${REGISTRY}/dep/test/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

ENV CARGO_HOME=/opt/cargo RUSTUP_HOME=/opt/rustup
ENV PATH=/opt/cargo/bin:${PATH}
ENV CARGO_NET_OFFLINE=true

WORKDIR /src/binary-security-check

RUN RUSTFLAGS="-C link-arg=-static-libgcc" \
    cargo build --offline --locked --release --bin binary-security-check

RUN install -D -m 0755 target/release/binary-security-check \
    /src/target/usr/bin/binary-security-check

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Binary security feature analyzer"

COPY --from=build /src/target/ /target/
