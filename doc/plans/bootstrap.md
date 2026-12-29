# GNU userspace bootstrap — development plan

**Status:** Proposed
**Project:** `nell/bootstrap`
**Scope approved:** Plan and all intermediate build profiles in one MR.
The scratch exception and GNU Mes path were approved. The release choices
and phase boundaries below are submitted for review.

## Purpose and deliverables

Build a native static GCC and G++ toolchain for x86_64 Linux with musl.
The final image contains GNU binutils, musl headers, startup objects,
static libraries and the GCC installation. Earlier compilers, shells and
build tools stay in the intermediate images.

## Exclusions and dependencies

Linux provides the syscall ABI. No kernel, firmware, bootloader, init
system, Debian archive or LLVM build is in scope. The existing root
`make bootstrap` continues to build the Debian bootstrap environment.

The source fetcher, registry and Kaniko are external infrastructure.
The source stage downloads hash-pinned inputs, unpacks archives and
selects upstream build recipes. The scratch stages receive source data
and selected parent outputs. Generated configure scripts from release
archives remain part of the trusted sources. The first executable is
`bootstrap-seeds/POSIX/AMD64/hex0-seed` (229 bytes, SHA-256
`66c95985e668f20f2465c2b876f83fef066fd7c8c2dd3adb51a969f2d7120c8b`).

## References

