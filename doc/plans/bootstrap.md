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
The source stage streams each archive from wget to tar and
selects upstream build recipes. The scratch stages receive source data
and selected parent outputs. Generated configure scripts from release
archives remain part of the trusted sources. The first executable is
`bootstrap-seeds/POSIX/AMD64/hex0-seed` (229 bytes).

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
sources and ABI support in agreement.

The two digits before `bs-` give the build order from 01 to 41.
Use the component name for a single profile. GCC, musl and TinyCC
include releases in their names to distinguish builds. The two TinyCC
0.9.27 profiles use different C libraries. The Mes build handles static
linkage and weak symbols before the first make. The musl build supplies
strtod for GCC. Stage0 names follow the intermediate programs it builds.

### Temporary tools

The source stage unpacks archives before the scratch build starts.
Stage0 builds kaem, a small command interpreter. It runs the early
recipes until Bash provides /bin/sh. The simple-patch build executes
M2-Mesoplanet directly. Later profiles use the shell and make.
All four GCC releases use the upstream install-headers-cp target. This
removes the need to build gzip, tar and bzip2 in the scratch environment.
The first Bash uses the release parser and supplies /bin/sh. Its shell
builtins do not cover commands that make launches directly.

| Tools | Consumer |
| --- | --- |
| make, patch | The first make builds patch. The Coreutils, Bash, musl and GCC recipes apply source patches. |
| sh, grep, sed | musl configure, the Binutils configure scripts and generated make rules |
| gawk | Binutils configuration and the GCC option generators. TinyCC needs integer operands in the increment and decrement expressions in eval.c. |
| cmp, diff | GCC compares bootstrap objects with cmp and checks the assembler's .eh_frame output with diff -b. Without diff, GCC 4.7.4 classified the assembler as buggy. |
| m4 | GMP generates its assembly configuration with M4 after the switch to musl. |
| find | GCC enumerates stage 3 objects for comparison. Build the two supporting libraries and find alone. |

Coreutils builds 24 programs. The table lists uses observed in the local
builds or read directly from the corresponding recipes. An invocation
during configure may be a feature probe. These observations do not prove
that every fallback would fail without the command.

| Programs | Consumer |
| --- | --- |
| basename, cat, chmod, cp, dirname, expr, ln, ls, mkdir, mv, rm, rmdir, sleep, tr | Binutils configure and make rules |
| install, touch | Bash headers and installation of the shell and build tools |
| true | make invokes the external command as RANLIB for the first musl archive |
| echo | GMP install-data-hook invokes the external command through make |
| env | GCC 4.7.4 libcpp runs depcomp with temporary variables. Coreutils supplies rpl_putenv because the Mes putenv stub discards them. |
| od, wc | GMP checks the floating-point representation and counts M4 output bytes |
| sort, tail, uniq | GCC configure and libtool symbol checks, including the assembler output comparison |

The first GNU C compiler builds the full musl release and the arithmetic
libraries. The next compiler is built as C and supplies G++. Its successor
provides C++14 for the final GCC bootstrap. Older tool names ending in
`linux-gnu` reflect the historical configuration scripts. They run in
the same native AMD64 environment and link against static musl.

## Implementation stages

