ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-m1-0-45d90f5955b6
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
WORKDIR /
RUN ["/AMD64/artifact/M2", "--architecture", "amd64", "-f", "./M2libc/amd64/linux/bootstrap.c", "-f", "./M2libc/bootstrappable.c", "-f", "./mescc-tools/stringify.c", "-f", "./mescc-tools/M1-macro.c", "--bootstrap-mode", "--debug", "-o", "./AMD64/artifact/M1-macro-0.M1"]
RUN ["/AMD64/artifact/blood-elf-0", "--64", "--little-endian", "-f", "./AMD64/artifact/M1-macro-0.M1", "-o", "./AMD64/artifact/M1-macro-0-footer.M1"]
RUN ["/AMD64/artifact/catm", "./AMD64/artifact/M1-macro-0-0.M1", "./M2libc/amd64/amd64_defs.M1", "./M2libc/amd64/libc-core.M1", "./AMD64/artifact/M1-macro-0.M1", "./AMD64/artifact/M1-macro-0-footer.M1"]
RUN ["/AMD64/artifact/M0", "./AMD64/artifact/M1-macro-0-0.M1", "./AMD64/artifact/M1-macro-0.hex2"]
RUN ["/AMD64/artifact/catm", "./AMD64/artifact/M1-macro-0-0.hex2", "./M2libc/amd64/ELF-amd64-debug.hex2", "./AMD64/artifact/M1-macro-0.hex2"]
RUN ["/AMD64/artifact/hex2-0", "./AMD64/artifact/M1-macro-0-0.hex2", "./AMD64/artifact/M1-0"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build M1-0 for AMD64"

COPY --from=build /AMD64/artifact/hex0 /target/AMD64/artifact/hex0
COPY --from=build /AMD64/artifact/hex1 /target/AMD64/artifact/hex1
COPY --from=build /AMD64/artifact/hex2-0 /target/AMD64/artifact/hex2-0
COPY --from=build /AMD64/artifact/catm /target/AMD64/artifact/catm
COPY --from=build /AMD64/artifact/M0 /target/AMD64/artifact/M0
COPY --from=build /AMD64/artifact/cc_amd64 /target/AMD64/artifact/cc_amd64
COPY --from=build /AMD64/artifact/M2 /target/AMD64/artifact/M2
COPY --from=build /AMD64/artifact/blood-elf-0 /target/AMD64/artifact/blood-elf-0
COPY --from=build /AMD64/artifact/M1-0 /target/AMD64/artifact/M1-0
