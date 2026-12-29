# 20-bs-tcc-0.9.27-mes — Build native TinyCC and AMD64 runtime objects

**Status:** Accepted

## Context

The initial C runtime assumes a different calling convention for some
variadic functions and signal handlers.

## Decision

[ADR-0001](../../../doc/adr/0001-bootstrap.md) governs this profile.
Keep the temporary compiler static. Use direct AMD64 references and
match the kernel signal frame and the C calling convention for
nonlocal jumps.

## Consequences

These runtime changes are limited to programs linked against Mes libc.
The compiler that targets musl uses the musl startup objects.

## Alternatives considered

Reusing the unmodified runtime leaves the first make unable to resume
after a child exits.

## References

- [Build profile](03_bin.Dockerfile)
- [Build contract](../../README.md)
