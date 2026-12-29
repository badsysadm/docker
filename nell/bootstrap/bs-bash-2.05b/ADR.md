# bs-bash-2.05b — Build bash with TinyCC and Mes libc

**Status:** Accepted

## Context

The configure scripts and Makefile recipes need a POSIX shell. The
initial command interpreter cannot execute them.

## Decision

[ADR-0001](../../../doc/adr/0001-bootstrap.md) governs this profile.
Build a single temporary shell with TinyCC using the release parser
and install it as /bin/sh.

## Consequences

No parser generator is required. The shell remains in the build
environment and is excluded from the final toolchain.

## Alternatives considered

The standard dash build runs shell scripts to generate sources before
the first shell would be available.

## References

- [Build profile](03_bin.Dockerfile)
- [Build contract](../../README.md)
