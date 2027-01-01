"""Сравнение Scheme M4 на Mes с GNU M4 1.4.21 вне сборки."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

CASES = Path(__file__).resolve().parent / "cases"
ENV = dict(LC_ALL="C", MES_PREFIX="/tools",
           GUILE_LOAD_PATH="/tools/mes/module:/tools/module",
           MES_ARENA="16000000", MES_MAX_STRING="2097152")


def execute(cmd, case, work):
    for name, text in case.get("files", {}).items():
        path = work / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(text.encode())
    return subprocess.run([*cmd, *case.get("args", [])], cwd=work, env=dict(ENV, **case.get("env", {})),
                          input=case["stdin"].encode(), capture_output=True, timeout=60)


def check(root, reference, path):
    case = json.loads(path.read_text())
    work = root / "work"
    work.mkdir()
    gnu = execute([reference], case, work)
    frozen = (work / "state").read_bytes() if "resume" in case else None
    shutil.rmtree(work)
    work.mkdir()
    scheme_cmd = [
        "unshare", "-Ur", sys.executable, "-c",
        "import os,sys; os.chroot(sys.argv[1]); os.chdir('/work'); "
        "os.execve('/tools/m4', sys.argv[2:], os.environ)",
        str(root), "/tools/m4",
    ]
    scheme = execute(scheme_cmd, case, work)
    compatible = True
    if frozen is not None:
        # Обе стороны должны прочитать состояние, записанное другой реализацией.
        def resume(cmd):
            return execute(cmd, {"stdin": case["resume"], "args": ["-R", "state"]}, work)

        restored = resume([reference])
        (work / "state").write_bytes(frozen)
        expected = resume([reference])
        actual = resume(scheme_cmd)
        compatible = (restored.returncode == expected.returncode == actual.returncode == 0
                      and restored.stdout == expected.stdout == actual.stdout
                      and restored.stderr == expected.stderr == actual.stderr)
    shutil.rmtree(work)
    ok = (compatible and gnu.returncode == scheme.returncode == case.get("status", 0)
          and gnu.stdout == scheme.stdout)
    if "error" in case:
        ok = ok and all(case["error"].encode() in p.stderr for p in (gnu, scheme))
    else:
        ok = ok and gnu.stderr == scheme.stderr
    print("PASS" if ok else "FAIL", path.stem, flush=True)
    if not ok:
        for p in (gnu, scheme):
            print(p.returncode, repr(p.stdout[:500]), repr(p.stderr[:500]), file=sys.stderr)
    return ok


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit("run.py TOOLS [NNN]")
    reference = shutil.which(os.environ.get("GNU_M4", "m4"))
    if not reference or subprocess.check_output([reference, "--version"], env=ENV).splitlines()[0] != b"m4 (GNU M4) 1.4.21":
        sys.exit("Требуется GNU M4 1.4.21")
    only = sys.argv[2].zfill(3) if len(sys.argv) == 3 else "*"
    paths = sorted(CASES.glob(only + "-*.json"))
    if not paths:
        sys.exit("Нет примеров")
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        shutil.copytree(sys.argv[1], root / "tools", symlinks=True)
        failed = sum(not check(root, str(Path(reference).resolve()), path) for path in paths)
    print(f"PASS {len(paths) - failed}, FAIL {failed}")
    sys.exit(int(bool(failed)))


if __name__ == "__main__":
    main()
