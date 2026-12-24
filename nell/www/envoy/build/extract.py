#!/usr/bin/env python3
"""Extract the input closure of Istio Proxy's final C++ link."""
import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

import ijson

PROFILE = Path(__file__).resolve().parents[1]
PROJECTS = {
    "proxy": ("istio/proxy", "83e1e71eef864c54324fc507b0364bd5879f2d24"),
    "envoy": ("envoyproxy/envoy", "v1.36.6"),
    "tls/envoy-openssl": ("envoyproxy/envoy-openssl", "57a90284750b517d00643435da9a29b3725d9065"),
    "tls/openssl": ("openssl/openssl", "openssl-3.5.10"),
    "tls/gost": ("gost-engine/engine", "3fb9735ddb8177c473bfba330db291400a6a851d"),
    "tls/gost/libprov": ("provider-corner/libprov", "d5d381f71c90fe0c91f861784b715b189554f1f2"),
}

# One foreign_cc action exposes the static TLS archive and its generated headers.
TLS_BUILD = """load("@rules_foreign_cc//foreign_cc:defs.bzl", "make")
package(default_visibility = ["//visibility:public"])
filegroup(name = "sources", srcs = glob(["**"]))
make(
    name = "static_tls",
    lib_source = ":sources",
    targets = ["install"],
    out_static_libs = ["libbssl-compat.a"],
)
alias(name = "ssl", actual = ":static_tls")
alias(name = "crypto", actual = ":static_tls")
"""
TLS_SCRIPT = r"""set -eu
mkdir native
cp -RL openssl gost envoy-openssl native/
cd native
root=$PWD
(cd openssl && ./config no-shared no-tests no-docs --prefix="$root/local" && make -j"$(nproc)" build_libs)
options=(-G Ninja -DCMAKE_POSITION_INDEPENDENT_CODE=ON
    -DOPENSSL_ROOT_DIR="$root/openssl" -DOPENSSL_INCLUDE_DIR="$root/openssl/include"
    -DOPENSSL_SSL_LIBRARY="$root/openssl/libssl.a" -DOPENSSL_CRYPTO_LIBRARY="$root/openssl/libcrypto.a")
cmake -S gost -B build-gost "${options[@]}" -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_SKIP_INSTALL_RULES=ON -DOPENSSL_ENGINES_DIR=lib/engines-3 -DGOST_BUILD_ENGINE=OFF
ninja -C build-gost lib_gost_prov
cmake -S envoy-openssl/bssl-compat -B build-compat "${options[@]}" \
    -DGOST_BUILD_DIR="$root/build-gost" -DBUILD_TESTING=OFF \
    -DClang_DIR=/usr/lib/llvm-19/lib/cmake/clang -DLLVM_DIR=/usr/lib/llvm-19/lib/cmake/llvm
ninja -C build-compat bssl-compat
cmake --install build-compat --prefix "$1"
"""


def run(*args, **kwargs):
    subprocess.run(args, check=True, **kwargs)


def checkout(root, refs):
    sources = {}
    for path, (repo, default) in PROJECTS.items():
        ref = refs.get(path.split("/")[-1], default)
        dest = root / path
        url = f"https://github.com/{repo}.git"
        if re.fullmatch(r"[0-9a-fA-F]{40}", ref):
            # Shallow clone --branch accepts tags and branches, but not commit IDs.
            run("git", "init", "-q", dest)
            run("git", "fetch", "-q", "--depth=1", url, ref, cwd=dest)
            run("git", "checkout", "-q", "--detach", "FETCH_HEAD", cwd=dest)
        else:
            run("git", "clone", "-q", "--single-branch", "--branch", ref, "--depth", "1", url, dest)
        commit = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=dest, text=True).strip()
        sources[path] = dict(url=url, ref=ref, commit=commit)
        shutil.rmtree(dest / ".git")
    return sources


