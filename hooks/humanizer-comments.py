#!/usr/bin/env python3
"""Keep only the comments and docstrings of a source file read from stdin.

Usage: humanizer-comments.py FILENAME < new_text

Everything else is blanked, and the line count is kept so the checker's line
numbers still point at the right place. The house rules allow a dash inside
code, so the hook must not hand string literals and regexes to the checker.

Exit 3 means the file type is not one this script knows how to read.
"""

import re
import sys
from pathlib import Path

HASH = {
    ".py", ".rb", ".sh", ".bash", ".zsh", ".fish", ".yml", ".yaml", ".toml",
    ".ex", ".exs", ".tf", ".hcl", ".nix", ".conf", ".r", ".pl", ".ps1",
}
HASH_NAMES = {"dockerfile", "makefile", "justfile", ".gitignore", ".env.example"}
SLASH = {
    ".js", ".mjs", ".cjs", ".ts", ".go", ".rs", ".java", ".kt", ".kts",
    ".swift", ".c", ".h", ".cc", ".cpp", ".hpp", ".cs", ".php", ".css",
    ".scss", ".less", ".dart", ".scala", ".qml", ".zig", ".proto",
}
DOUBLE_DASH = {".sql", ".lua", ".hs", ".elm"}
# Python docstrings and Elixir @doc heredocs are prose inside triple quotes.
TRIPLE = {".py", ".ex", ".exs"}


def style_for(name):
    path = Path(name)
    suffix = path.suffix.lower()
    if suffix in HASH or path.name.lower() in HASH_NAMES:
        return "#", suffix
    if suffix in SLASH:
        return "//", suffix
    if suffix in DOUBLE_DASH:
        return "--", suffix
    return None, suffix


def comments(text, marker, suffix):
    whole = re.compile(r"^\s*" + re.escape(marker) + r"(.*)$")
    # A trailing comment needs space on both sides of the marker, so "#fff",
    # "a//b" and the "//" in a URL are left alone.
    trailing = re.compile(r"\s" + re.escape(marker) + r"\s(.*)$")
    in_block = False
    in_triple = None
    for number, line in enumerate(text.split("\n")):
        if number == 0 and line.startswith("#!"):
            yield ""
            continue
        if suffix in TRIPLE:
            quotes = re.findall(r'"""|\'\'\'', line)
            if in_triple:
                yield line
                if in_triple in quotes:
                    in_triple = None
                continue
            if quotes:
                yield line
                if len(quotes) % 2 == 1:
                    in_triple = quotes[0]
                continue
        if marker == "//":
            if in_block:
                yield line
                if "*/" in line:
                    in_block = False
                continue
            start = line.find("/*")
            if start != -1:
                yield line[start:]
                if "*/" not in line[start:]:
                    in_block = True
                continue
        match = whole.match(line) or trailing.search(line)
        yield match.group(1) if match else ""


def main():
    if len(sys.argv) != 2:
        return 2
    marker, suffix = style_for(sys.argv[1])
    if marker is None:
        return 3
    sys.stdout.write("\n".join(comments(sys.stdin.read(), marker, suffix)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
