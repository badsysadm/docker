ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=curl

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=8.23.0

RUN BRANCH="curl-$(printf '%s' "$VERSION" | tr . _)" && \
    git clone -q --single-branch --branch "${BRANCH}" --depth 1 \
        https://github.com/curl/curl.git /src/curl

FROM scratch
COPY --from=build /src/ /src/
