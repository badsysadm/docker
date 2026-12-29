# 30-bs-tcc-0.9.27-musl — Retarget TinyCC to musl

**Status:** Accepted

## Context

The first TinyCC targets musl while still using the Mes implementation
of strtod. That runtime misreads decimal constants in GCC.

## Decision

[ADR-0001](../../../doc/adr/0001-bootstrap.md) governs this profile.
Recompile TinyCC with its own musl target before building GNU tools.

## Consequences

The compiler and its outputs now use the same C runtime. This pass
shares the source tree and image with the retargeting step.

## Alternatives considered

Shipping the first compiler would leave the GCC real-number conversion
code dependent on the temporary runtime.

## References

- [Build profile](03_bin.Dockerfile)
- [Build contract](../../README.md)
