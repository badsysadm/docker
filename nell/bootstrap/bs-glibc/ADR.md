# bs-glibc — Build glibc, dynamic loader, startup objects and development files

**Status:** Accepted

## Context

This profile participates in the native userspace bootstrap.

## Decision

[ADR-0001](../../../doc/adr/0001-bootstrap.md) governs this profile.
No additional local exception is recorded.

## Consequences

The output is scoped to the [bootstrap graph](../../../doc/plans/bootstrap.md).

## Alternatives considered

See [ADR-0001](../../../doc/adr/0001-bootstrap.md#alternatives-considered).

## References

- [Build profile](03_bin.Dockerfile)
- [Build contract](../../README.md)
