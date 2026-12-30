#!/bin/sh
# Выполнять вне сборки профиля. Каждый пример получает новый каталог.
set -eu
cases=$(CDPATH= cd -P "$(dirname "$0")/cases" && pwd)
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
case $only in
    [0-9]) only=00$only ;;
    [0-9][0-9]) only=0$only ;;
esac
passed=0
failed=0
for file in "$cases"/[0-9][0-9][0-9]-*.mk; do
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
        006|107) set -- -j1 NELLCLI=yes ;;
        016|017|062|080|091|093|098|100) set -- -j4 NELLCLI=yes all ;;
        020) cp "$cases/sub.mk" "$dir/"
            set -- -s "$@" ;;
        090|092|096)
            if test "$id" = 090; then cp "$cases/overrides.mk" "$dir/"; fi
            set -- -s -j1 'MAKEOVERRIDES=MULTILIB_OSDIRNAMES=m64=../lib INSTALL_HEADERS_DIR=install-headers-cp LIBGCC2_DEBUG_CFLAGS=-g0' all ;;
    esac
    set -- timeout 30 make "$@"
    if test "$id" != 061; then set -- CONFIG_SHELL=/bin/sh "$@"; fi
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
            097|098|099|100|101|102|103|104) run_make "$@" ;;
        esac
    ) > "$work/output" 2> "$work/error" || status=$?
    if test "$id" = 077 && ! grep -q diagnostic "$work/error"; then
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
