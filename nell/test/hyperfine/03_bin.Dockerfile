ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=hyperfine
ARG VERSION=2.0.0

FROM ${REGISTRY}/dep/test/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

ENV CARGO_HOME=/opt/cargo RUSTUP_HOME=/opt/rustup
ENV PATH=/opt/cargo/bin:${PATH}
ENV CARGO_NET_OFFLINE=true

WORKDIR /src/hyperfine

# build.rs generates shell completion scripts used by the installed tool.
RUN mkdir -p /src/target/usr/share/hyperfine/completions && \
    SHELL_COMPLETIONS_DIR=/src/target/usr/share/hyperfine/completions \
    RUSTFLAGS="-C link-arg=-static-libgcc" \
    cargo build --offline --locked --release --bin hyperfine && \
    install -D -m 0755 target/release/hyperfine /src/target/usr/bin/hyperfine

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Command-line benchmarking tool"

COPY --from=build /src/target/ /target/
