ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=hyperfine
ARG VERSION=2.0.0
ARG RUST_VERSION=1.97.0

FROM ${REGISTRY}/src/test/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/get/dep:latest AS build
ARG RUST_VERSION

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

ENV CARGO_HOME=/opt/cargo RUSTUP_HOME=/opt/rustup
ENV PATH=/opt/cargo/bin:${PATH}

RUN curl -fsSL https://sh.rustup.rs | sh -s -- -y --no-modify-path \
    --profile minimal --default-toolchain "${RUST_VERSION}"

COPY --from=src_image /src/ /src/

WORKDIR /src/hyperfine
RUN mkdir -p .cargo && \
    cargo vendor --locked /src/hyperfine/vendor > .cargo/config.toml
