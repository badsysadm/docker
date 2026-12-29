# 41-bs-gcc-15.2.0 — Bootstrap static GCC and G++ on x86_64 musl

**Status:** Accepted

## Context

The compiler must be usable by downstream builds without carrying
the bootstrap environment.

## Decision

[ADR-0001](../../../doc/adr/0001-bootstrap.md) governs this profile.
Combine the staged GNU binutils and static musl installations with
the result of native GCC bootstrap. Default to static linking.

## Consequences

The output targets x86_64 Linux with musl. It has no dynamic loader,
shell or distribution package manager.

## Alternatives considered

Building the distribution C library here would require a second ABI,
a separate compiler target and additional host tools.

## References

- [Build profile](03_bin.Dockerfile)
- [Build contract](../../README.md)
