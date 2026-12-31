#!/usr/bin/env python3
"""Lexer-aware Luau module bundler for ArkxiUI (zero external dependencies)."""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC_ENTRY = ROOT / "src" / "Init.lua"
OUT_FILE = ROOT / "ArkxiUI.lua"
HEADER = (ROOT / "build" / "header.lua").read_text(encoding="utf-8").strip()

def resolve_mod(from_file: Path, req_str: str) -> Path:
    base = (from_file.parent / req_str).resolve()
    for cand in (base, base.with_suffix(".lua"), base / "Init.lua", base / "init.lua"):
        if cand.is_file():
            return cand
    raise FileNotFoundError(f"Cannot resolve require('{req_str}') from {from_file}")

def rewrite_requires(code: str, cur_file: Path, mod_map: dict, order: list):
    """Replace require('...') only outside strings and comments."""
    out = []
    i, n = 0, len(code)
    while i < n:
        c = code[i]
        # Comments
        if c == "-" and i + 1 < n and code[i + 1] == "-":
            m = re.match(r"--\[(=*)\[", code[i:])
            if m:
                end_tok = "]" + m.group(1) + "]"
                j = code.find(end_tok, i + len(m.group(0)))
                j = n if j == -1 else j + len(end_tok)
            else:
                j = code.find("\n", i)
                j = n if j == -1 else j
            out.append(code[i:j])
            i = j
            continue
        # Long string
        if c == "[":
            m = re.match(r"\[(=*)\[", code[i:])
            if m:
                end_tok = "]" + m.group(1) + "]"
                j = code.find(end_tok, i + len(m.group(0)))
                j = n if j == -1 else j + len(end_tok)
                out.append(code[i:j])
                i = j
                continue
        # Quoted string
        if c in ('"', "'"):
            q = c
            j = i + 1
            while j < n:
                if code[j] == "\\":
                    j += 2
                    continue
                if code[j] == q:
                    j += 1
                    break
                j += 1
            out.append(code[i:j])
            i = j
            continue
        # require("...") / require('...')
        if code.startswith("require", i) and (i == 0 or not (code[i - 1].isalnum() or code[i - 1] == "_")):
            m = re.match(r"""require\s*\(\s*(["'])([^"']+)\1\s*\)""", code[i:])
            if m:
                req_path = m.group(2)
                target = resolve_mod(cur_file, req_path)
                rel_key = target.relative_to(ROOT).as_posix()
                if rel_key not in mod_map:
                    mod_map[rel_key] = None
                    visit(target, mod_map, order)
                out.append(f'__arkxi_mods.load("{rel_key}")')
                i += len(m.group(0))
                continue
        out.append(c)
        i += 1
    return "".join(out)

def visit(file_path: Path, mod_map: dict, order: list):
    rel_key = file_path.relative_to(ROOT).as_posix()
    raw = file_path.read_text(encoding="utf-8")
    rewritten = rewrite_requires(raw, file_path, mod_map, order)
    mod_map[rel_key] = rewritten
    order.append(rel_key)

def build():
    mod_map = {}
    order = []
    entry_key = SRC_ENTRY.relative_to(ROOT).as_posix()
    mod_map[entry_key] = None
    visit(SRC_ENTRY, mod_map, order)

    parts = [
        HEADER,
        "",
        "local __arkxi_mods = { cache = {}, defs = {} }",
        "function __arkxi_mods.load(id)",
        "\tlocal cached = __arkxi_mods.cache[id]",
        "\tif cached ~= nil then return cached.v end",
        "\tlocal fn = __arkxi_mods.defs[id]",
        '\tif not fn then error("[ ArkxiUI ] Missing bundled module: " .. tostring(id)) end',
        "\tlocal val = fn()",
        "\t__arkxi_mods.cache[id] = { v = val }",
        "\treturn val",
        "end",
        "",
    ]
    for key in order:
        if key == entry_key:
            continue
        parts.append(f'__arkxi_mods.defs["{key}"] = function()')
        parts.append(mod_map[key].rstrip())
        parts.append("end")
        parts.append("")
    parts.append(f'-- Entry: {entry_key}')
    parts.append(mod_map[entry_key].rstrip())
    parts.append("")

    bundle = "\n".join(parts)
    OUT_FILE.write_text(bundle, encoding="utf-8")
    print(f"Bundled {len(order)} modules -> {OUT_FILE} ({len(bundle.encode('utf-8')):,} bytes, {bundle.count(chr(10)) + 1:,} lines)")

if __name__ == "__main__":
    build()
