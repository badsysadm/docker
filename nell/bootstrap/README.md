# Native x86_64 bootstrap

- [Scope, ordered profiles and verification record](../../doc/plans/bootstrap.md)
- [Scratch exception](../../doc/adr/0001-bootstrap.md)
- [NELL build contract](../README.md)

Use `make resolve-deps package=bs-gcc-15.2.0` at the repository root.
The resolver prints the prerequisites in build order. Build each missing
target with the indicated version, then run `make bs-gcc-15.2.0`.
The final image is `bin/bootstrap/bs-gcc-15.2.0` in the configured registry.
Use `make bs-hex0-45d90f5955b6` for the first profile alone.

The existing `make bootstrap` target belongs to the Debian bootstrap.
Changing a recipe or parent under an existing tag also requires refreshing
the affected cached source and dependency images before rebuilding.

The output under `/target/usr` is a native x86_64 GCC and G++ installation
with GNU binutils and static musl. Copy `/target/` into the root of a
downstream build. Supply the shell and other build utilities separately.
The distribution C library and its build dependencies are out of scope.
