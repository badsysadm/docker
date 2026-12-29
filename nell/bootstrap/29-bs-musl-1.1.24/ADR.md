# 29-bs-musl-1.1.24 — Build static musl with Mes-hosted TinyCC

**Status:** Accepted

## Context

The first compiler cannot compile complex arithmetic or assemble every
optimized AMD64 routine in the release.

## Decision

[ADR-0001](../../../doc/adr/0001-bootstrap.md) governs this profile.
Use a static seed library with the generic C implementations of math,
floating-point environment and memset. Use the compiler-provided
variadic interface and an external AMD64 syscall stub for four to six
arguments.

## Consequences

The seed lacks complex functions and hardware floating-point environment
control. Its headers belong to TinyCC. The full GCC-built musl replaces
the seed before the final toolchain is assembled.

## Alternatives considered

Using the seed in the exported toolchain would expose these limitations
to downstream packages.

## References

- [Build profile](03_bin.Dockerfile)
- [Build contract](../../README.md)
