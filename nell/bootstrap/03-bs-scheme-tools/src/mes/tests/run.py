"""Штатные проверки GNU Mes 0.28 и регрессии NELL вне сборки."""
import argparse
from collections import Counter
import hashlib
import json
import os
from pathlib import Path
import re
import resource
import shutil
import signal
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
EXPANDED = "scaffold/boot/60-let-syntax-expanded.scm"
GC = "cases/001-gc-stack-bounds.scm"
NELL = {
    GC: b"32932",
    "cases/002-unsetenv.scm": (
        b"LC_ALL=C\nLC_ALL=#f\nNELL=#f\nNELL_MORE=two\nNELL_LAST=#f\n#f#f\nNELL=new"
    ),
}


def manifest(source, suite, variable):
    script = (source / "build-aux" / f"check-{suite}.sh").read_text()
    match = re.search(r'^' + variable + r'="([^"]*)"', script, re.M)
    if not match:
        raise ValueError(f"Нет списка {variable}")
    return match[1].split()


def collect(source, profile):
    boot = manifest(source, "boot", "boot_tests")
    mes = manifest(source, "mes", "mes_tests")
    files = {str(p.relative_to(source)) for pattern in ("scaffold/boot/*.scm", "tests/*.test")
             for p in source.glob(pattern)}
    extra = sorted(files.difference(boot, mes))
    if (len(boot), len(mes), len(extra)) != (80, 35, 12) or set(boot + mes + extra) != files:
        raise ValueError("Состав тестов отличается от GNU Mes 0.28")
    nell = list(NELL) if profile == "03" else [GC]
    return {"boot": boot, "mes": mes, "extra": extra, "nell": nell}


def prepare_expanded(work):
    # Пример переопределяет типы Mes устаревшими номерами. Оставляем
    # определения интерпретатора, как в штатном 60-let-syntax.scm.
    path = work / EXPANDED
    text = path.read_text()
    for definition in ("  (define <cell:symbol> 11)\n", "  (define <cell:vector> 14)\n"):
        if text.count(definition) != 1:
            raise ValueError(f"Изменилось определение типа в {EXPANDED}: {definition.strip()}")
        text = text.replace(definition, "")
    path.write_text(text)


def prepare(source, prefix, work):
    # Штатные сценарии используют относительные пути и меняют MES_BOOT.
    for name in ("tests", "scaffold/boot", "build-aux"):
        shutil.copytree(source / name, work / name)
    for name in ("mes/module", "module"):
        shutil.copytree(prefix / name, work / name)
    # Некоторые .test вызывают $MES без кавычек. Сохраняем короткий путь
    # и параметры после того, как сценарий выбрал загрузчик и размер арены.
    wrapper = work / "mes-test"
    wrapper.write_text("""#!/bin/sh
set -eu
printf '%s\\0' "$MES_BIN" "$@" > command.bin
env -0 > environment.bin
exec "$MES_BIN" "$@"
""")
    wrapper.chmod(0o755)


def outcome(code, xfail):
    if code == 0:
        return "XPASS" if xfail else "PASS"
    if code == 77:
        return "SKIP"
    if code in (99, 126, 127):
        return "ERROR"
    if code < 0 or 128 < code < 193:
        return "FAIL"
    return "XFAIL" if xfail else "FAIL"


