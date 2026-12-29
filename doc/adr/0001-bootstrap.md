# ADR-0001: Bootstrap the NELL userspace toolchain from scratch

**Status:** Accepted
**Date:** 2026-12-29

## Context

The first compiler cannot depend on an installed distribution compiler,
C runtime, package manager or command interpreter. Importing any of these
through the ordinary dependency image would move a substantial executable
dependency outside the source chain. Linux x86_64 and the existing OCI
builder are available.

## Decision

Restrict the scratch exception to [bootstrap](../../nell/bootstrap).
Source acquisition stays outside the execution root. Start with one
auditable AMD64 hex decoder. Derive the first shell from the same seed.
Use GNU Mes and regenerate Nyacc tables before compiling TinyCC.

Use the output of each predecessor as build input. The initial images
carry intermediate compiler state, including Scheme modules and runtime
sources, because the next compiler reads those files at fixed paths.
A bootstrap image can carry a complete temporary tool environment.
It has no Debian control file or dependency installation step.

Permit freestanding code, static temporary libc and archive-only or
non-PIC objects where the initial compiler cannot yet build shared
libraries. Use musl as the sole target C library for the native GNU
toolchain. The first TinyCC still runs on the C library bundled with
Mes. Once GCC can compile musl, replace the reduced seed library with
the full static build. Export only GNU binutils, musl and the final
GCC installation. Distribution libc builds belong to downstream profiles.

## Consequences

The bootstrap does not require an existing ELF compiler inside the build
root. Trust still extends to the decoder, source material, release scripts,
source preparation and execution infrastructure. Checksums alone do not
establish provenance. Intermediate images are unsuitable as distribution
packages. Reusing a cached environment also reuses all of its inputs.

## Alternatives considered

- A Debian compiler or a prebuilt shell would shorten the chain and enlarge
  the initial executable inputs.
- The alternative stack-machine compiler route would introduce an extra
  intermediate program in place of the agreed GNU Mes path.

## References

- [Build contract](../../nell/README.md)
- [Bootstrap plan](../plans/bootstrap.md)
- [First executable](../../nell/bootstrap/bs-hex0-45d90f5955b6/03_bin.Dockerfile)
- [Native compiler](../../nell/bootstrap/bs-gcc-15.2.0/03_bin.Dockerfile)
