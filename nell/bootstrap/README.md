# Native x86_64 bootstrap

- [Scope, ordered profiles and verification record](../../doc/plans/bootstrap.md)
- [Scratch exception](../../doc/adr/0001-bootstrap.md)
- [NELL build contract](../README.md)

Use `make resolve-deps package=bs-toolchain` at the repository root.
The resolver prints the prerequisites in build order. Build each missing
target with the indicated version, then run `make bs-toolchain`.
The final image is `bin/bootstrap/bs-toolchain` in the configured registry.
Use `make bs-hex0` for the first profile alone.

The existing `make bootstrap` target belongs to the Debian bootstrap.
Changing a recipe or parent under an existing tag also requires refreshing
the affected cached source and dependency images before rebuilding.
