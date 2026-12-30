"""Проверки диалога GNU patch и Scheme Patch на псевдотерминале Linux."""
import errno
import os
from pathlib import Path
import pty
import select
import signal
import stat
import sys
import tempfile
import time


def execute(command, scenario):
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        reverse = scenario == "reverse"
        (root / "f").write_bytes(b"new\n" if reverse else b"old\n")
        filename = "f" if reverse else "other"
        (root / "p").write_text(
            f"--- a/{filename}\n+++ b/{filename}\n@@ -1 +1 @@\n-old\n+new\n")
        prompt, answer = ((b"Assume -R? [n] ", b"y\n") if reverse
                          else (b"File to patch: ", b"f\n"))
        pid, fd = pty.fork()
        if pid == 0:
            os.chdir(tmp)
            os.execvpe(command[0], command + ["-p1", "-i", "p"],
                       dict(PATH=os.environ["PATH"], LC_ALL="C"))
        log = b""
        sent = False
        deadline = time.monotonic() + 60
        try:
            while True:
                if not select.select([fd], [], [], max(0, deadline - time.monotonic()))[0]:
                    os.kill(pid, signal.SIGKILL)
                    raise TimeoutError(log)
                try:
                    chunk = os.read(fd, 4096)
                except OSError as exc:
                    if exc.errno != errno.EIO:
                        raise
                    break
                if not chunk:
                    break
                log += chunk
                if not sent and log.endswith(prompt):
                    os.write(fd, answer)
                    sent = True
        finally:
            os.close(fd)
            _, status = os.waitpid(pid, 0)
        if not sent or status:
            raise RuntimeError(command, status, log)
        return log, {p.name: (stat.S_IMODE(p.stat().st_mode), p.read_bytes())
                     for p in root.iterdir()}


def main():
    tools = str(Path(sys.argv[1]).resolve())
    scheme = ["bwrap", "--ro-bind", tools, "/tools", "--dev", "/dev",
              "--bind", ".", "/src", "--chdir", "/src",
              "--setenv", "MES_PREFIX", "/tools",
              "--setenv", "GUILE_LOAD_PATH", "/tools/mes/module:/tools/module",
              "/tools/mes-m2", "-s", "/tools/patch.scm", "--gnu"]
    for scenario in ("reverse", "choose"):
        expected = execute([os.environ.get("GNU_PATCH", "patch")], scenario)
        actual = execute(scheme, scenario)
        if actual != expected:
            sys.exit(f"{scenario}: {expected!r} != {actual!r}")
        print(scenario, "OK")


if __name__ == "__main__":
    main()
