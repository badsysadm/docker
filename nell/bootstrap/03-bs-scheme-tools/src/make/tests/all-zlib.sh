#!/bin/sh
# Сравнить сборку zlib в копиях настроенного дерева профиля 10.
set -eu
if test "$#" != 3; then
    echo "Использование: sh all-zlib.sh BINUTILS ROOT SCHEME_MAKE" >&2
    exit 2
fi
src=$(realpath "$1")
root=$(realpath "$2")
scheme=$(realpath "$3")
gnu=$(command -v "${GNU_MAKE:-make}")
gnu=$(realpath "$gnu")
test -x "$scheme" && test -x "$root/usr/bin/tcc" || exit 2
work=$(mktemp -d /tmp/scheme-make-zlib.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
trap 'exit 2' HUP INT TERM

build()
{
    dir=$work/$goal-$1
    mkdir -p "$dir/bin"
    ln -s "$2" "$dir/bin/make"
    ln -s "$root/usr/bin/tcc" "$dir/bin/tcc"
    cp -a "$src/Makefile" "$src/Makefile.in" "$src/configure" \
        "$src/config.status" "$src/zlib" "$dir/"
    rm -f "$dir/zlib/libz.a" "$dir"/zlib/libz_a-*.o
    (
        cd "$dir"
        if test "$goal" = all; then cd zlib; fi
        env -i PATH="$dir/bin:$PATH" LC_ALL=C CONFIG_SHELL=/bin/sh \
            MES_PREFIX="${MES_PREFIX:-/tools}" \
            GUILE_LOAD_PATH="${GUILE_LOAD_PATH:-/tools/mes/module:/tools/module}" \
            make "-j$3" MAKEINFO=true \
            "CC=tcc -nostdinc -I$root/usr/lib/tcc/include -I$root/usr/include" "$goal"
    )
    test -s "$dir/zlib/libz.a"
}

for goal in all all-zlib; do
    build gnu "$gnu" 1
    for jobs in 1 4; do
        build "scheme-$jobs" "$scheme" "$jobs"
        cmp "$work/$goal-gnu/zlib/libz.a" "$work/$goal-scheme-$jobs/zlib/libz.a"
        echo "PASS $goal -j$jobs"
    done
done
