ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=01-bs-hex0
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/AMD64 && \
    wget --tries=3 -nv -O- "https://codeload.github.com/oriansj/stage0-posix-amd64/tar.gz/82efa0d6be1c9bb993a7a62af1cccd8d2cda91f6" 2>/tmp/stage0-posix-amd64-wget.err | \
    tar -xzf - -C /src/AMD64 --strip-components=1 || { cat /tmp/stage0-posix-amd64-wget.err >&2; exit 1; }
RUN mkdir -p /src/M2libc && \
    wget --tries=3 -nv -O- "https://codeload.github.com/oriansj/M2libc/tar.gz/68a23cfd05d5a355ba7a30c770d684cbe86fcc4e" 2>/tmp/m2libc-wget.err | \
    tar -xzf - -C /src/M2libc --strip-components=1 || { cat /tmp/m2libc-wget.err >&2; exit 1; }
RUN mkdir -p /src/M2-Planet && \
    wget --tries=3 -nv -O- "https://codeload.github.com/oriansj/M2-Planet/tar.gz/bd2fe4b0659fd0ad3f476a5ad0ef801bd134665d" 2>/tmp/m2-planet-wget.err | \
    tar -xzf - -C /src/M2-Planet --strip-components=1 || { cat /tmp/m2-planet-wget.err >&2; exit 1; }
RUN mkdir -p /src/M2-Mesoplanet && \
    wget --tries=3 -nv -O- "https://codeload.github.com/oriansj/M2-Mesoplanet/tar.gz/4b011a85da73a7c97212468d41f17e806ba99547" 2>/tmp/m2-mesoplanet-wget.err | \
    tar -xzf - -C /src/M2-Mesoplanet --strip-components=1 || { cat /tmp/m2-mesoplanet-wget.err >&2; exit 1; }
RUN mkdir -p /src/mescc-tools && \
    wget --tries=3 -nv -O- "https://codeload.github.com/oriansj/mescc-tools/tar.gz/5adfbf3364261a77109878a56b100aeeb6ef9ac4" 2>/tmp/mescc-tools-wget.err | \
    tar -xzf - -C /src/mescc-tools --strip-components=1 || { cat /tmp/mescc-tools-wget.err >&2; exit 1; }
RUN mkdir -p /src/mescc-tools-extra && \
    wget --tries=3 -nv -O- "https://codeload.github.com/oriansj/mescc-tools-extra/tar.gz/a151c245e512076971a3c85bb1502cf92cfa83b6" 2>/tmp/mescc-tools-extra-wget.err | \
    tar -xzf - -C /src/mescc-tools-extra --strip-components=1 || { cat /tmp/mescc-tools-extra-wget.err >&2; exit 1; }
RUN mkdir -p /tmp/seeds && \
    wget --tries=3 -nv -O- "https://codeload.github.com/oriansj/bootstrap-seeds/tar.gz/cedec6b8066d1db229b6c77d42d120a23c6980ed" 2>/tmp/bootstrap-seeds-wget.err | \
    tar -xzf - -C /tmp/seeds --strip-components=1 || { cat /tmp/bootstrap-seeds-wget.err >&2; exit 1; }
RUN sed -i '/^cd \.\.$/q' /src/AMD64/kaem.run
RUN sed -i -E '/^CC (sha256sum|untar|ungz|unbz2|unxz)\.c /d' /src/mescc-tools-extra/mescc-tools-extra.kaem
RUN cp /tmp/seeds/POSIX/AMD64/hex0-seed /src/hex0-seed

FROM scratch
COPY --from=fetch /src/ /src/
