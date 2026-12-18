"""Check static QML and JS imports, including relative paths."""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LAYERS = {"app", "core", "design", "features"}
IMPORT = re.compile(r"""^\s*\.?import\s+(?:["']([^"']+)["']|(qs(?:\.\w+)*)(?=\s|;|$))""")


def allowed(source, target):
    if not target.parts or target.parts[0] not in LAYERS:
        return False
    layer = source.parts[0]
    if layer == "shell.qml":
        return target.parts[0] == "app"
    if layer == "app":
        return True
    if layer == "features":
        return target.parts[0] in {"core", "design"} or (
            len(source.parts) >= 3 and source.parts[:2] == target.parts[:2]
        )
    return layer == target.parts[0]


def check(source):
    for number, line in enumerate(source.read_text().splitlines(), 1):
        match = IMPORT.match(line)
        if not match:
            continue
        relative, module = match.groups()
        if relative:
            target = source.parent / relative
        else:
            target = ROOT.joinpath(*module.split(".")[1:])
        target = target.resolve()
        origin = source.relative_to(ROOT)
        if not target.is_relative_to(ROOT) or not allowed(origin, target.relative_to(ROOT)):
            yield f"{origin}:{number}: forbidden import: {line.strip()}"
        elif not target.exists():
            yield f"{origin}:{number}: missing target: {line.strip()}"


def main():
    sources = [ROOT / "shell.qml"]
    for layer in sorted(LAYERS):
        sources.extend(sorted(p for p in (ROOT / layer).rglob("*") if p.suffix in {".qml", ".js"}))
    errors = [error for source in sources for error in check(source)]
    if errors:
        print(*errors, sep="\n", file=sys.stderr)
        return 1
    print(f"Checked imports in {len(sources)} files")
    return 0


if __name__ == "__main__":
    sys.exit(main())
