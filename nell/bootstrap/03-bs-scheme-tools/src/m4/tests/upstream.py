"""Сравнить все нумерованные примеры из дистрибутива GNU M4 1.4.21."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import shutil
import signal
import subprocess
import tempfile

from run import ENV


def invoke(cmd, data, timeout, **kwargs):
    # При таймауте завершаем и команды, которые M4 запустил через syscmd.
    with subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                          stderr=subprocess.PIPE, start_new_session=True, **kwargs) as proc:
        try:
            out, err = proc.communicate(data, timeout=timeout)
        except subprocess.TimeoutExpired:
            try:
                os.killpg(proc.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            proc.communicate()
            raise
        return subprocess.CompletedProcess(cmd, proc.returncode, out, err)


def compare(root, check, reference, timeout):
    lines = check.read_bytes().split(b"\n")
    options = lines[2].decode().split("extra options: ", 1)[1].split()
    data = subprocess.check_output(["sed", "-e", "/^dnl @/d", "-e", r"/^\^D$/q", check])
    env = dict(ENV, PATH=str(Path(reference).parent) + ":" + os.environ["PATH"], M4PATH="examples")
    with tempfile.TemporaryDirectory(dir=root) as tmp:
        work = Path(tmp)
        shutil.copytree(check.parent.parent / "examples", work / "examples")
        (work / "Makefile").touch()
        args = ["-d", *options, "-"]
        try:
            gnu = invoke(["m4", *args], data, timeout, executable=reference, env=env, cwd=work)
        except subprocess.TimeoutExpired:
            return "FAIL " + check.name + " GNU timeout"
        if gnu.returncode == 77:
            return "SKIP " + check.name
        if gnu.returncode != int(lines[1].split()[-1]):
            return "FAIL " + check.name + " GNU status " + str(gnu.returncode)
    with tempfile.TemporaryDirectory(dir=root) as tmp:
        work = Path(tmp)
        shutil.copytree(check.parent.parent / "examples", work / "examples")
        (work / "Makefile").touch()
        (work / "dev").mkdir()
        (work / "dev/null").touch()
        shutil.copytree(root / "tools", work / "tools", symlinks=True)
        (work / "tmp").mkdir()
        if (root / "bin").exists():
            shutil.copytree(root / "bin", work / "bin", symlinks=True)
            if (root / "lib").exists():
                shutil.copytree(root / "lib", work / "lib")
        env["PATH"] = "/tools:/bin"
        try:
            cmd = [shutil.which("unshare"), "-Ur", shutil.which("chroot"), ".", "/tools/m4"]
            scheme = invoke([*cmd, *args], data, timeout, env=env, cwd=work)
        except subprocess.TimeoutExpired:
            return "FAIL " + check.name + " timeout"
    differences = [key for key in ("returncode", "stdout", "stderr")
                   if getattr(gnu, key) != getattr(scheme, key)]
    if differences:
        return "FAIL " + check.name + " " + " ".join(differences)
    return "PASS " + check.name


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tools", type=Path)
    parser.add_argument("source", type=Path)
    parser.add_argument("--runtime", type=Path, help="Корень окружения BusyBox с bin и lib")
    parser.add_argument("-j", type=int, default=1)
    parser.add_argument("--timeout", type=int, default=120)
    parser.add_argument("--case", default="[0-9][0-9][0-9]")
    args = parser.parse_args()
    reference = shutil.which(os.environ.get("GNU_M4", "m4"))
    if not reference or subprocess.check_output([reference, "--version"], env=ENV).splitlines()[0] != b"m4 (GNU M4) 1.4.21":
        parser.error("Требуется GNU M4 1.4.21")
    checks = sorted((args.source.resolve() / "checks").glob(args.case + ".*"))
    if not checks or (args.case == "[0-9][0-9][0-9]" and len(checks) != 242):
        parser.error("Проверьте каталог checks GNU M4 1.4.21 и номер примера")
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        shutil.copytree(args.tools, root / "tools", symlinks=True)
        if args.runtime:
            (root / "bin").mkdir()
            shutil.copyfile(args.runtime / "bin/busybox", root / "bin/busybox")
            (root / "bin/busybox").chmod(0o755)
            for tool in ("sh", "mkdir", "rmdir", "mktemp", "rm", "cat", "sed"):
                (root / "bin" / tool).symlink_to("busybox")
            loader = args.runtime / "lib/ld-musl-x86_64.so.1"
            if loader.exists():
                (root / "lib").mkdir()
                shutil.copy2(loader, root / "lib" / loader.name)
        with ThreadPoolExecutor(args.j) as pool:
            binary = str(Path(reference).resolve())
            results = []
            for line in pool.map(lambda f: compare(root, f, binary, args.timeout), checks):
                results.append(line)
                print(line, flush=True)
    print(", ".join(f"{key} {sum(line.startswith(key) for line in results)}"
                    for key in ("PASS", "SKIP", "FAIL")))
    raise SystemExit(int(any(line.startswith("FAIL") for line in results)))


if __name__ == "__main__":
    main()