def patch_tls(tls):
    changes = ["tls1.3", "tls1.3-sigalg-of-key", "tls1.2", "asn1_item_verify_ctx", "x509_sig_info_init"]
    for name in changes:
        run("git", "apply", f"gost/patches/openssl-{name}-3.5.patch", cwd=tls)
    run("git", "apply", "gost/patches/pkcs12/openssl-pkcs12-provider-pbe-3.5.patch", cwd=tls)
    for path, patch in [("gost", "gost-provider.patch"), ("envoy-openssl", "_build.patch")]:
        run("git", "apply", PROFILE / "patches" / patch, cwd=tls / path)


def replace(path, old, new):
    text = path.read_text()
    if text.count(old) != 1:
        raise ValueError(f"Expected one occurrence of {old!r} in {path}")
    path.write_text(text.replace(old, new))


def prepare(root):
    proxy, tls = root / "proxy", root / "tls"
    fork = tls / "envoy-openssl"
    flags = []
    for line in (fork / "openssl/bazelrc").read_text().splitlines():
        if line.startswith(("common --", "build --")):
            flags.append(line.split()[1].replace("--//bazel:", "--@envoy//bazel:"))
    if "--@envoy//bazel:http3=False" not in flags or "--define=boringssl=fips" not in flags:
        raise ValueError("Unexpected OpenSSL configuration")
    flags.append("--cxxopt=-Dossl_OPENSSL_SUPPRESS_DEPRECATED")
    # The selector used to disable QUIC would otherwise advertise BoringSSL-FIPS.
    version = Path("source/common/version/BUILD")
    version_build = (fork / version).read_text()
    if "ENVOY_SSL_VERSION" not in version_build or "OpenSSL" not in version_build:
        raise ValueError("Missing OpenSSL version definition")
    (root / "envoy" / version).write_text(version_build)
    # Only the compatibility subtree belongs to the static TLS build.
    for entry in fork.iterdir():
        if entry.name != "bssl-compat":
            if entry.is_dir() and not entry.is_symlink():
                shutil.rmtree(entry)
            else:
                entry.unlink()
    for path in tls.rglob("*"):
        if path.name in {"BUILD", "BUILD.bazel", "WORKSPACE", "WORKSPACE.bazel"}:
            path.unlink()
    (tls / "WORKSPACE").write_text('workspace(name = "bssl-compat")\n')
    (tls / "BUILD").write_text(TLS_BUILD)
    (tls / "Makefile").write_text('install:\n\tbash build.sh "$(PREFIX)"\n')
    (tls / "build.sh").write_text(TLS_SCRIPT)
    replace(proxy / ".bazelrc", "build:linux --config=clang", "build:linux --config=gcc")
    marker = 'workspace(name = "io_istio_proxy")'
    replace(proxy / "WORKSPACE", marker, marker + '\nlocal_repository(name = "bssl-compat", path = "../tls")')
    build = root / "envoy/bazel/BUILD"
    for alias, lib in [("boringssl", "ssl"), ("boringcrypto", "crypto")]:
        start = f'alias(\n    name = "{alias}",\n'
        original = build.read_text().split(start)[1].split("\n)")[0]
        if f"@boringssl//:{lib}" not in original:
            raise ValueError(alias)
        replace(build, start + original, start + f'    actual = "@bssl-compat//:{lib}",')
    replace(root / "envoy/bazel/repositories.bzl", '{"@openssl": "@boringssl"}',
            '{"@openssl": "@bssl-compat"}')
    return flags


def query(root, config, flags, output):
    with output.open("wb") as stream:
        run("bazel", "--batch", f"--output_user_root={root}/cache", "aquery",
            "deps(//:envoy)", f"--config={config}", f"--override_repository=envoy={root}/envoy",
            *flags, "--output=jsonproto", "--include_artifacts", "--include_commandline",
            "--include_param_files", "--include_file_write_contents", "--noexperimental_parallel_aquery_output",
            cwd=root / "proxy", stdout=stream)


def records(stream):
    """Read one repeated message at a time, regardless of root field order."""
    events = ijson.parse(stream)
    for prefix, event, value in events:
        if event != "start_map" or not prefix.endswith(".item"):
            continue
        builder = ijson.ObjectBuilder()
        builder.event(event, value)
        for key, kind, data in events:
            builder.event(kind, data)
            if key == prefix and kind == "end_map":
                break
        yield prefix.split(".")[0], builder.value