- [ ] Stage 1 — rebuild the decoder and the AMD64 Stage0 tools.
- [ ] Stage 2 — build GNU Mes, regenerate Nyacc tables and build the MesCC libraries.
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
| [01-bs-hex0](../../nell/bootstrap/01-bs-hex0/03_bin.Dockerfile) | `45d90f5955b6` | Reassemble the AMD64 hex0 seed | None |
| [02-bs-hex1](../../nell/bootstrap/02-bs-hex1/03_bin.Dockerfile) | `45d90f5955b6` | Build hex1 for AMD64 | `01-bs-hex0` |
| [03-bs-hex2-0](../../nell/bootstrap/03-bs-hex2-0/03_bin.Dockerfile) | `45d90f5955b6` | Build hex2-0 for AMD64 | `01-bs-hex0`, `02-bs-hex1` |
| [04-bs-catm](../../nell/bootstrap/04-bs-catm/03_bin.Dockerfile) | `45d90f5955b6` | Build catm for AMD64 | `01-bs-hex0`, `03-bs-hex2-0` |
| [05-bs-m0](../../nell/bootstrap/05-bs-m0/03_bin.Dockerfile) | `45d90f5955b6` | Build M0 for AMD64 | `04-bs-catm`, `01-bs-hex0` |
| [06-bs-cc-amd64](../../nell/bootstrap/06-bs-cc-amd64/03_bin.Dockerfile) | `45d90f5955b6` | Build cc_amd64 for AMD64 | `01-bs-hex0`, `05-bs-m0` |
| [07-bs-m2](../../nell/bootstrap/07-bs-m2/03_bin.Dockerfile) | `45d90f5955b6` | Build M2 for AMD64 | `06-bs-cc-amd64`, `01-bs-hex0` |
| [08-bs-blood-elf-0](../../nell/bootstrap/08-bs-blood-elf-0/03_bin.Dockerfile) | `45d90f5955b6` | Build blood-elf-0 for AMD64 | `01-bs-hex0`, `07-bs-m2` |
| [09-bs-m1-0](../../nell/bootstrap/09-bs-m1-0/03_bin.Dockerfile) | `45d90f5955b6` | Build M1-0 for AMD64 | `08-bs-blood-elf-0`, `01-bs-hex0` |
| [10-bs-hex2-1](../../nell/bootstrap/10-bs-hex2-1/03_bin.Dockerfile) | `45d90f5955b6` | Build hex2-1 for AMD64 | `01-bs-hex0`, `09-bs-m1-0` |
| [11-bs-m1](../../nell/bootstrap/11-bs-m1/03_bin.Dockerfile) | `45d90f5955b6` | Build M1 for AMD64 | `01-bs-hex0`, `10-bs-hex2-1` |
| [12-bs-hex2](../../nell/bootstrap/12-bs-hex2/03_bin.Dockerfile) | `45d90f5955b6` | Build hex2 for AMD64 | `01-bs-hex0`, `11-bs-m1` |
| [13-bs-kaem](../../nell/bootstrap/13-bs-kaem/03_bin.Dockerfile) | `45d90f5955b6` | Build kaem for AMD64 | `01-bs-hex0`, `12-bs-hex2` |
| [14-bs-stage0](../../nell/bootstrap/14-bs-stage0/03_bin.Dockerfile) | `45d90f5955b6` | Rebuild M2-Planet and build mescc-tools-extra | `01-bs-hex0`, `13-bs-kaem` |
| [15-bs-simple-patch](../../nell/bootstrap/15-bs-simple-patch/03_bin.Dockerfile) | `1.0` | Compile simple-patch with M2-Mesoplanet | `14-bs-stage0` |
| [16-bs-mes](../../nell/bootstrap/16-bs-mes/03_bin.Dockerfile) | `0.28` | Compile the GNU Mes interpreter with M2-Planet | `15-bs-simple-patch` |
| [17-bs-nyacc](../../nell/bootstrap/17-bs-nyacc/03_bin.Dockerfile) | `1.00.2-lb1` | Regenerate the Nyacc C parser using GNU Mes | `16-bs-mes`, `15-bs-simple-patch` |
| [18-bs-mescc](../../nell/bootstrap/18-bs-mescc/03_bin.Dockerfile) | `0.28` | Build MesCC and its x86_64 C runtime | `17-bs-nyacc`, `15-bs-simple-patch` |
| [19-bs-tcc-0.9.26](../../nell/bootstrap/19-bs-tcc-0.9.26/03_bin.Dockerfile) | `0.9.26` | Bootstrap TinyCC from MesCC and rebuild it with Mes libc | `16-bs-mes`, `18-bs-mescc`, `15-bs-simple-patch` |
| [20-bs-tcc-0.9.27-mes](../../nell/bootstrap/20-bs-tcc-0.9.27-mes/03_bin.Dockerfile) | `0.9.27` | Build native TinyCC and AMD64 runtime objects | `16-bs-mes`, `15-bs-simple-patch`, `19-bs-tcc-0.9.26` |
| [21-bs-make](../../nell/bootstrap/21-bs-make/03_bin.Dockerfile) | `3.82` | Build make with TinyCC and Mes libc | `15-bs-simple-patch`, `20-bs-tcc-0.9.27-mes` |
| [22-bs-patch](../../nell/bootstrap/22-bs-patch/03_bin.Dockerfile) | `2.5.9` | Build patch with TinyCC and Mes libc | `21-bs-make`, `15-bs-simple-patch` |
| [23-bs-sed](../../nell/bootstrap/23-bs-sed/03_bin.Dockerfile) | `4.0.9` | Build sed with TinyCC and Mes libc | `22-bs-patch`, `15-bs-simple-patch` |
| [24-bs-coreutils](../../nell/bootstrap/24-bs-coreutils/03_bin.Dockerfile) | `5.0` | Build coreutils with TinyCC and Mes libc | `23-bs-sed`, `15-bs-simple-patch` |
| [25-bs-bash](../../nell/bootstrap/25-bs-bash/03_bin.Dockerfile) | `2.05b` | Build bash with TinyCC and Mes libc | `24-bs-coreutils`, `15-bs-simple-patch` |
| [26-bs-grep](../../nell/bootstrap/26-bs-grep/03_bin.Dockerfile) | `2.4` | Compile grep with TinyCC | `25-bs-bash`, `15-bs-simple-patch` |
| [27-bs-gawk](../../nell/bootstrap/27-bs-gawk/03_bin.Dockerfile) | `3.0.4` | Compile gawk with TinyCC | `26-bs-grep`, `15-bs-simple-patch` |
| [28-bs-diffutils](../../nell/bootstrap/28-bs-diffutils/03_bin.Dockerfile) | `2.7` | Compile diffutils with TinyCC | `27-bs-gawk`, `15-bs-simple-patch` |
| [29-bs-musl-1.1.24](../../nell/bootstrap/29-bs-musl-1.1.24/03_bin.Dockerfile) | `1.1.24` | Build static musl with Mes-hosted TinyCC | `28-bs-diffutils`, `15-bs-simple-patch` |
| [30-bs-tcc-0.9.27-musl](../../nell/bootstrap/30-bs-tcc-0.9.27-musl/03_bin.Dockerfile) | `0.9.27` | Retarget TinyCC to musl | `29-bs-musl-1.1.24`, `20-bs-tcc-0.9.27-mes` |
| [31-bs-m4](../../nell/bootstrap/31-bs-m4/03_bin.Dockerfile) | `1.4.7` | Compile m4 with TinyCC | `15-bs-simple-patch`, `30-bs-tcc-0.9.27-musl` |
| [32-bs-binutils](../../nell/bootstrap/32-bs-binutils/03_bin.Dockerfile) | `2.30` | Build GNU as, ld and ar with TinyCC | `31-bs-m4` |
| [33-bs-gcc-4.0.4](../../nell/bootstrap/33-bs-gcc-4.0.4/03_bin.Dockerfile) | `4.0.4` | Build the first GNU C compiler using TinyCC | `32-bs-binutils`, `31-bs-m4` |
| [34-bs-musl-1.2.5](../../nell/bootstrap/34-bs-musl-1.2.5/03_bin.Dockerfile) | `1.2.5` | Build the full bootstrap libc using GCC | `33-bs-gcc-4.0.4` |
| [35-bs-findutils](../../nell/bootstrap/35-bs-findutils/03_bin.Dockerfile) | `4.2.33` | Build find for GCC bootstrap comparison | `33-bs-gcc-4.0.4`, `34-bs-musl-1.2.5` |
| [36-bs-gmp](../../nell/bootstrap/36-bs-gmp/03_bin.Dockerfile) | `6.2.1` | Build static GMP for gcc | `35-bs-findutils` |
| [37-bs-mpfr](../../nell/bootstrap/37-bs-mpfr/03_bin.Dockerfile) | `4.1.0` | Build static MPFR for gcc | `36-bs-gmp` |
| [38-bs-mpc](../../nell/bootstrap/38-bs-mpc/03_bin.Dockerfile) | `1.2.1` | Build static MPC for gcc | `37-bs-mpfr` |
| [39-bs-gcc-4.7.4](../../nell/bootstrap/39-bs-gcc-4.7.4/03_bin.Dockerfile) | `4.7.4` | Build the first GNU C++ compiler with GCC in C mode | `32-bs-binutils`, `38-bs-mpc`, `15-bs-simple-patch` |
| [40-bs-gcc-9.5.0](../../nell/bootstrap/40-bs-gcc-9.5.0/03_bin.Dockerfile) | `9.5.0` | Build a C++14 compiler for native GCC | `39-bs-gcc-4.7.4` |
| [41-bs-gcc-15.2.0](../../nell/bootstrap/41-bs-gcc-15.2.0/03_bin.Dockerfile) | `15.2.0` | Bootstrap static GCC and G++ on x86_64 musl | `32-bs-binutils`, `40-bs-gcc-9.5.0`, `34-bs-musl-1.2.5` |

