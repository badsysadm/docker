#!/bin/sh
# Выполнять вне сборки профиля. Каждый пример получает новый каталог.
set -eu
tests=$(CDPATH= cd -P "$(dirname "$0")" && pwd)
program=$(command -v "${1:-/tools/make}") || { echo "Не найден make" >&2; exit 2; }
case $program in
    /*) ;;
    *) program=$PWD/$program ;;
esac
test -x "$program" || exit 2
work=$(mktemp -d /tmp/scheme-make-tests.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
trap 'exit 2' HUP INT TERM
mkdir "$work/bin"
ln -s "$program" "$work/bin/make"

only=${2:-}
passed=0
failed=0
for file in "$tests"/[0-9]*-*.mk; do
    name=${file##*/}
    id=${name%%-*}
    if test -n "$only" && test "$only" != "$id"; then continue; fi
    dir=$work/$name
    mkdir "$dir"
    cp "$file" "$dir/Makefile"
    expected=$(sed -n '1s/^# expect: //p' "$file")
    test -n "$expected" || { echo "Нет эталона для $name" >&2; exit 2; }
    printf '%b\n' "$expected" > "$work/expected"

    set -- -j1 NELLCLI=yes all
    case $id in
        06|107) set -- -j1 NELLCLI=yes ;;
        16|17|62|80|91|93|98|100) set -- -j4 NELLCLI=yes all ;;
        20) cp "$tests/sub.mk" "$dir/"
            set -- -s "$@" ;;
        90|92|96)
            if test "$id" = 90; then cp "$tests/overrides.mk" "$dir/"; fi
            set -- -s -j1 'MAKEOVERRIDES=MULTILIB_OSDIRNAMES=m64=../lib INSTALL_HEADERS_DIR=install-headers-cp LIBGCC2_DEBUG_CFLAGS=-g0' all ;;
    esac
    set -- timeout 30 make "$@"
    if test "$id" != 61; then set -- CONFIG_SHELL=/bin/sh "$@"; fi
    status=0
    (
        cd "$dir"
        run_make()
        {
            env -i PATH="$work/bin:$PATH" LC_ALL=C NELLTEST=old \
                MES_PREFIX="${MES_PREFIX:-/tools}" \
                GUILE_LOAD_PATH="${GUILE_LOAD_PATH:-/tools/mes/module:/tools/module}" \
                "$@"
        }
        run_make "$@" || exit $?
        case $id in
            97|98|99|100|101|102|103|104) run_make "$@" ;;
        esac
    ) > "$work/output" 2> "$work/error" || status=$?
    if test "$id" = 77 && ! grep -q diagnostic "$work/error"; then
        echo "Нет предупреждения diagnostic" >&2
        status=1
    fi
    if test "$status" = 0 && cmp -s "$work/expected" "$work/output"; then
        echo "PASS $name"
        passed=$((passed + 1))
    else
        echo "FAIL $name (код $status)"
        diff -u "$work/expected" "$work/output" || :
        cat "$work/error" >&2
        failed=$((failed + 1))
    fi
done
echo "Прошли: $passed, расхождения: $failed"
test "$((passed + failed))" -gt 0 || exit 2
test "$failed" -eq 0
