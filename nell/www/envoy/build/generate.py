#!/usr/bin/env python3
"""Generate build.ninja in a prepared Istio Proxy execution root."""
import argparse
import hashlib
import json
from pathlib import Path
import shlex
import tempfile

COMMANDS = set("""
CppCompile CppArchive CppLink CppLinkstampCompile GenProto GenProtoDescriptorSet
ProtoGenValidateCcGenerate ProtoCompile Genrule Action CopyFile GenTorqueFiles
GoCompilePkg GoLink GoStdlib GoToolchainBinaryBuild GoProtocGen
Javac JavaToolchainCompileBootClasspath JavaToolchainCompileClasses
CcCmakeMakeRule CcConfigureMakeRule CcMakeMakeRule BootstrapGNUMake BootstrapPkgConfig
""".split())
COMMANDS.update("Copy" + kind + name for kind in ("Header", "Source")
                for name in ("Lexer", "Parser", "Visitor", "BaseVisitor"))


def escape(value):
    return value.replace("$", "$$").replace(" ", "$ ").replace(":", "$:")


def stage(content):
    data = content.encode()
    path = Path(".ninja-data") / hashlib.sha256(data).hexdigest()
    if not path.exists():
        path.write_bytes(data)
    return str(path)


def inputs(graph, groups):
    seen = set()
    pending = list(groups)
    while pending:
        index = pending.pop()
        if index not in seen:
            seen.add(index)
            group = graph["inputSets"][index]
            pending.extend(group["sets"])
            for i in group["files"]:
                yield graph["files"][i]["path"]


def status(graph):
    sources = graph["sources"]
    env = graph["workspaceStatus"]["environment"]
    if env["BUILD_SCM_REVISION"] != sources["proxy"]["commit"]:
        raise ValueError("Istio Proxy revision mismatch")
    stable = dict(BUILD_EMBED_LABEL=sources["envoy"]["commit"],
                  BUILD_HOST="redacted", BUILD_USER="redacted")
    volatile = dict(env, BUILD_TIMESTAMP="0")
    return {"out/stable-status.txt": stable, "out/volatile-status.txt": volatile}