## Verification

| Check / reference | Expected outcome | Observed outcome / evidence |
| --- | --- | --- |
| Make registration and resolver | All profiles reachable with consistent versions | 41 targets, 75 direct profile references, 40 prerequisites of `41-bs-gcc-15.2.0`. Resolver and target expansion checked locally. |
| Stage0 in a fresh x86_64 chroot per profile | Only the decoder at entry | Built the AMD64 tools from local archives using the source-stage extraction commands. |
| Mes and Nyacc | Rebuild the parser tables | A local chroot regenerated eight Nyacc files. |
| AMD64 port | TinyCC builds and rebuilds itself | MesCC built TinyCC and all three self-compilation passes completed locally. |
| First shell | Run shell commands and pipelines | Bash built with the release parser and ran a pipeline without yacc. |
| Static musl and GNU tools | Build and execute a program and the assembler and linker | The reduced musl linked a C program. GNU M4, as and ld ran in the local chroot. |
| First GNU C compiler | Compile, link and execute a static C program | The local GCC 4.0.4 build succeeded after corrections to the generated options, static runtime and header installation. The resulting AMD64 binary ran in the chroot. |
| Full musl | Build static libraries and headers using GCC | GCC 4.0.4 built musl 1.2.5 and linked a static printf example. The same example also linked against the seed library after including its TinyCC variadic helper. |
| Findutils | Build against full musl | Built only gnulib/lib, lib and find/find with the musl __freadahead patch. |
| Temporary utilities | Identify consumers and remove unused builds | Local chroot runs used file-open monitoring on the tool directories. Removing true broke musl and removing echo broke GMP installation. GCC 4.0.4 installed its headers with cp and linked a static C program without tar. |
| GCC 4.7.4 configuration | Check the assembler and libcpp dependency probes | Without diff, the assembler probe returned buggy. With diff it returned yes. With the Coreutils replacement for putenv, libcpp selected gcc3. The corrected awk generated TARGET_USE_FANCY_MATH_387. The full C++ build remains unverified. |
| Arithmetic libraries | Compile and link using the temporary tools | MPFR detected both AMD64 floating-point formats without cache overrides. A static MPC program verified (3 + 4i) squared equals -7 + 24i. Libtool issued nonfatal ldconfig warnings during static installation. |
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
