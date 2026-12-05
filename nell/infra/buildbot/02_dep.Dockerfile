ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=buildbot
ARG VERSION=4.3.0
ARG PYTHON_VERSION=3.14.7

FROM ${REGISTRY}/src/infra/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/pkg/dev/python3.14:${PYTHON_VERSION} AS python_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=python_image /usr/bin/python3.14 /usr/bin/python3.14
COPY --from=python_image /usr/lib/python3.14 /usr/lib/python3.14

RUN curl -fsSL https://bootstrap.pypa.io/get-pip.py | /usr/bin/python3.14

COPY --from=src_image /src/ /src/
WORKDIR /src/buildbot/master
RUN /usr/bin/python3.14 -m pip wheel --no-cache-dir \
    --wheel-dir /src/wheels ".[bundle]"