def execute(name, work, env, xfail, out, timeout):
    case = out / name
    case.mkdir(parents=True)
    for key in ("command", "environment"):
        (work / (key + ".bin")).unlink(missing_ok=True)
    if name in NELL:
        cmd = ["./mes-test"]
        env = dict(env, MES_BOOT="boot-00.scm", MES_ARENA="1000000")
        env.pop("MES_STACK")
    elif name.endswith(".test"):
        cmd = ["/bin/sh", name]
    else:
        cmd = ["/bin/bash", "build-aux/test-boot.sh", name]
    record = {"case": name, "launcher": cmd, "xfail": xfail, "status": "ERROR"}
    with (case / "stdout").open("wb") as stdout, (case / "stderr").open("wb") as stderr:
        proc = subprocess.Popen(cmd, cwd=work, env=env, stdout=stdout, stderr=stderr,
                                stdin=subprocess.PIPE, start_new_session=True)
        try:
            proc.communicate((HERE / name).read_bytes() if name in NELL else b"", timeout=timeout)
        except subprocess.TimeoutExpired:
            os.killpg(proc.pid, signal.SIGKILL)
            proc.wait()
            record["error"] = "timeout"
    code = proc.returncode
    record["returncode"] = code
    if code < 0 or 128 < code < 193:
        record["signal"] = -code if code < 0 else code - 128
    try:
        argv = (work / "command.bin").read_text().rstrip("\0").split("\0")
        values = (work / "environment.bin").read_text().rstrip("\0").split("\0")
        record["command"] = argv
        record["environment"] = dict(item.split("=", 1) for item in values)
    except FileNotFoundError:
        record.setdefault("error", "Mes не запущен")
    if "error" not in record:
        record["status"] = outcome(code, xfail)
        expected = b"42" if name == EXPANDED else NELL.get(name)
        if expected is not None and code == 0 and (case / "stdout").read_bytes().rstrip(b"\n") != expected:
            record.update(status="FAIL", error=f"Ожидалось {expected.decode()}")
        if name == "tests/psyntax.test" and record["status"] == "XFAIL":
            if code != 1 or b"no code for module:((mes psyntax))" not in (case / "stderr").read_bytes():
                record.update(status="FAIL", error="Неожиданная причина отказа psyntax")
    return record


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--profile", choices=["02", "03"], required=True)
    parser.add_argument("--root", type=Path, required=True, help="распакованный /target профиля")
    parser.add_argument("--source", type=Path, required=True, help="исходники Mes 0.28")
    parser.add_argument("--out", type=Path, required=True, help="новый каталог отчёта")
    parser.add_argument("--suite", choices=["all", "boot", "mes", "extra", "nell"], default="all")
    parser.add_argument("--case", help="имя файла или относительный путь")
    parser.add_argument("--timeout", type=int, default=120, help="секунд на пример")
    args = parser.parse_args()
    source = args.source.resolve()
    prefix = args.root.resolve() / "bootstrap/mes"
    binary = args.root.resolve() / "usr/bin/mes-m2"
    if not binary.is_file() or not os.access(binary, os.X_OK):
        parser.error(f"Не найден исполняемый файл {binary}")
    if args.profile == "03":
        tools = args.root / "tools/mes-m2"
        if not tools.is_file() or tools.read_bytes() != binary.read_bytes():
            parser.error("Для 03 нужны одинаковые tools/mes-m2 и usr/bin/mes-m2")
    if args.timeout <= 0:
        parser.error("Тайм-аут должен быть положительным")
    config = source / "configure.sh"
    if not config.is_file() or "VERSION=0.28" not in config.read_text().splitlines():
        parser.error("Нужен распакованный архив GNU Mes 0.28")
    try:
        suites = collect(source, args.profile)
        xfails = set(manifest(source, "mes", "xfail_tests"))
    except (OSError, ValueError) as error:
        parser.error(str(error))
    selected = [(suite, name) for suite, names in suites.items() for name in names
                if args.suite in ("all", suite) and args.case in (None, name, Path(name).name)]
    if not selected or (args.case and len(selected) != 1):
        parser.error("Не удалось однозначно выбрать пример")
    if args.out.exists():
        parser.error("Укажите новый каталог отчёта")
    for directory in (prefix / "mes/module", prefix / "module", source / "tests/data",
                      source / "scaffold/boot/data"):
        if not directory.is_dir():
            parser.error(f"Нет каталога {directory}")
    args.out.mkdir(parents=True)
    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
    counts = Counter()
    env = dict(PATH=os.defpath, LC_ALL="C", MES="./mes-test", MES_BIN=str(binary),
               MES_PREFIX=str(prefix), GUILE_LOAD_PATH="mes/module:module:.",
               MES_ARENA="20000000", MES_STACK="50000")
    metadata = dict(profile=args.profile, root=str(args.root.resolve()), source=str(source),
                    sha256=hashlib.sha256(binary.read_bytes()).hexdigest(),
                    nofile=resource.getrlimit(resource.RLIMIT_NOFILE), timeout=args.timeout)
    (args.out / "run.json").write_text(json.dumps(metadata, indent=2) + "\n")
    with tempfile.TemporaryDirectory() as tmp, (args.out / "results.jsonl").open("w") as log:
        work = Path(tmp)
        prepare(source, prefix, work)
        for suite, name in selected:
            if name == EXPANDED:
                prepare_expanded(work)
            result = execute(name, work, env, name in xfails, args.out, args.timeout)
            result["suite"] = suite
            print(json.dumps(result, ensure_ascii=False), file=log, flush=True)
            status = result["status"]
            counts[status] += 1
            print(status, name, flush=True)
    print(dict(counts))
    return int(any(counts[key] for key in ("FAIL", "ERROR", "XPASS")))


if __name__ == "__main__":
    raise SystemExit(main())
