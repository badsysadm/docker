"""Сравнение GNU patch и Scheme Patch вне сборки образов."""
import json
import os
from pathlib import Path
import shutil
import stat
import subprocess
import sys
import tempfile

REFERENCE = os.environ.get("GNU_PATCH", "patch")
CASES = Path(__file__).resolve().parent / "cases"
ENV = dict(LC_ALL="C", PATCH=REFERENCE, MES_PREFIX="/tools",
           GUILE_LOAD_PATH="/tools/mes/module:/tools/module")


def tree(directory):
    result = {}
    for path in sorted(directory.rglob("*")):
        mode = path.lstat().st_mode
        data = [stat.filemode(mode)[0], "%04o" % stat.S_IMODE(mode)]
        if stat.S_ISREG(mode):
            data.append(path.read_bytes().decode("utf-8", "surrogateescape"))
        elif stat.S_ISLNK(mode):
            data.append(os.readlink(path))
        result[str(path.relative_to(directory))] = data
    return result


def execute(case, work, scheme):
    target = work / ("scheme" if scheme else "gnu")
    target.mkdir()
    for name, (mode, body) in case["files"].items():
        path = target / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(body.encode())
        path.chmod(int(mode, 8))
    before = tree(target)
    patches = []
    for i, body in enumerate(case["patches"]):
        path = work / ("%d.patch" % i)
        path.write_bytes(body.encode())
        patches.append(str(path))
    if scheme:
        commands = []
        for path in patches:
            commands.append(["unshare", "-Ur", sys.executable, "-c",
                     "import os,sys; os.chroot(sys.argv[1]); os.chdir('/scheme'); "
                     "os.execve('/tools/mes-m2',sys.argv[2:],os.environ)",
                     str(work), "/tools/mes-m2", "-s", "/tools/patch.scm",
                     "--gnu", *case["gnu_args"], "-i", "/" + Path(path).name])
    else:
        commands = [[REFERENCE, *case["gnu_args"], "-i", p] for p in patches]
    log = []
    for command in commands:
        proc = subprocess.run(command, cwd=target, env=ENV, timeout=60,
                              stdin=subprocess.DEVNULL, capture_output=True)
        log.append([proc.stdout.decode(errors="surrogateescape"), proc.stderr.decode(errors="surrogateescape")])
        if proc.returncode:
            break
    files = tree(target)
    extra = {}
    for name in list(files):
        if name.endswith((".rej", ".orig")) and name not in before:
            extra[name] = files.pop(name)
    return [proc.returncode, files], extra, log


def main():
    os.umask(0o022)
    if subprocess.check_output([REFERENCE, "--version"], env=ENV).splitlines()[0] != b"GNU patch 2.8":
        sys.exit("Требуется GNU patch 2.8")
    tools = Path(sys.argv[1]).resolve()
    only = sys.argv[2].zfill(3) if len(sys.argv) > 2 else "*"
    cases = sorted(CASES.glob(only + "-*/case.json"))
    if not cases:
        sys.exit("Нет примеров")
    failed = 0
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        shutil.copytree(tools, root / "tools", symlinks=True)
        (root / "dev").mkdir()
        (root / "dev/null").touch()
        for path in cases:
            case = json.loads(path.read_text())
            g, extra, glog = execute(case, root, False)
            s, sextra, slog = execute(case, root, True)
            result = dict(gnu=g, scheme=s, auxiliary=extra, scheme_auxiliary=sextra, diagnostics=[glog, slog])
            print(path.parent.name, json.dumps(result, ensure_ascii=True), flush=True)
            if g != case["gnu"] or extra != case["auxiliary"] or s != g or sextra != extra or glog != slog:
                failed += 1
                print(path.parent.name, "расхождение", file=sys.stderr)
            for name in ("gnu", "scheme"):
                shutil.rmtree(root / name)
    sys.exit(int(bool(failed)))


if __name__ == "__main__":
    main()
