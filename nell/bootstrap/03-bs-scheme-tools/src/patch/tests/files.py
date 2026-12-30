"""Проверка записи на Linux. Запускать под unshare -Urm вне сборки."""
from contextlib import contextmanager
import errno
import os
from pathlib import Path
import resource
import shutil
import signal
import stat
import subprocess
import sys
import tempfile
import time

GNU = os.environ.get("GNU_PATCH", "patch")
ENV = dict(PATH=os.environ["PATH"], LC_ALL="C", TZ="UTC", MES_PREFIX="/tools",
           GUILE_LOAD_PATH="/tools/mes/module:/tools/module")
HEADER = b"--- a/f\n+++ b/f\n"
CHANGE = HEADER + b"@@ -1 +1 @@\n-old\n+changed\n"
DELETE = b"--- a/f\n+++ /dev/null\n@@ -1 +0,0 @@\n-old\n"
MTIME = 1234567890123456789


@contextmanager
def tree(directory, case):
    size = 4096 if case in ("full", "early-full", "reject-full") else 1048576
    if case == "partial-full":
        size = 12288
    subprocess.run(["mount", "-t", "tmpfs", "-o", f"size={size}", "tmpfs", directory],
                   check=True)
    try:
        f = directory / "f"
        f.write_bytes(b"old\n")
        f.chmod(0o6751)
        os.utime(f, ns=(MTIME, MTIME))
        if case == "backup":
            os.setxattr(f, "user.nell", b"backup")
        if case == "partial-full":
            (directory / "g").write_bytes(b"old\n")
        if case == "collision":
            (directory / ".patch-tmp-0").write_bytes(b"busy")
        if case == "backup-error":
            (directory / "f.orig").mkdir()
        if case == "read-only" or case == "unlink-error":
            subprocess.run(["mount", "-o", "remount,ro", "tmpfs", directory], check=True)
        if case == "interrupt":
            os.mkfifo(directory / "pipe")
        yield f
    finally:
        subprocess.run(["umount", directory], check=True)


def run(root, case, scheme):
    directory = root / "src"
    cmd = [GNU] if not scheme else ["/tools/patch", "--gnu"]
    cmd += ["-p1", "-f"]
    data = CHANGE
    if case in ("backup", "backup-error"):
        cmd.append("-b")
    if case == "partial-full":
        data = CHANGE.replace(b"/f", b"/g") + CHANGE.replace(b"changed", b"x" * 5000)
    if case == "timestamp":
        cmd.append("-Z")
        data = CHANGE.replace(b"+++ b/f", b"+++ b/f\t2020-01-02 00:00:00")
    if case == "reject-full":
        data = CHANGE.replace(b"-old", b"-wrong")
        cmd.append("--no-backup-if-mismatch")
    if case == "unlink-error":
        data = DELETE
    if case == "stdout":
        cmd += ["-o", "-"]
    if case == "interrupt":
        cmd += ["-i", "pipe"]
    if case == "early-full" and scheme:
        (root / "p").write_bytes(data)
        cmd = ["/tools/patch", "/p"]

    def prepare():
        if scheme:
            os.chroot(root)
            os.chdir("/src")
        if case == "file-limit":
            resource.setrlimit(resource.RLIMIT_FSIZE, (2, 2))

    with tree(directory, case) as f, open("/dev/full", "wb") as full:
        before = f.stat()
        with subprocess.Popen(cmd, cwd=directory, env=ENV, preexec_fn=prepare,
                              stdin=subprocess.PIPE, stderr=subprocess.PIPE,
                              stdout=full if case == "stdout" else subprocess.PIPE) as proc:
            if case == "interrupt":
                # Открытие канала подтверждает, что обработчик уже ждёт патч.
                deadline = time.monotonic() + 60
                while True:
                    try:
                        fd = os.open(directory / "pipe", os.O_WRONLY | os.O_NONBLOCK)
                        break
                    except OSError as exc:
                        if exc.errno != errno.ENXIO or time.monotonic() >= deadline or proc.poll() is not None:
                            proc.kill()
                            raise
                        time.sleep(0.02)
                try:
                    proc.terminate()
                    proc.wait(timeout=10)
                finally:
                    os.close(fd)
            try:
                _, errors = proc.communicate(None if case == "interrupt" else data, timeout=60)
            except subprocess.TimeoutExpired:
                proc.kill()
                raise
        if case not in ("backup", "collision", "timestamp"):
            if (not f.exists() or before.st_ino != f.stat().st_ino or
                    f.stat().st_mtime_ns != MTIME or f.read_bytes() != b"old\n"):
                raise AssertionError((case, cmd, "исходный файл изменён", errors))
        if case == "timestamp" and f.stat().st_mtime != 1577923200:
            raise AssertionError((cmd, f.stat().st_mtime))
        if case == "partial-full" and (directory / "g").read_bytes() != b"changed\n":
            raise AssertionError((cmd, errors))
        files = {}
        for path in directory.iterdir():
            st = path.lstat()
            attrs = {key: os.getxattr(path, key) for key in os.listxattr(path)
                     if key.startswith("user.")}
            files[path.name] = (stat.S_IMODE(st.st_mode), st.st_uid, st.st_gid, attrs,
                                path.read_bytes() if path.is_file() else None,
                                st.st_mtime_ns if path.name == "f.orig" and path.is_file() else None)
        return proc.returncode, files, errors


def main():
    if subprocess.check_output([GNU, "--version"], env=ENV).splitlines()[0] != b"GNU patch 2.8":
        sys.exit("Требуется GNU patch 2.8")
    os.umask(0o022)
    failed = 0
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        shutil.copytree(sys.argv[1], root / "tools", symlinks=True)
        (root / "src").mkdir()
        (root / "dev").mkdir()
        (root / "dev/null").touch()
        for case in ("backup", "timestamp", "partial-full", "collision", "full", "early-full", "reject-full",
                     "read-only", "unlink-error", "backup-error", "stdout", "file-limit", "interrupt"):
            expected = run(root, case, False)
            if case == "early-full":
                shutil.copy(sys.argv[2], root / "tools/mes-m2")
            actual = run(root, case, True)
            if case == "early-full":
                shutil.copy(Path(sys.argv[1]) / "mes-m2", root / "tools/mes-m2")
            status = {"backup": 0, "collision": 0, "timestamp": 0, "file-limit": -signal.SIGXFSZ,
                      "interrupt": -signal.SIGTERM}.get(case, 2)
            if actual[:2] != expected[:2] or actual[0] != status:
                print(case, "FAIL", expected, actual, flush=True)
                failed += 1
            else:
                print(case, "OK", status, flush=True)
    sys.exit(int(bool(failed)))


if __name__ == "__main__":
    main()