def normalize(value, root):
    if isinstance(value, list):
        return [normalize(item, root) for item in value]
    if isinstance(value, dict):
        return {k: normalize(v, root) for k, v in value.items()}
    if not isinstance(value, str):
        return value
    if str(root) not in value:
        return value.replace("bazel-out/", "out/")
    value = re.sub(re.escape(str(root)) + r"/cache/[^/]+/execroot/[^/\s]+/", "", value)
    value = re.sub(re.escape(str(root)) + r"/cache/[^/]+/external/", "external/", value)
    for path, relative in (("proxy", "."), ("envoy", "external/envoy"), ("tls", "external/bssl-compat")):
        value = value.replace(str(root / path) + "/", relative + "/")
    return value.replace(str(root), "${WORK}").replace("bazel-out/", "out/")


class Graph:
    def __init__(self, stream, spool, root):
        self.spool = spool
        self.root = root
        tables = {k: {} for k in ("targets", "artifacts", "pathFragments", "configuration", "depSetOfFiles")}
        self.producers = {}
        links = []
        for kind, row in records(stream):
            if kind in tables:
                tables[kind][row.pop("id")] = row
            elif kind == "actions":
                offset = spool.tell()
                spool.write(json.dumps(row, separators=(",", ":")).encode() + b"\n")
                for artifact in row.get("outputIds", []):
                    if artifact in self.producers:
                        raise ValueError(f"Multiple producers for artifact {artifact}")
                    self.producers[artifact] = offset
                if row["mnemonic"] == "CppLink":
                    links.append((row["targetId"], row.get("configurationId"), offset))
        self.labels = {i: r["label"] for i, r in tables["targets"].items()}
        self.configs = tables["configuration"]
        self.sets = tables["depSetOfFiles"]
        fragments = tables["pathFragments"]

        def path(i):
            parts = []
            while i:
                node = fragments[i]
                parts.append(node["label"])
                i = node.get("parentId")
            return normalize("/".join(reversed(parts)), root)

        self.paths = {i: path(r["pathFragmentId"]) for i, r in tables["artifacts"].items()}
        self.trees = {i for i, r in tables["artifacts"].items() if r.get("isTreeArtifact")}
        roots = [offset for target, cfg, offset in links
                 if self.labels[target] == "//:envoy" and not self.configs[cfg].get("isTool")]
        if len(roots) != 1:
            raise ValueError(f"Expected one target CppLink for //:envoy, got {len(roots)}")
        self.link = roots[0]
        self.inputs = {}
        self.actions = {}
        self.files = {}

    def visit_file(self, i):
        if i in self.files:
            return
        path = self.paths[i]
        info = {"path": path}
        if i in self.trees:
            info["tree"] = True
        self.files[i] = info
        if i in self.producers:
            self.visit(self.producers[i])
        elif path in {"out/stable-status.txt", "out/volatile-status.txt"}:
            info["workspaceStatus"] = True
        elif path.startswith("out/"):
            raise ValueError(f"Missing producer for {path}")

    def visit_set(self, i):
        if i not in self.inputs:
            row = self.sets[i]
            direct = row.get("directArtifactIds", [])
            for artifact in direct:
                self.visit_file(artifact)
            children = [self.visit_set(j) for j in row.get("transitiveDepSetIds", [])]
            self.inputs[i] = dict(files=direct, sets=children)
        return i

    def read(self, offset):
        self.spool.seek(offset)
        return json.loads(self.spool.readline())

    def visit(self, offset):
        if offset in self.actions:
            return
        row = self.read(offset)
        self.actions[offset] = None
        for artifact in row.get("outputIds", []):
            self.visit_file(artifact)
        for group in row.get("inputDepSetIds", []):
            self.visit_set(group)

    def write(self, dest, metadata):
        self.visit(self.link)
        link = self.read(self.link)
        args = link.get("arguments", []) + [arg for p in link.get("paramFiles", []) for arg in p.get("arguments", [])]
        if not any(a.endswith("/libbssl-compat.a") for a in args):
            raise ValueError("No static bssl-compat archive on the final link line")
        for arg in args:
            if arg in {"-lssl", "-lcrypto"} or re.search(r"/(boringssl(_fips)?|aws_lc)/|/lib(ssl|crypto)\.(so|a)($|\.)", arg):
                raise ValueError(f"Unexpected TLS input: {arg}")
        # Assign compact IDs in graph traversal order, independent of aquery IDs.
        files = {old: i for i, old in enumerate(self.files)}
        sets = {old: i for i, old in enumerate(self.inputs)}
        actions = {old: i for i, old in enumerate(self.actions)}
        for old, info in self.files.items():
            if old in self.producers:
                info["producer"] = actions[self.producers[old]]
        for row in self.inputs.values():
            row["files"] = [files[i] for i in row["files"]]
            row["sets"] = [sets[i] for i in row["sets"]]
        graph = dict(metadata, root=actions[self.link], files=list(self.files.values()),
                     inputSets=list(self.inputs.values()))
        with dest.open("w") as out:
            out.write("{\n")
            for name, value in graph.items():
                out.write(json.dumps(name) + ":")
                json.dump(value, out, sort_keys=True, separators=(",", ":"))
                out.write(",\n")
            out.write('"actions":[\n')
            for index, offset in enumerate(self.actions):
                row = normalize(self.read(offset), self.root)
                cfg = self.configs.get(row.pop("configurationId", None), {})
                row["configuration"] = cfg.get("mnemonic")
                row["platform"] = "host" if cfg.get("isTool") else "target"
                row["target"] = self.labels[row.pop("targetId")]
                row.pop("aspectDescriptorIds", None)
                row.pop("actionKey", None)
                row["outputIds"] = [files[i] for i in row.get("outputIds", [])]
                if "primaryOutputId" in row:
                    row["primaryOutputId"] = files[row["primaryOutputId"]]
                row["inputDepSetIds"] = [sets[i] for i in row.get("inputDepSetIds", [])]
                if index:
                    out.write(",\n")
                json.dump(row, out, sort_keys=True, separators=(",", ":"))
            out.write("\n]}\n")


