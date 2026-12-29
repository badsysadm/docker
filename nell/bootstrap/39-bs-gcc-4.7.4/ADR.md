# 39-bs-gcc-4.7.4 — Build the first GNU C++ compiler with GCC in C mode

**Status:** Accepted

## Context

The seed GCC has a C front end only. Current GCC sources require a
C++ compiler.

## Decision

[ADR-0001](../../../doc/adr/0001-bootstrap.md) governs this profile.
Use the last GCC release series that accepts a C compiler for the
first C++ front end. Reuse the config.sub supplied by binutils to
recognize the musl target.

## Consequences

The initial C++ runtime is static and single-threaded. It is used to
build the next compiler.

## Alternatives considered

A prebuilt C++ compiler would add a second executable input.

## References

- [Build profile](03_bin.Dockerfile)
- [Build contract](../../README.md)
