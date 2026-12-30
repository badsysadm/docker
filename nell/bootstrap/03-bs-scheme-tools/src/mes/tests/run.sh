#!/bin/sh
# Выполнять вне сборки. Без параметров выбора запускать проверку GC.
set -eu
case ${1:-} in
    -*) exec python3 "$(dirname "$0")/run.py" "$@" ;;
esac
cases=$(CDPATH= cd -P "$(dirname "$0")/cases" && pwd)
tools=$(CDPATH= cd -P "${1:-/tools}" && pwd)
test -x "$tools/mes-m2" || { echo "Не найден $tools/mes-m2" >&2; exit 2; }
ulimit -c 0
name=001-gc-stack-bounds
expected=32932
actual=$(env -i MES_PREFIX="$tools" GUILE_LOAD_PATH="$tools/mes/module:$tools/module" \
    MES_BOOT=boot-00.scm MES_ARENA=1000000 \
    "$tools/mes-m2" < "$cases/$name.scm") || {
    status=$?
    echo "FAIL $name (код $status)" >&2
    exit "$status"
}
if test "$actual" != "$expected"; then
    echo "FAIL $name (ожидалось $expected, получено $actual)" >&2
    exit 1
fi
echo "PASS $name"
