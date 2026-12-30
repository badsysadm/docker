#!/bin/sh
# Дополнительные проверки параметров вне сборки.
set -eu
export LC_ALL=C
tools=$(cd "$1" && pwd -P)
gnu=${GNU_PATCH:-patch}
test "$("$gnu" --version | head -n1)" = "GNU patch 2.8"
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
cd "$dir"
umask 022
unset QUOTING_STYLE POSIXLY_CORRECT PATCH_GET VERSION_CONTROL PATCH_VERSION_CONTROL SIMPLE_BACKUP_SUFFIX
check() {
    printf '%s' "$*"
    for tree in gnu scheme; do
        mkdir "$tree"
        (
            cd "$tree"
            printf '%s\n' one "$before" three > 'a b'
            printf '%s\n' '--- "a/a b"' '+++ "b/a b"' '@@ -1,3 +1,3 @@' ' one' '-two' '+TWO' ' three' > p
            rc=0
            if test "$tree" = gnu; then
                "$gnu" -p1 "$@" -i p >stdout 2>stderr || rc=$?
            else
                bwrap --ro-bind "$tools" /tools --dev /dev --bind "$PWD" /src \
                    --chdir /src --setenv MES_PREFIX /tools \
                    --setenv GUILE_LOAD_PATH /tools/mes/module:/tools/module \
                    /tools/mes-m2 -s /tools/patch.scm --gnu -p1 "$@" -i p >stdout 2>stderr || rc=$?
            fi
            echo "$rc" > status
            find . ! -name modes -printf '%y %m %p\n' | sort > modes
        )
    done
    diff -ru --no-dereference gnu scheme
    rm -rf gnu scheme
    echo ' OK'
}
before=two
check -D FEATURE
check -g0
check -o -
check --dry-run
check --verbose --dry-run
check -u -F0
check -V numbered -b
for style in literal shell shell-always c escape; do check --quoting-style="$style"; done
before=TWO
check -R
check -t
check -N
