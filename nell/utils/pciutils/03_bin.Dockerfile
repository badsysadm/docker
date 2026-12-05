ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=pciutils
ARG VERSION=3.15.0

FROM ${REGISTRY}/dep/utils/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/pciutils

RUN make -j$(nproc) \
    PREFIX=/usr \
    SHARED=no ZLIB=yes DNS=yes LIBKMOD=yes HWDB=yes \
    PKG_CONFIG=pkg-config \
    LIBZ="-Xlinker -Bstatic -lz -Xlinker -Bdynamic" \
    LDFLAGS="-static-libgcc -L/usr/lib/x86_64-linux-gnu" \
    LIBUDEV="-Xlinker -Bstatic -ludev -lcap -lblkid -llz4 -lzstd -llzma -lz -lcrypto -Xlinker -Bdynamic -ldl -lpthread" \
    LIBKMOD_LIBS="-Xlinker -Bstatic -lkmod -llzma -lcrypto -lzstd -lz -Xlinker -Bdynamic -ldl -lpthread" \
    lspci setpci pcilmr update-pciids pci.ids.gz

RUN install -D -m 0755 lspci /src/target/usr/bin/lspci
RUN install -D -m 0755 setpci /src/target/usr/sbin/setpci
RUN install -D -m 0755 pcilmr /src/target/usr/sbin/pcilmr
RUN install -D -m 0755 update-pciids /src/target/usr/sbin/update-pciids
RUN install -D -m 0644 pci.ids.gz /src/target/usr/share/pci.ids.gz

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="PCI bus inspection and configuration utilities"

COPY --from=build /src/target/ /target/
