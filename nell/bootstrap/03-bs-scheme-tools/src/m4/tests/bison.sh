#!/bin/sh
# Запускать вне сборки. Одинаковые имена файлов нужны для директив Bison.
set -eu
export LC_ALL=C MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
export MES_ARENA=16000000 MES_MAX_STRING=2097152
: "${GNU_M4:=/usr/bin/m4}"
test -x /tools/m4
test "$("$GNU_M4" --version | sed -n '1p')" = 'm4 (GNU M4) 1.4.21'
test "$(bison --version | sed -n '1p')" = 'bison (GNU Bison) 3.8.2'
tmp=$(mktemp -d /tmp/m4.XXXXXXXX)
trap 'rm -rf "$tmp"' EXIT
cp "${1:?Укажите путь к glibc/intl/plural.y}" "$tmp/plural.y"
cd "$tmp"
generate() {
    M4="$1" bison --trace=tools --yacc --no-lines --name-prefix=__gettext \
        --output plural.c plural.y 2>trace || { cat trace >&2; return 1; }
    cat trace >&2
    grep -F "running: $1 " trace >/dev/null
    test -s plural.c
}
generate "$GNU_M4"
mv plural.c reference.c
generate /tools/m4
cmp reference.c plural.c
echo 'PASS Bison plural.y'
