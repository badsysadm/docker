ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=grub

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.14
ARG EFIVAR_VERSION=39
ARG LVM2_VERSION=2.03.43

RUN mkdir -p /src/grub /src/efivar /src/lvm2 /src/target && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/grub/grub-${VERSION}.tar.xz" 2>/tmp/grub-wget.err | \
    tar -xJf - -C /src/grub --strip-components=1 || { cat /tmp/grub-wget.err >&2; exit 1; } && \
    wget --tries=3 -nv -O- "https://github.com/rhboot/efivar/archive/refs/tags/${EFIVAR_VERSION}.tar.gz" 2>/tmp/efivar-wget.err | \
    tar -xzf - -C /src/efivar --strip-components=1 || { cat /tmp/efivar-wget.err >&2; exit 1; } && \
    wget --tries=3 -nv -O- "https://sourceware.org/pub/lvm2/LVM2.${LVM2_VERSION}.tgz" 2>/tmp/lvm2-wget.err | \
    tar -xzf - -C /src/lvm2 --strip-components=1 || { cat /tmp/lvm2-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
