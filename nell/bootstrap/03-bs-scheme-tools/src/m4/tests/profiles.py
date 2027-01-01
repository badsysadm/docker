"""Сравнить генерацию файлов M4 в профилях Flex и Automake вне сборки."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from run import ENV
from upstream import invoke


def prepare(root, tools):
    shutil.copytree(tools, root / "tools", symlinks=True)
    # mkskel.sh принимает путь к исполняемому файлу, а не командную строку.
    driver = root / "scheme-m4"
    driver.write_text('#!/bin/sh\nexec unshare -Ur chroot . /tools/m4 "$@"\n')
    driver.chmod(0o755)


def flex(root, source):
    src = root / "src"
    src.mkdir()
    for name in ("mkskel.sh", "flex.skl", "flexint.h", "tables_shared.h", "tables_shared.c"):
        shutil.copyfile(source / "src" / name, src / name)
    # В конце конвейера стоит sed. Ошибка самого M4 тоже должна прервать тест.
    return ["bash", "-e", "-o", "pipefail", "src/mkskel.sh", "src", None, "2.6.4"]


def automake(root, source, prereq):
    # Два conftest.ac из configure Automake 1.19. Состояние создаёт сборка Autoconf.
    lib = source / "lib"
    (root / "m4sugar").mkdir()
    shutil.copyfile(lib / "m4sugar/foreach.m4", root / "m4sugar/foreach.m4")
    for name in ("autoconf.m4f", "trailer.m4"):
        shutil.copyfile(lib / "autoconf" / name, root / name)
    (root / "conftest.ac").write_text(("AC_PREREQ([2.65])\n" if prereq else "")
                                      + "AC_INIT(smoke-test, 1)\nAC_OUTPUT\n")
    # autom4te 2.73 использует именно сокращённое имя --fatal-warning.
    return [None, "--nesting-limit=1024", "--gnu", "--include=.", "--debug=aflq",
            "--fatal-warning", "--debugfile=trace", "--trace=AC_INIT", "--trace=AC_SUBST",
            "--reload-state=autoconf.m4f", "--undefine=__m4_version__",
            "trailer.m4", "conftest.ac"]


def check(name, args, reference):
    results = []
    env = dict(ENV, PATH=os.environ["PATH"])
    with tempfile.TemporaryDirectory() as tmp:
        for program in (reference, "./scheme-m4"):
            root = Path(tmp) / str(len(results))
            root.mkdir()
            if results:
                prepare(root, args.tools)
            if name == "flex":
                cmd = flex(root, args.flex)
            else:
                cmd = automake(root, args.autoconf, name == "automake-prereq")
            cmd[cmd.index(None)] = program
            try:
                proc = invoke(cmd, b"", args.timeout, cwd=root, env=env)
            except subprocess.TimeoutExpired:
                print(f"FAIL {name} {program} timeout")
                return False
            if proc.returncode or not proc.stdout:
                print(f"FAIL {name} {program} status={proc.returncode} "
                      f"stdout={len(proc.stdout)} stderr={proc.stderr[:300]!r}")
                return False
            output = {"skel.c" if name == "flex" else "stdout": proc.stdout,
                      "stderr": proc.stderr}
            if name != "flex":
                trace = root / "trace"
                if not trace.exists() or b"AC_INIT" not in trace.read_bytes():
                    print(f"FAIL {name} {program} missing AC_INIT trace")
                    return False
                output["trace"] = trace.read_bytes()
            results.append(output)
    gnu, scheme = results
    for key, expected in gnu.items():
        actual = scheme[key]
        if expected != actual:
            offset = next((i for i, (a, b) in enumerate(zip(expected, actual)) if a != b),
                          min(len(expected), len(actual)))
            print(f"FAIL {name} {key} offset={offset} "
                  f"GNU={expected[offset:offset+80]!r} Scheme={actual[offset:offset+80]!r}")
            return False
    print(f"PASS {name} stdout={len(proc.stdout)}")
    return True


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tools", type=Path)
    parser.add_argument("--flex", type=Path, help="исходники Flex 2.6.4")
    parser.add_argument("--autoconf", type=Path, help="дерево сборки Autoconf 2.73")
    parser.add_argument("--timeout", type=int, default=600)
    args = parser.parse_args()
    if not (args.flex or args.autoconf):
        parser.error("Укажите --flex или --autoconf")
    reference = shutil.which(os.environ.get("GNU_M4", "m4"))
    if not reference or subprocess.check_output([reference, "--version"], env=ENV).splitlines()[0] != b"m4 (GNU M4) 1.4.21":
        parser.error("Требуется GNU M4 1.4.21")
    cases = ["flex"] if args.flex else []
    if args.autoconf:
        cases.extend(["automake-smoke", "automake-prereq"])
    failed = sum(not check(name, args, str(Path(reference).resolve())) for name in cases)
    raise SystemExit(int(bool(failed)))


if __name__ == "__main__":
    main()
