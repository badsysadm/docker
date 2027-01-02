#!/bin/sh
set -eu
cd /src/linux
dest=/src/target/usr/include
asm=arch/x86/include/uapi/asm
gen=include/generated/uapi
table=arch/x86/entry/syscalls

gcc -O2 -o scripts/unifdef scripts/unifdef.c
mkdir -p "$gen/asm" "$gen/linux"
for name in $(awk '/^mandatory-y/ {print $3}' include/uapi/asm-generic/Kbuild); do
    if [ ! -f "$asm/$name" ]; then
        echo "#include <asm-generic/$name>" > "$gen/asm/$name"
    fi
done
sh scripts/syscallhdr.sh --abis i386 --emit-nr "$table/syscall_32.tbl" "$gen/asm/unistd_32.h"
sh scripts/syscallhdr.sh --abis common,64 --emit-nr "$table/syscall_64.tbl" "$gen/asm/unistd_64.h"
sh scripts/syscallhdr.sh --abis common,x32 --emit-nr --offset __X32_SYSCALL_BIT \
    "$table/syscall_64.tbl" "$gen/asm/unistd_x32.h"

awk '
    /^VERSION =/ {major=$3}
    /^PATCHLEVEL =/ {minor=$3}
    /^SUBLEVEL =/ {sublevel=$3}
    END {
        print "#define LINUX_VERSION_CODE", major*65536 + minor*256 + (sublevel>255 ? 255 : sublevel)
        print "#define KERNEL_VERSION(a,b,c) (((a) << 16) + ((b) << 8) + ((c) > 255 ? 255 : (c)))"
        print "#define LINUX_VERSION_MAJOR", major
        print "#define LINUX_VERSION_PATCHLEVEL", minor
        print "#define LINUX_VERSION_SUBLEVEL", sublevel
    }
' Makefile > "$gen/linux/version.h"

for dir in include/uapi arch/x86/include/uapi "$gen"; do
    find "$dir" -name '*.h' > /tmp/headers.list
    while read -r file; do
        out=$dest/${file#"$dir"/}
        mkdir -p "${out%/*}"
        sh scripts/headers_install.sh "$file" "$out"
    done < /tmp/headers.list
done
