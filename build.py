from __future__ import annotations

import os
import shutil
import subprocess
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parent
SRC_DIR = ROOT / "src"
TEST_DIR = ROOT / "test"
OBJ_DIR = ROOT / "obj"
BIN_DIR = ROOT / "bin"
INCLUDE_DIR = ROOT / "include"


def find_compiler() -> str | None:
    for candidate in ("gcc", "clang"):
        if shutil.which(candidate):
            return candidate
    return None


def binary_name(name: str) -> str:
    return f"{name}.exe" if os.name == "nt" else name


def run_command(command: list[str]) -> None:
    result = subprocess.run(command, cwd=ROOT)
    if result.returncode != 0:
        raise SystemExit(result.returncode)


def main() -> int:
    compiler = find_compiler()
    if not compiler:
        print("No GCC-compatible compiler found on PATH. Install GCC/Clang or use WSL for the native build.", file=sys.stderr)
        return 1

    sources = sorted(SRC_DIR.glob("*.c"))
    if not sources:
        print("No source files were found in src/.", file=sys.stderr)
        return 1

    OBJ_DIR.mkdir(exist_ok=True)
    BIN_DIR.mkdir(exist_ok=True)

    cflags = ["-Wall", "-Wextra", "-O3", f"-I{INCLUDE_DIR}", "-pthread"]
    objects: list[Path] = []

    for source in sources:
        object_path = OBJ_DIR / f"{source.stem}.o"
        run_command([compiler, *cflags, "-c", str(source), "-o", str(object_path)])
        objects.append(object_path)

    targets = {
        "main": TEST_DIR / "main.c",
        "stress_test": TEST_DIR / "stress_test.c",
    }

    for name, entrypoint in targets.items():
        output_path = BIN_DIR / binary_name(name)
        run_command([compiler, *cflags, *(str(obj) for obj in objects), str(entrypoint), "-o", str(output_path)])

    print(f"Build complete. Binaries are available in {BIN_DIR}.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