def generate(graph, out):
    if graph["format"] != 1:
        raise ValueError("Unsupported graph format")
    actions = graph["actions"]
    paths = [f["path"] for f in graph["files"]]
    paths_set = {f["path"] for f in graph["files"] if "producer" in f}
    root = actions[graph["root"]]
    if root["mnemonic"] != "CppLink" or root["target"] != "//:envoy":
        raise ValueError("Expected //:envoy link")
    values = status(graph)
    params = {}
    for action in actions:
        for param in action.get("paramFiles", []):
            name, args = param["execPath"], param["arguments"]
            if params.setdefault(name, args) != args:
                raise ValueError(f"{action['target']}: conflicting {name}")

    Path(".ninja-data").mkdir(exist_ok=True)
    out.write("rule run\n  command = $cmd\n  description = $label\n\n")

    def edge(outputs, deps, command=None, label=""):
        rule = "run" if command else "phony"
        if command and ("\n" in command or len(command) > 100000):
            script = stage(command + "\n")
            deps.append(script)
            command = "sh " + script
        out.write("build " + " ".join(map(escape, outputs)) + ": " + rule)
        out.write("".join(" " + escape(d) for d in deps) + "\n")
        if command:
            out.write("  cmd = " + command.replace("$", "$$") + "\n")
            out.write("  label = " + label.replace("$", "$$") + "\n")

    def write_file(name, content, deps, mode="644"):
        source = stage(content)
        edge([name], deps + [source], shlex.join(["install", "-Dm" + mode, source, name]), name)

    for name, entries in values.items():
        write_file(name, "".join(f"{k} {v}\n" for k, v in entries.items()), [])

    # aquery omits the discovered include from version.h on a clean tree.
    version = graph["sources"]["envoy"]["ref"].removeprefix("v")
    prefix = Path(paths[root["primaryOutputId"]]).parent
    header = str(prefix / "external/envoy/source/common/version/version_number.h")
    if header not in paths_set:
        write_file(header, f"#define BUILD_VERSION_NUMBER {json.dumps(version)}\n", [])

    # Keep shared input sets compact instead of repeating headers on every edge.
    for i, group in enumerate(graph["inputSets"]):
        edge([f".inputs/{i}"], [paths[j] for j in group["files"]] +
             [f".inputs/{j}" for j in group["sets"]])

    for action in actions:
        kind = action["mnemonic"]
        label = f"{kind} {action['target']}"
        outputs = [paths[i] for i in action["outputIds"]]
        groups = action["inputDepSetIds"]
        deps = [f".inputs/{i}" for i in groups]
        if kind == "Middleman":
            edge(outputs, deps)
            continue
        if kind in COMMANDS:
            args = action.get("arguments")
            if not args:
                raise ValueError(f"Missing command for {label}")
            if kind == "CppCompile" and action["platform"] == "target":
                deps.append(header)
            if kind in {"CppArchive", "CppLink"} and action.get("paramFiles"):
                param, = action["paramFiles"]
                if args[1:] != param["arguments"] or param["execPath"] not in paths_set:
                    raise ValueError(f"Unexpected response file for {label}")
                args = [args[0], "@" + param["execPath"]]
            env = [v["key"] + "=" + v.get("value", "") for v in action.get("environmentVariables", [])]
            command = shlex.join(["env", *env, *args])
            if kind == "CppArchive":
                command = "rm -f " + shlex.quote(outputs[0]) + " && " + command
            edge(outputs, deps, command, label)
            continue
        if len(outputs) != 1:
            raise ValueError(f"Unsupported outputs for {label}")
        name = outputs[0]
        if kind in {"FileWrite", "RepoMappingManifest", "SourceSymlinkManifest"}:
            if name in params:
                content = "".join(shlex.quote(arg) + "\n" for arg in params[name])
            elif kind == "FileWrite" and "fileContents" not in action:
                raise ValueError(f"Missing contents for {label}: {name}")
            else:
                content = action.get("fileContents", "")
            write_file(name, content, deps, "755" if name.endswith(".sh") else "644")
        elif kind == "TemplateExpand":
            content = action["templateContent"]
            for sub in action["substitutions"]:
                content = content.replace(sub["key"], sub.get("value", ""))
            write_file(name, content, deps, "755")
        elif kind == "TranslateBuildInfo":
            source, = (p for p in inputs(graph, groups) if p in values)
            content = "".join(f"#define {key} {json.dumps(value) if key != 'BUILD_TIMESTAMP' else value}\n"
                              for key, value in values[source].items() if key != "BUILD_CONFIG")
            write_file(name, content, deps)
        elif kind in {"Symlink", "ExecutableSymlink"}:
            source, = inputs(graph, groups)
            edge(outputs, deps, shlex.join(["ln", "-sfnr", source, name]), label)
        elif kind == "SymlinkTree":
            source, = inputs(graph, groups)
            directory = shlex.quote(str(Path(name).parent))
            command = f"""set -eu
while IFS=' ' read -r path target; do
    dest={directory}/"$path"
    mkdir -p "$(dirname "$dest")"
    if [ -n "$target" ]; then
        ln -sfnr "$target" "$dest"
    else
        touch "$dest"
    fi
done < {shlex.quote(source)}
cp {shlex.quote(source)} {shlex.quote(name)}"""
            edge(outputs, deps, command, label)
        else:
            raise ValueError(f"Unsupported action: {label}")
    out.write("default " + escape(paths[root["primaryOutputId"]]) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("graph", type=Path)
    args = parser.parse_args()
    with args.graph.open() as stream:
        graph = json.load(stream)
    with tempfile.NamedTemporaryFile(mode="w", dir=".", delete=False) as out:
        path = Path(out.name)
        try:
            generate(graph, out)
            out.close()
            path.replace("build.ninja")
        finally:
            path.unlink(missing_ok=True)


if __name__ == "__main__":
    main()
