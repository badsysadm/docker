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
if test "$only" = no-shell; then
    tools=$(dirname "$program")
    test -x "$tools/mes-m2" || { echo "Нужен каталог инструментов профиля 03" >&2; exit 2; }
    MES_PREFIX=/tools
    GUILE_LOAD_PATH=/tools/mes/module:/tools/module
fi

run_case()
{
    dir=$work/$name-$mode
    mkdir "$dir"
    cp "$file" "$dir/Makefile"
    expected=$(sed -n '1s/^# expect: //p' "$file")
    test -n "$expected" || { echo "Нет эталона для $name" >&2; exit 2; }
    if test "$expected" = "<empty>"; then
        : > "$work/expected"
    else
        printf '%b\n' "$expected" > "$work/expected"
    fi
    if test "$id" -ge 132; then
        if ! test -x "$work/probe"; then
            set -- -std=c99 -Wall -Wextra -Werror
            if test "$mode" = no-shell; then set -- -static "$@"; fi
            cc "$@" "$cases/../probe.c" -o "$work/probe"
        fi
        cp "$work/probe" "$dir/probe"
    fi

    jobs=1
    if test "$mode" = parallel; then jobs=4; fi
    set -- "-j$jobs" NELLCLI=yes all
    case $id in
        006|107) set -- -j1 NELLCLI=yes ;;
        020) cp "$cases/sub.mk" "$dir/"
            set -- -s "$@" ;;
        090|092|096)
            if test "$id" = 090; then cp "$cases/overrides.mk" "$dir/"; fi
            set -- -s -j1 'MAKEOVERRIDES=MULTILIB_OSDIRNAMES=m64=../lib INSTALL_HEADERS_DIR=install-headers-cp LIBGCC2_DEBUG_CFLAGS=-g0' all ;;
    esac
    case $mode in
        no-shell)
            mkdir "$dir/tools" "$dir/tmp"
            cp -R "$tools/mes" "$tools/module" "$tools/mes-m2" "$program" "$dir/tools/"
            for source in run expand rules; do cp "$tools/$source.scm" "$dir/tools/"; done
            set -- timeout 30 unshare -Ur chroot "$dir" "/tools/${program##*/}" "$@" ;;
        direct) set -- timeout 30 make "$@" ;;
        *) set -- CONFIG_SHELL=/bin/sh timeout 30 make "$@" ;;
    esac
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
            097|098|099|100|101|102|103|104|142) run_make "$@" ;;
        esac
    ) > "$work/output" 2> "$work/error" || status=$?
    if test "$id" = 077 && ! grep -q diagnostic "$work/error"; then
        echo "Нет предупреждения diagnostic" >&2
        status=1
    fi
    valid=no
    case $id in
        143) diagnostic=probe-failed ;;
        144) diagnostic=missing-input-144 ;;
        145) diagnostic=expansion-145 ;;
        *) diagnostic= ;;
    esac
    if test -n "$diagnostic"; then
        case "$id/$status" in
            143/7|14[345]/[12])
                if grep -Fq "$diagnostic" "$work/error"; then valid=yes; fi ;;
        esac
    elif test "$status" = 0; then
        if test "$id" != 146 || grep -Fq probe-failed "$work/error"; then valid=yes; fi
    fi
    if test "$valid" = yes && cmp -s "$work/expected" "$work/output"; then
        echo "PASS $name [$mode]"
        passed=$((passed + 1))
    else
        echo "FAIL $name [$mode] (код $status)"
        diff -u "$work/expected" "$work/output" || :
        cat "$work/error" >&2
        failed=$((failed + 1))
    fi
}

passed=0
failed=0
for file in "$cases"/[0-9][0-9][0-9]-*.mk; do
    name=${file##*/}
    id=${name%%-*}
    case $only/$id in
        /*|"$id/$id") ;;
        argv/13[2-9]|argv/14[01]|errors/14[3-6]|bootstrap/14[7-9]|bootstrap/150) ;;
        matrix/*|no-shell/*) if test "$id" -lt 132; then continue; fi ;;
        *) continue ;;
    esac
    case $id in
        061) modes=direct ;;
        016|017|062|080|091|093|098|100) modes=parallel ;;
        13[2-9]|14[0-9]|150) modes="direct shell parallel" ;;
        *) modes=shell ;;
    esac
    if test "$only" = no-shell; then modes=no-shell; fi
    for mode in $modes; do run_case; done
done
echo "Прошли: $passed, расхождения: $failed"
test "$((passed + failed))" -gt 0 || exit 2
test "$failed" -eq 0
