# C-translit.h.in uses one hexadecimal code point per input string.
# Each replacement ends in two NULs, including the literal terminator.
BEGIN { print "#include <stdint.h>" }
/^[ \t]*(#|$)/ { next }
{
    if (!match($0, /^"\\x[0-9a-fA-F]+"[ \t]+/)) exit 1
    from[++n] = substr($0, 1, RLENGTH)
    line = substr($0, RLENGTH + 1)
    if (!match(line, /^"([^"\\]|\\["\\])*"/)) exit 1
    to[n] = substr(line, 1, RLENGTH)
    value = substr(line, 2, RLENGTH - 2)
    gsub(/\\["\\]/, "x", value)
    offset[n] = total + 0
    total += length(value) + 2
}
END {
    print "#define NTRANSLIT", n
    print "static const uint32_t translit_from_idx[] = {"
    for (i=1; i<=n; i++) print 2*(i-1) ","
    print "};\nstatic const wchar_t translit_from_tbl[] ="
    for (i=1; i<=n; i++) print "L" from[i] (i<n ? " L\"\\0\"" : ";")
    print "static const uint32_t translit_to_idx[] = {"
    for (i=1; i<=n; i++) print offset[i] ","
    print "};\nstatic const wchar_t translit_to_tbl[] ="
    for (i=1; i<=n; i++) print "L" to[i] (i<n ? " L\"\\0\\0\"" : " L\"\\0\";")
}
