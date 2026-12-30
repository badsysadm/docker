#!/bin/sh
# Запускать вне bootstrap. Первый аргумент — распакованный выпуск GNU patch.
set -eu
if test "$#" != 3; then
    echo "Использование: sh upstream.sh patch-2.8 /tools каталог-результатов" >&2
    exit 2
fi
export LC_ALL=C
if test -n "${GNU_TEST_BUILD:-}"; then
    GNU_TEST_BUILD=$(cd "$GNU_TEST_BUILD" && pwd -P)
    export GNU_TEST_BUILD
fi
srcdir=$(cd "$1/tests" && pwd -P)
tools=$(cd "$2" && pwd -P)
mkdir -p "$3/tests"
abs_top_builddir=$(cd "$3" && pwd -P)
export abs_top_builddir srcdir
work=$abs_top_builddir/tests
export PATCH=$abs_top_builddir/patch
export SCHEME_TOOLS=$tools
cat > "$PATCH" <<'EOF'
#!/bin/sh
set -eu
case "$PWD" in
    "$abs_top_builddir"/tests/tmp.*)
        sub=${PWD#"$abs_top_builddir"/tests/}
        dir=$abs_top_builddir/tests/${sub%%/*}
        wd=$PWD ;;
    /) dir=$abs_top_builddir/empty; wd=/ ;;
    *) exit 2 ;;
esac
exec bwrap --ro-bind "$SCHEME_TOOLS" /tools --dev /dev --bind "$dir" "$dir" \
    --chdir "$wd" --setenv MES_PREFIX /tools \
    --setenv GUILE_LOAD_PATH /tools/mes/module:/tools/module \
    /tools/mes-m2 -s /tools/patch.scm --gnu "$@"
EOF
chmod 755 "$PATCH"
mkdir -p "$abs_top_builddir/empty"
cd "$work"
awk '/^TESTS =/{p=1;next} p && !NF{exit} p{print $1}' "$srcdir/Makefile.am" > cases
test "$(wc -l < cases)" -eq 49 || exit 2
xargs -P "${JOBS:-4}" -n 1 sh -c '
    rc=0
    timeout 600 bash "$srcdir/$1" > "$1.log" 2>&1 || rc=$?
    case "$rc" in
        0) if grep -q "skipping this test" "$1.log"; then status=SKIP
           else status=PASS; fi ;;
        1) status=FAIL ;;
        77) status=SKIP ;;
        *) status=ERROR ;;
    esac
    if grep -Eq "Segmentation fault|^Aborted|^bwrap:|^[+]Status: (139|134)$" "$1.log"; then status=ERROR; fi
    printf "%s %s\n" "$1" "$status" > "$1.status"
' sh < cases
# Сопоставляем журнал ожидаемого отказа со сборкой эталона.
# Одинакового ненулевого кода для этого недостаточно.
while read -r name; do
    if test -n "${GNU_TEST_BUILD:-}" &&
       grep -qx ':test-result: XFAIL' "$GNU_TEST_BUILD/tests/$name.trs" &&
       grep -qx "$name FAIL" "$name.status"; then
        sed -e '/^XFAIL /d' -e "s|$GNU_TEST_BUILD/src/patch|PATCH|g" \
            "$GNU_TEST_BUILD/tests/$name.log" > "$name.reference"
        sed "s|$PATCH|PATCH|g" "$name.log" > "$name.actual"
        if cmp -s "$name.reference" "$name.actual"; then
            printf '%s XFAIL\n' "$name"
            continue
        fi
    fi
    cat "$name.status"
done < cases > ../results
cat ../results
if grep -Eq " (ERROR|FAIL|SKIP)$" ../results; then exit 1; fi
