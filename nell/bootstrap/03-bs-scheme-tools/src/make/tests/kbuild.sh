#!/bin/sh
# Новые примеры Kbuild требуют оболочки для рекурсивного make -C.
set -eu
cases=$(CDPATH= cd -P "$(dirname "$0")/kbuild" && pwd)
program=$(realpath "${1:-/tools/make}")
work=$(mktemp -d /tmp/scheme-make-kbuild.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
trap 'exit 2' HUP INT TERM
mkdir "$work/bin"
ln -s "$program" "$work/bin/make"
cd "$work"
for file in "$cases"/*.mk; do
    cp "$file" Makefile
    printf '%b\n' "$(sed -n '1s/^# expect: //p' "$file")" >expected
    for jobs in 1 4; do
        env -i PATH="$work/bin:$PATH" LC_ALL=C CONFIG_SHELL=/bin/sh \
            MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module \
            timeout 30 make "-j$jobs" all >output 2>&1 || { cat output >&2; exit 1; }
        diff -u expected output
        echo "PASS ${file##*/} -j$jobs"
    done
done
