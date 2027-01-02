# Translate glibc .sym expressions to immediate operands for the target compiler.
{ sub(/^[ \t]+/, ""); sub(/[ \t]+$/, "") }
/^#/ { print; next }
!NF { next }
!started { print "void dummy(void) {"; started = 1 }
$1 != "--" {
    name = $1
    if (NF > 1) sub(/^[^ \t]+[ \t]+/, "")
    printf "asm (\"/* GLIBC_CONST %s %%0 */\" : : \"i\" ((long int) (%s)));\n", name, $0
}
END { if (started) print "}" }