- [Build contract](../../nell/README.md)
- [Development workflow](../internal/documentation.md)
- [Plan rules](../internal/plans.md)
- [Profile entry point](../../nell/bootstrap/README.md)
- [Stage0 source tree and gitlinks](https://github.com/oriansj/stage0-posix/tree/45d90f5955b6907dc6cdea9ebafce558359edcd3)
- [AMD64 assembly sequence](https://github.com/oriansj/stage0-posix-amd64/blob/82efa0d6be1c9bb993a7a62af1cccd8d2cda91f6/mescc-tools-mini-kaem.kaem)
- [Pinned bootstrap recipes and patches](https://github.com/fosslinux/live-bootstrap/tree/390b0f2633f1fbcf0da8120fae580df6ab81e178/steps)
- [GNU Mes](https://www.gnu.org/software/mes/)
- [GCC prerequisites](https://gcc.gnu.org/install/prerequisites.html)
- [musl source releases](https://musl.libc.org/releases/)
- [musl build requirements](https://git.musl-libc.org/cgit/musl/tree/INSTALL?h=v1.2.5)

## Agreed design

NELL resolves dependencies from image references. Every profile has its
own source, dependency and binary image. Separate passes use distinct
names to prevent collisions with one another and with distribution
profiles. The early stages use exec-form instructions through the first
kaem. Source archives and selected kaem fragments are consumed locally.
The x86_64 port must keep the TinyCC backend, startup objects, libc
sources and ABI support in agreement. The original i386 output hashes
cannot certify this port.

The first shell runs the configure scripts and make recipes. Bash uses
the C parser shipped in its release. The same shell remains available
as `/bin/sh` through the final GCC build. GNU make, sed, grep and awk
also have one build each. The initial diffutils supplies cmp for GCC
bootstrap. M4 follows the switch to musl because the Mes runtime lacks
functions it calls. GMP consumes M4. Findutils provides find and xargs.

The seed awk fails while scanning the MPFR floating-point probe. The
MPFR dependency stage supplies the AMD64 formats through a local
`config.site`. The probes compiled by GCC 4.0.4 confirmed little-endian
IEEE double and extended precision in 16 bytes for long double.

The first GNU C compiler builds the full musl release and the arithmetic
libraries. The next compiler is built as C and supplies G++. Its successor
provides C++14 for the final GCC bootstrap. Older tool names ending in
`linux-gnu` reflect the historical configuration scripts. They run in
the same native AMD64 environment and link against static musl.

## Implementation stages

- [ ] Stage 1 — reproduce the seed and the AMD64 stage0 manifest.
- [ ] Stage 2 — build GNU Mes, regenerate Nyacc tables and match the
      AMD64 manifest after building the MesCC libraries.
- [ ] Stage 3 — compile TinyCC with MesCC, complete its self-compilation,
      and build the first GNU make and shell.
- [ ] Stage 4 — compile the reduced musl, retarget TinyCC, compile M4
      and obtain GNU as, ld and ar. Check native ELF output.
- [ ] Stage 5 — build GCC in C mode and use it to rebuild full musl.
      Build GMP, MPFR and MPC once for the native host.
- [ ] Stage 6 — build G++ and then the C++14 compiler. Run GCC's native
      bootstrap and link C and C++ examples using the exported tree.
      Verify that neither example needs a dynamic loader.
- [ ] Stage 7 — run the [NELL acceptance checks](../../nell/README.md#проверка-сборки)
      including the normal builder's two-build SHA-256 comparison.

### Profile inventory

Inputs include source images as well as binary environments. Each parent
is listed once per profile. The stage order below is one valid traversal. The Dockerfile parents
determine which builds can proceed independently.

| Profile | Input release or revision | Output or purpose | Direct profile inputs |
| --- | --- | --- | --- |
| [bs-hex0](../../nell/bootstrap/bs-hex0/03_bin.Dockerfile) | `45d90f5955b6` | Reassemble the AMD64 hex0 seed | None |
| [bs-hex1](../../nell/bootstrap/bs-hex1/03_bin.Dockerfile) | `45d90f5955b6` | Build hex1 for AMD64 | `bs-hex0` |
| [bs-hex2-min](../../nell/bootstrap/bs-hex2-min/03_bin.Dockerfile) | `45d90f5955b6` | Build hex2-0 for AMD64 | `bs-hex0`, `bs-hex1` |
| [bs-catm](../../nell/bootstrap/bs-catm/03_bin.Dockerfile) | `45d90f5955b6` | Build catm for AMD64 | `bs-hex0`, `bs-hex2-min` |
| [bs-m0](../../nell/bootstrap/bs-m0/03_bin.Dockerfile) | `45d90f5955b6` | Build M0 for AMD64 | `bs-catm`, `bs-hex0` |
| [bs-cc-amd64](../../nell/bootstrap/bs-cc-amd64/03_bin.Dockerfile) | `45d90f5955b6` | Build cc_amd64 for AMD64 | `bs-hex0`, `bs-m0` |
| [bs-m2-min](../../nell/bootstrap/bs-m2-min/03_bin.Dockerfile) | `45d90f5955b6` | Build M2 for AMD64 | `bs-cc-amd64`, `bs-hex0` |
| [bs-blood-elf-min](../../nell/bootstrap/bs-blood-elf-min/03_bin.Dockerfile) | `45d90f5955b6` | Build blood-elf-0 for AMD64 | `bs-hex0`, `bs-m2-min` |
| [bs-m1-min](../../nell/bootstrap/bs-m1-min/03_bin.Dockerfile) | `45d90f5955b6` | Build M1-0 for AMD64 | `bs-blood-elf-min`, `bs-hex0` |
| [bs-hex2-link](../../nell/bootstrap/bs-hex2-link/03_bin.Dockerfile) | `45d90f5955b6` | Build hex2-1 for AMD64 | `bs-hex0`, `bs-m1-min` |
| [bs-m1](../../nell/bootstrap/bs-m1/03_bin.Dockerfile) | `45d90f5955b6` | Build M1 for AMD64 | `bs-hex0`, `bs-hex2-link` |
| [bs-hex2](../../nell/bootstrap/bs-hex2/03_bin.Dockerfile) | `45d90f5955b6` | Build hex2 for AMD64 | `bs-hex0`, `bs-m1` |
| [bs-kaem](../../nell/bootstrap/bs-kaem/03_bin.Dockerfile) | `45d90f5955b6` | Build kaem for AMD64 | `bs-hex0`, `bs-hex2` |
| [bs-stage0](../../nell/bootstrap/bs-stage0/03_bin.Dockerfile) | `45d90f5955b6` | Rebuild M2-Planet and build mescc-tools-extra | `bs-hex0`, `bs-kaem` |
| [bs-checksum](../../nell/bootstrap/bs-checksum/03_bin.Dockerfile) | `1.0` | Compile checksum-transcriber with M2-Mesoplanet | `bs-stage0` |
| [bs-simple-patch](../../nell/bootstrap/bs-simple-patch/03_bin.Dockerfile) | `1.0` | Compile simple-patch with M2-Mesoplanet | `bs-checksum` |
| [bs-mes](../../nell/bootstrap/bs-mes/03_bin.Dockerfile) | `0.28` | Compile the GNU Mes interpreter with M2-Planet | `bs-checksum`, `bs-simple-patch` |
| [bs-nyacc](../../nell/bootstrap/bs-nyacc/03_bin.Dockerfile) | `1.00.2-lb1` | Regenerate the Nyacc C parser using GNU Mes | `bs-checksum`, `bs-mes` |
| [bs-mescc](../../nell/bootstrap/bs-mescc/03_bin.Dockerfile) | `0.28` | Build MesCC and its x86_64 C runtime | `bs-checksum`, `bs-nyacc` |
| [bs-tcc-mes](../../nell/bootstrap/bs-tcc-mes/03_bin.Dockerfile) | `0.9.26` | Bootstrap TinyCC from MesCC and rebuild it with Mes libc | `bs-checksum`, `bs-mescc` |
| [bs-tcc](../../nell/bootstrap/bs-tcc/03_bin.Dockerfile) | `0.9.27` | Build native TinyCC and AMD64 runtime objects | `bs-checksum`, `bs-tcc-mes` |
| [bs-make-seed](../../nell/bootstrap/bs-make-seed/03_bin.Dockerfile) | `3.82` | Build make with TinyCC and Mes libc | `bs-checksum`, `bs-tcc` |
| [bs-patch](../../nell/bootstrap/bs-patch/03_bin.Dockerfile) | `2.5.9` | Build patch with TinyCC and Mes libc | `bs-checksum`, `bs-make-seed` |
| [bs-gzip](../../nell/bootstrap/bs-gzip/03_bin.Dockerfile) | `1.2.4` | Build gzip with TinyCC and Mes libc | `bs-checksum`, `bs-patch` |
| [bs-tar](../../nell/bootstrap/bs-tar/03_bin.Dockerfile) | `1.12` | Build tar with TinyCC and Mes libc | `bs-checksum`, `bs-gzip` |
| [bs-sed-seed](../../nell/bootstrap/bs-sed-seed/03_bin.Dockerfile) | `4.0.9` | Build sed with TinyCC and Mes libc | `bs-checksum`, `bs-tar` |
| [bs-bzip2](../../nell/bootstrap/bs-bzip2/03_bin.Dockerfile) | `1.0.8` | Build bzip2 with TinyCC and Mes libc | `bs-checksum`, `bs-sed-seed` |
| [bs-coreutils-seed](../../nell/bootstrap/bs-coreutils-seed/03_bin.Dockerfile) | `5.0` | Build coreutils with TinyCC and Mes libc | `bs-bzip2`, `bs-checksum` |
| [bs-bash-seed](../../nell/bootstrap/bs-bash-seed/03_bin.Dockerfile) | `2.05b` | Build bash with TinyCC and Mes libc | `bs-checksum`, `bs-coreutils-seed` |
| [bs-tcc-static](../../nell/bootstrap/bs-tcc-static/03_bin.Dockerfile) | `0.9.27` | Enable static linking and weak archive symbols in TinyCC | `bs-bash-seed`, `bs-checksum` |
| [bs-grep-seed](../../nell/bootstrap/bs-grep-seed/03_bin.Dockerfile) | `2.4` | Compile grep with TinyCC | `bs-checksum`, `bs-tcc-static` |
| [bs-gawk-seed](../../nell/bootstrap/bs-gawk-seed/03_bin.Dockerfile) | `3.0.4` | Compile gawk with TinyCC | `bs-checksum`, `bs-grep-seed` |
| [bs-diffutils](../../nell/bootstrap/bs-diffutils/03_bin.Dockerfile) | `2.7` | Compile diffutils with TinyCC | `bs-checksum`, `bs-gawk-seed` |
| [bs-musl-seed](../../nell/bootstrap/bs-musl-seed/03_bin.Dockerfile) | `1.1.24` | Build static musl with Mes-hosted TinyCC | `bs-checksum`, `bs-diffutils` |
| [bs-tcc-musl](../../nell/bootstrap/bs-tcc-musl/03_bin.Dockerfile) | `0.9.27` | Retarget TinyCC to musl | `bs-musl-seed`, `bs-tcc-static` |
| [bs-m4-seed](../../nell/bootstrap/bs-m4-seed/03_bin.Dockerfile) | `1.4.7` | Compile m4 with TinyCC | `bs-checksum`, `bs-tcc-musl` |
| [bs-binutils-seed](../../nell/bootstrap/bs-binutils-seed/03_bin.Dockerfile) | `2.30` | Build GNU as, ld and ar with TinyCC | `bs-m4-seed` |
| [bs-gcc-seed](../../nell/bootstrap/bs-gcc-seed/03_bin.Dockerfile) | `4.0.4` | Build the first GNU C compiler using TinyCC | `bs-binutils-seed`, `bs-m4-seed` |
| [bs-musl](../../nell/bootstrap/bs-musl/03_bin.Dockerfile) | `1.2.5` | Build the full bootstrap libc using GCC | `bs-gcc-seed` |
| [bs-findutils](../../nell/bootstrap/bs-findutils/03_bin.Dockerfile) | `4.2.33` | Provide find and xargs for GCC builds | `bs-gcc-seed`, `bs-musl` |
| [bs-gmp](../../nell/bootstrap/bs-gmp/03_bin.Dockerfile) | `6.2.1` | Build static GMP for gcc | `bs-findutils` |
| [bs-mpfr](../../nell/bootstrap/bs-mpfr/03_bin.Dockerfile) | `4.1.0` | Build static MPFR for gcc | `bs-gmp` |
| [bs-mpc](../../nell/bootstrap/bs-mpc/03_bin.Dockerfile) | `1.2.1` | Build static MPC for gcc | `bs-mpfr` |
| [bs-gcc-cxx](../../nell/bootstrap/bs-gcc-cxx/03_bin.Dockerfile) | `4.7.4` | Build the first GNU C++ compiler with GCC in C mode | `bs-binutils-seed`, `bs-checksum`, `bs-mpc` |
| [bs-gcc-host](../../nell/bootstrap/bs-gcc-host/03_bin.Dockerfile) | `9.5.0` | Build a C++14 compiler for native GCC | `bs-gcc-cxx` |
| [bs-toolchain](../../nell/bootstrap/bs-toolchain/03_bin.Dockerfile) | `15.2.0` | Bootstrap static GCC and G++ on x86_64 musl | `bs-binutils-seed`, `bs-gcc-host`, `bs-musl` |

## Verification

| Check / reference | Expected outcome | Observed outcome / evidence |
| --- | --- | --- |
| Make registration and resolver | All profiles reachable with consistent versions | 46 targets, 83 direct profile references, 45 prerequisites of `bs-toolchain`. Resolver and target expansion checked locally. |
| Stage0 in a fresh x86_64 chroot per profile | Only the decoder at entry | Local commands reproduced hex0 and matched all 19 entries of `amd64.answers`. |
| Mes and Nyacc | Rebuilt tables, matching AMD64 manifest | Local chroot rebuilt eight Nyacc files. The explicit version substitution first changed `mescc.scm`. Restoring the upstream unset variable and rerunning that portion yielded 13 matching entries. |
| AMD64 port | TinyCC builds and rebuilds itself | MesCC built TinyCC and all three self-compilation passes completed locally. |
| First shell | Run shell commands and pipelines | Bash built with the release parser and ran a pipeline without yacc. |
| Static musl and GNU tools | Build and execute a program and the assembler and linker | The reduced musl linked a C program. GNU M4, as and ld ran in the local chroot. |
| First GNU C compiler | Compile, link and execute a static C program | The local GCC 4.0.4 build succeeded after corrections to the generated options, static runtime and header installation. The resulting AMD64 binary ran in the chroot. |
| Full musl | Build static libraries and headers using GCC | GCC 4.0.4 built musl 1.2.5 and linked a static printf example. The same example also linked against the seed library after including its TinyCC variadic helper. |
| Findutils | Build against full musl | The included gnulib lacked a musl branch. The local build completed using musl's __freadahead. |
| Patch application | Apply against the selected sources | Local patch application succeeded for TinyCC, musl and GCC 4.7. |
| OCI build and reproducibility | All stages meet their acceptance criteria | Not performed. The local checks used chroot without the private registry or Kaniko. |

## Decisions and related ADRs

[ADR-0001](../adr/0001-bootstrap.md) records the scope of the scratch
exception and the trust boundary.

## Deferred work

A later glibc build needs a GNU target compiler, Linux UAPI headers
and its own host tools. The musl compiler can build that compiler.
The transition, Python and distribution packaging are outside this graph.

## Completion record

Open. Profiles are present for review. No end-to-end build acceptance
has been recorded.
