FROM python:3.13-slim-trixie
ARG BAZEL_VERSION=7.7.1

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    build-essential \
    ca-certificates \
    curl \
    file \
    gawk \
    git \
    patch \
    pkg-config \
    unzip \
    xz-utils \
    zip && \
    rm -rf /var/lib/apt/lists/*

RUN curl -fsSL --retry 3 \
    "https://releases.bazel.build/${BAZEL_VERSION}/release/bazel-${BAZEL_VERSION}-linux-x86_64" \
    -o /usr/local/bin/bazel && chmod 0755 /usr/local/bin/bazel
RUN python3 -m pip install --no-cache-dir ijson==3.6.0

ENV HOME=/tmp
WORKDIR /opt/envoy
COPY patches/ patches/
COPY build/extract.py build/
ENTRYPOINT ["python3", "build/extract.py"]
