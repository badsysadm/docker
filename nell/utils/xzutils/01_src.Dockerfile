ARG NAME=xzutils

FROM oci.badsysadm.local:80/get/source:latest AS build
ARG VERSION=5.8.5

RUN git clone -q --single-branch --branch v${VERSION} --depth 1 https://github.com/tukaani-project/xz.git /src/xzutils
RUN mkdir -p /src/xzutils/.build /src/target

FROM scratch
COPY --from=build /src/ /src