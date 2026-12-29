# GNU userspace bootstrap — development plan

**Status:** Proposed
**Project:** `nell/bootstrap`
**Scope approved:** Plan and all intermediate build profiles in one MR.
The scratch exception and GNU Mes path were approved. The release choices
and phase boundaries below are submitted for review.

## Purpose and deliverables

Produce an x86_64 GNU C and C++ toolchain from a single AMD64 hex decoder.
The end product of `bs-toolchain` combines GCC, GNU binutils, glibc, its
loader and development files, and installed Linux userspace headers.
The compiler is intended as an input to later NELL builds. The image has
no independent login environment.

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
- [Existing glibc profile](../../nell/system/glibc/03_bin.Dockerfile)

## Agreed design

NELL resolves dependencies from image references. Every profile has its
own source, dependency and binary image. Separate passes use distinct
names to prevent collisions with one another and with distribution
profiles. The early stages use exec-form instructions through the first
kaem. Source archives and selected kaem fragments are consumed locally.
The x86_64 port must keep the TinyCC backend, startup objects, libc
sources and ABI support in agreement. The original i386 output hashes
cannot certify this port.

The proposed compiler sequence uses a C-only GCC, the last GCC series
buildable in C, then a C++98-hosted compiler with C++14 support. A
separate compiler targeting GNU/Linux builds the glibc sysroot. The
native compiler is rebuilt there using GCC's own bootstrap procedure.
The bootstrap releases are private to this graph.

## Implementation stages

- [ ] Stage 1 — reproduce the seed and all stage0 tools from a clean root.
      Require byte equality for hex0 and the upstream AMD64 tool hashes.
- [ ] Stage 2 — build GNU Mes, regenerate the Nyacc parser tables, compile
      the MesCC libraries and match the AMD64 manifest.
- [ ] Stage 3 — compile TinyCC with MesCC, complete its self-compilation,
      then link the next TinyCC and the first GNU make against Mes libc.
- [ ] Stage 4 — install the first shell and archive utilities, build musl,
      retarget TinyCC and repeat both builds. Confirm that the next
      assembler and linker are native ELF64 executables.
- [ ] Stage 5 — build GNU C, refresh musl, and produce the C++14-capable
      compiler. Confirm that it compiles the next GCC sources.
- [ ] Stage 6 — build host generators and export UAPI headers. Use cross
      binutils and freestanding libgcc to build glibc. Complete the cross
      compiler with glibc, libgcc and libstdc++.
- [ ] Stage 7 — build native binutils, arithmetic libraries and GCC. Complete
      GCC bootstrap and export the native files. Check interpreter and
      dependency paths for references to the temporary toolchain.
