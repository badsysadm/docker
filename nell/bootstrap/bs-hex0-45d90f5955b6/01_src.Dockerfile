ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-hex0-45d90f5955b6
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://codeload.github.com/oriansj/stage0-posix/tar.gz/${VERSION}" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "b01db7535d2b3389ebfe386d693a69e6e4c0e070f6d238fd27dc071ce7656414  /tmp/source" | sha256sum -c -
RUN mkdir -p /tmp/tree && tar -xf /tmp/source --strip-components=1 -C /tmp/tree
RUN cp /tmp/tree/amd64.answers /tmp/tree/after.kaem /src/
RUN wget --tries=3 -nv -O /tmp/source "https://codeload.github.com/oriansj/stage0-posix-amd64/tar.gz/82efa0d6be1c9bb993a7a62af1cccd8d2cda91f6" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "4d2bd996043f9b9a119967d07c5589244ab18ca43fae41f1c4efbd3cad6656a6  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/AMD64 && tar -xf /tmp/source --strip-components=1 -C /src/AMD64
RUN wget --tries=3 -nv -O /tmp/source "https://codeload.github.com/oriansj/M2libc/tar.gz/68a23cfd05d5a355ba7a30c770d684cbe86fcc4e" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "0c31bb2bab10283ce7f5fdac75819f42ebe92f1aea75b0b4281f0b1cd76200ec  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/M2libc && tar -xf /tmp/source --strip-components=1 -C /src/M2libc
RUN wget --tries=3 -nv -O /tmp/source "https://codeload.github.com/oriansj/M2-Planet/tar.gz/bd2fe4b0659fd0ad3f476a5ad0ef801bd134665d" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "22f938f979db691cceb1a5a9047b96cc1a4cab48bf1ddf0e07cc1a7b9b3661eb  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/M2-Planet && tar -xf /tmp/source --strip-components=1 -C /src/M2-Planet
RUN wget --tries=3 -nv -O /tmp/source "https://codeload.github.com/oriansj/M2-Mesoplanet/tar.gz/4b011a85da73a7c97212468d41f17e806ba99547" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "3a6909d5f8b81c43e86815f121384b03ed7ce219fc53ebe56a69a9aa609540db  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/M2-Mesoplanet && tar -xf /tmp/source --strip-components=1 -C /src/M2-Mesoplanet
RUN wget --tries=3 -nv -O /tmp/source "https://codeload.github.com/oriansj/mescc-tools/tar.gz/5adfbf3364261a77109878a56b100aeeb6ef9ac4" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "023a6ffb3c42cf2e3b390bfce0248d7188885945a0a7ec17e4204682676315ec  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/mescc-tools && tar -xf /tmp/source --strip-components=1 -C /src/mescc-tools
RUN wget --tries=3 -nv -O /tmp/source "https://codeload.github.com/oriansj/mescc-tools-extra/tar.gz/a151c245e512076971a3c85bb1502cf92cfa83b6" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "03c33bbccbb1a53ef592be23a147ce93aa2330bbf0128d859b03c1e16c4335db  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/mescc-tools-extra && tar -xf /tmp/source --strip-components=1 -C /src/mescc-tools-extra
RUN wget --tries=3 -nv -O /tmp/source "https://codeload.github.com/oriansj/bootstrap-seeds/tar.gz/cedec6b8066d1db229b6c77d42d120a23c6980ed" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "257cf7d7b7b1e9440e7b3f843b223db21e059545e37392bfa27662acc5ea843f  /tmp/source" | sha256sum -c -
RUN mkdir -p /tmp/seeds && tar -xf /tmp/source --strip-components=1 -C /tmp/seeds
RUN cp /tmp/seeds/POSIX/AMD64/hex0-seed /src/hex0-seed

FROM scratch
COPY --from=fetch /src/ /src/