def export(root, data, sources, flags, config, output):
    metadata = {
        "format": 1,
        "sources": sources,
        "config": config,
        "compiler": "gcc",
        "bazel": subprocess.check_output(["bazel", "--version"], text=True).strip(),
        "workspaceStatus": {
            "command": "bazel/bazel_get_workspace_status",
            "environment": {
                "BUILD_SCM_REVISION": sources["proxy"]["commit"],
                "BUILD_SCM_STATUS": "Modified",
                "BUILD_CONFIG": config,
            },
        },
        "tls": {
            "provider": "bssl-compat",
            "flags": flags,
            "gost": "builtin",
            "build": TLS_SCRIPT,
            "makefile": (root / "tls/Makefile").read_text(),
            "versionRule": "tls/envoy-openssl/source/common/version/BUILD",
        },
    }
    output.parent.mkdir(parents=True, exist_ok=True)
    with data.open("rb") as stream, tempfile.TemporaryFile() as spool:
        graph = Graph(stream, spool, root)
        with tempfile.NamedTemporaryFile(dir=output.parent, delete=False) as out:
            staging = Path(out.name)
        try:
            graph.write(staging, metadata)
            staging.replace(output)
        finally:
            staging.unlink(missing_ok=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for path, (_, default) in PROJECTS.items():
        parser.add_argument("--" + path.split("/")[-1], default=default)
    parser.add_argument("--config", default="release")
    parser.add_argument("--output", type=Path, default=Path("/out/manifest.json"))
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp).resolve()
        sources = checkout(root, vars(args))
        patch_tls(root / "tls")
        flags = prepare(root)
        data = root / "aquery.json"
        query(root, args.config, flags, data)
        export(root, data, sources, flags, args.config, args.output)


if __name__ == "__main__":
    main()