- [ ] Stage 8 — run the [NELL acceptance checks](../../nell/README.md#проверка-сборки)
      through the normal builder, including its two-build SHA-256 comparison.

### Profile inventory

The stage order below is one valid traversal. The Dockerfile parents
determine which builds can proceed independently.

| Profile | Input release or revision | Output or purpose |
| --- | --- | --- |
| [bs-hex0](../../nell/bootstrap/bs-hex0/03_bin.Dockerfile) | `45d90f5955b6` | Reassemble the AMD64 hex0 seed |
| [bs-hex1](../../nell/bootstrap/bs-hex1/03_bin.Dockerfile) | `45d90f5955b6` | Build hex1 for AMD64 |
| [bs-hex2-min](../../nell/bootstrap/bs-hex2-min/03_bin.Dockerfile) | `45d90f5955b6` | Build hex2-0 for AMD64 |
| [bs-catm](../../nell/bootstrap/bs-catm/03_bin.Dockerfile) | `45d90f5955b6` | Build catm for AMD64 |
| [bs-m0](../../nell/bootstrap/bs-m0/03_bin.Dockerfile) | `45d90f5955b6` | Build M0 for AMD64 |
| [bs-cc-amd64](../../nell/bootstrap/bs-cc-amd64/03_bin.Dockerfile) | `45d90f5955b6` | Build cc_amd64 for AMD64 |
| [bs-m2-min](../../nell/bootstrap/bs-m2-min/03_bin.Dockerfile) | `45d90f5955b6` | Build M2 for AMD64 |
| [bs-blood-elf-min](../../nell/bootstrap/bs-blood-elf-min/03_bin.Dockerfile) | `45d90f5955b6` | Build blood-elf-0 for AMD64 |
| [bs-m1-min](../../nell/bootstrap/bs-m1-min/03_bin.Dockerfile) | `45d90f5955b6` | Build M1-0 for AMD64 |
| [bs-hex2-link](../../nell/bootstrap/bs-hex2-link/03_bin.Dockerfile) | `45d90f5955b6` | Build hex2-1 for AMD64 |
| [bs-m1](../../nell/bootstrap/bs-m1/03_bin.Dockerfile) | `45d90f5955b6` | Build M1 for AMD64 |
| [bs-hex2](../../nell/bootstrap/bs-hex2/03_bin.Dockerfile) | `45d90f5955b6` | Build hex2 for AMD64 |
| [bs-kaem](../../nell/bootstrap/bs-kaem/03_bin.Dockerfile) | `45d90f5955b6` | Build kaem for AMD64 |
| [bs-stage0](../../nell/bootstrap/bs-stage0/03_bin.Dockerfile) | `45d90f5955b6` | Rebuild M2-Planet and build mescc-tools-extra |
| [bs-checksum](../../nell/bootstrap/bs-checksum/03_bin.Dockerfile) | `1.0` | Compile checksum-transcriber with M2-Mesoplanet |
| [bs-simple-patch](../../nell/bootstrap/bs-simple-patch/03_bin.Dockerfile) | `1.0` | Compile simple-patch with M2-Mesoplanet |
| [bs-mes](../../nell/bootstrap/bs-mes/03_bin.Dockerfile) | `0.28` | Compile the GNU Mes interpreter with M2-Planet |
| [bs-nyacc](../../nell/bootstrap/bs-nyacc/03_bin.Dockerfile) | `1.00.2-lb1` | Regenerate the Nyacc C parser using GNU Mes |
| [bs-mescc](../../nell/bootstrap/bs-mescc/03_bin.Dockerfile) | `0.28` | Build MesCC and its x86_64 C runtime |
| [bs-tcc-mes](../../nell/bootstrap/bs-tcc-mes/03_bin.Dockerfile) | `0.9.26` | Bootstrap TinyCC from MesCC and rebuild it with Mes libc |
| [bs-tcc](../../nell/bootstrap/bs-tcc/03_bin.Dockerfile) | `0.9.27` | Build native TinyCC and AMD64 runtime objects |
| [bs-make-seed](../../nell/bootstrap/bs-make-seed/03_bin.Dockerfile) | `3.82` | Build make with TinyCC and Mes libc |
| [bs-patch](../../nell/bootstrap/bs-patch/03_bin.Dockerfile) | `2.5.9` | Build patch with TinyCC and Mes libc |
| [bs-gzip](../../nell/bootstrap/bs-gzip/03_bin.Dockerfile) | `1.2.4` | Build gzip with TinyCC and Mes libc |
| [bs-tar](../../nell/bootstrap/bs-tar/03_bin.Dockerfile) | `1.12` | Build tar with TinyCC and Mes libc |
| [bs-sed-seed](../../nell/bootstrap/bs-sed-seed/03_bin.Dockerfile) | `4.0.9` | Build sed with TinyCC and Mes libc |
| [bs-bzip2](../../nell/bootstrap/bs-bzip2/03_bin.Dockerfile) | `1.0.8` | Build bzip2 with TinyCC and Mes libc |
| [bs-coreutils-seed](../../nell/bootstrap/bs-coreutils-seed/03_bin.Dockerfile) | `5.0` | Build coreutils with TinyCC and Mes libc |
| [bs-oyacc](../../nell/bootstrap/bs-oyacc/03_bin.Dockerfile) | `6.6` | Build oyacc with TinyCC and Mes libc |
| [bs-bash-seed](../../nell/bootstrap/bs-bash-seed/03_bin.Dockerfile) | `2.05b` | Build bash with TinyCC and Mes libc |
| [bs-tcc-static](../../nell/bootstrap/bs-tcc-static/03_bin.Dockerfile) | `0.9.27` | Enable static linking and weak archive symbols in TinyCC |
| [bs-grep-seed](../../nell/bootstrap/bs-grep-seed/03_bin.Dockerfile) | `2.4` | Compile grep with TinyCC |
| [bs-gawk-seed](../../nell/bootstrap/bs-gawk-seed/03_bin.Dockerfile) | `3.0.4` | Compile gawk with TinyCC |
| [bs-diffutils](../../nell/bootstrap/bs-diffutils/03_bin.Dockerfile) | `2.7` | Compile diffutils with TinyCC |
| [bs-m4-seed](../../nell/bootstrap/bs-m4-seed/03_bin.Dockerfile) | `1.4.7` | Compile m4 with TinyCC |
| [bs-musl-seed](../../nell/bootstrap/bs-musl-seed/03_bin.Dockerfile) | `1.1.24` | Build static musl with Mes-hosted TinyCC |
| [bs-tcc-musl](../../nell/bootstrap/bs-tcc-musl/03_bin.Dockerfile) | `0.9.27` | Retarget TinyCC to musl |
| [bs-musl-tcc](../../nell/bootstrap/bs-musl-tcc/03_bin.Dockerfile) | `1.1.24` | Recompile musl after switching TinyCC to musl |
| [bs-tcc-native](../../nell/bootstrap/bs-tcc-native/03_bin.Dockerfile) | `0.9.27` | Rebuild TinyCC with its musl runtime |
| [bs-binutils-seed](../../nell/bootstrap/bs-binutils-seed/03_bin.Dockerfile) | `2.30` | Build GNU as, ld and ar with TinyCC |
| [bs-gcc-seed](../../nell/bootstrap/bs-gcc-seed/03_bin.Dockerfile) | `4.0.4` | Build the first GNU C compiler using TinyCC |
| [bs-musl](../../nell/bootstrap/bs-musl/03_bin.Dockerfile) | `1.2.5` | Build the full bootstrap libc using GCC |
| [bs-findutils](../../nell/bootstrap/bs-findutils/03_bin.Dockerfile) | `4.2.33` | Provide find and xargs for GCC builds |
| [bs-make](../../nell/bootstrap/bs-make/03_bin.Dockerfile) | `4.4.1` | Build GNU make for the GNU toolchain |
| [bs-bash](../../nell/bootstrap/bs-bash/03_bin.Dockerfile) | `5.2.15` | Build a static Bash for configure scripts |
| [bs-gmp](../../nell/bootstrap/bs-gmp/03_bin.Dockerfile) | `6.2.1` | Build static GMP for gcc |
| [bs-mpfr](../../nell/bootstrap/bs-mpfr/03_bin.Dockerfile) | `4.1.0` | Build static MPFR for gcc |
| [bs-mpc](../../nell/bootstrap/bs-mpc/03_bin.Dockerfile) | `1.2.1` | Build static MPC for gcc |
| [bs-gcc-cxx](../../nell/bootstrap/bs-gcc-cxx/03_bin.Dockerfile) | `4.7.4` | Build the first GNU C++ compiler with GCC in C mode |
| [bs-gcc-host](../../nell/bootstrap/bs-gcc-host/03_bin.Dockerfile) | `9.5.0` | Provide a C++14 compiler for cross GCC |
| [bs-gawk](../../nell/bootstrap/bs-gawk/03_bin.Dockerfile) | `5.3.0` | Build gawk for the temporary GNU build environment |
| [bs-grep](../../nell/bootstrap/bs-grep/03_bin.Dockerfile) | `3.11` | Build grep for the temporary GNU build environment |
| [bs-m4](../../nell/bootstrap/bs-m4/03_bin.Dockerfile) | `1.4.19` | Build m4 for the temporary GNU build environment |
| [bs-sed](../../nell/bootstrap/bs-sed/03_bin.Dockerfile) | `4.8` | Build sed for the temporary GNU build environment |
| [bs-bison](../../nell/bootstrap/bs-bison/03_bin.Dockerfile) | `3.8.2` | Build bison for the temporary GNU build environment |
| [bs-coreutils](../../nell/bootstrap/bs-coreutils/03_bin.Dockerfile) | `9.4` | Build coreutils for the temporary GNU build environment |
| [bs-binutils-cross](../../nell/bootstrap/bs-binutils-cross/03_bin.Dockerfile) | `2.41` | Build GNU binutils targeting the glibc sysroot |
| [bs-linux-headers](../../nell/bootstrap/bs-linux-headers/03_bin.Dockerfile) | `6.9.1` | Export x86 Linux userspace headers |
| [bs-gcc-cross](../../nell/bootstrap/bs-gcc-cross/03_bin.Dockerfile) | `15.2.0` | Build GCC and freestanding libgcc before glibc |
| [bs-python](../../nell/bootstrap/bs-python/03_bin.Dockerfile) | `3.8.16` | Provide Python for glibc generators |
| [bs-glibc](../../nell/bootstrap/bs-glibc/03_bin.Dockerfile) | `2.43` | Build glibc, dynamic loader, startup objects and development files |
| [bs-gcc-runtime](../../nell/bootstrap/bs-gcc-runtime/03_bin.Dockerfile) | `15.2.0` | Rebuild cross GCC with glibc, libgcc and libstdc++ |
| [bs-binutils](../../nell/bootstrap/bs-binutils/03_bin.Dockerfile) | `2.41` | Build native glibc binutils with the cross compiler |
| [bs-native-gmp](../../nell/bootstrap/bs-native-gmp/03_bin.Dockerfile) | `6.2.1` | Build GMP for the glibc compiler |
| [bs-native-mpfr](../../nell/bootstrap/bs-native-mpfr/03_bin.Dockerfile) | `4.1.0` | Build MPFR for the glibc compiler |
| [bs-native-mpc](../../nell/bootstrap/bs-native-mpc/03_bin.Dockerfile) | `1.2.1` | Build MPC for the glibc compiler |
| [bs-gcc](../../nell/bootstrap/bs-gcc/03_bin.Dockerfile) | `15.2.0` | Build native GCC, G++ and target runtime libraries |
| [bs-toolchain](../../nell/bootstrap/bs-toolchain/03_bin.Dockerfile) | `15.2.0` | Self-hosted GNU C and C++ toolchain for Linux x86_64 |

## Verification

| Check / reference | Expected outcome | Observed outcome / evidence |
| --- | --- | --- |
| Make registration and resolver | All profiles reachable with consistent versions | 68 targets, 67 prerequisites of `bs-toolchain`. Resolver and target expansion checked locally. |
| Stage0 in a fresh x86_64 chroot per profile | Only the decoder at entry | Local commands reproduced hex0 and matched all 19 entries of `amd64.answers`. |
| Mes and Nyacc | Rebuilt tables, matching AMD64 manifest | Local chroot rebuilt eight Nyacc files. The explicit version substitution first changed `mescc.scm`. Restoring the upstream unset variable and rerunning that portion yielded 13 matching entries. |
| AMD64 port | TinyCC builds and rebuilds itself | MesCC reached the AMD64 compiler translation unit. A completed TinyCC or later toolchain has not been demonstrated. |
| Patch application | Apply against the selected sources | Local patch application succeeded for TinyCC, musl and GCC 4.7. |
| OCI build and reproducibility | All stages meet their acceptance criteria | Not performed. The local checks used chroot without the private registry or Kaniko. |

## Decisions and related ADRs

[ADR-0001](../adr/0001-bootstrap.md) records the scope of the scratch
exception and the trust boundary.

## Deferred work

Adoption by existing NELL profiles and a subsequent LLVM build require
separate review.

## Completion record

Open. Profiles are present for review. No end-to-end build acceptance
has been recorded.
