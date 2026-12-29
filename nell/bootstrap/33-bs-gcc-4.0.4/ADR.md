# 33-bs-gcc-4.0.4 — Build the first GNU C compiler using TinyCC

**Status:** Accepted

## Context

The initial compiler can compile C but has no C++ front end. The
full C library needs GNU compiler features.

## Decision

[ADR-0001](../../../doc/adr/0001-bootstrap.md) governs this profile.
Build only the C compiler and its static runtime from release sources.
Use the bundled parser and the unmodified target system headers.

## Consequences

This compiler is temporary. It supplies the C implementation for the
full musl build and the later C++ bootstrap.

## Alternatives considered

Starting with a current GCC release would require an existing C++
compiler.

## References

- [Build profile](03_bin.Dockerfile)
- [Build contract](../../README.md)
