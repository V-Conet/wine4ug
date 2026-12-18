#!/usr/bin/env python3
"""Strip the 'Wine builtin DLL' signature from built DLLs so another
(system) Wine can load them as native DLLs."""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BUILTIN = b"Wine builtin DLL"
NATIVE = b"Wine native  DLL"
ARCHS = ("x86_64-windows", "i386-windows")
DLLS = ("user32.dll", "dssenh.dll")


def patch(src: Path, dst: Path) -> None:
    data = bytearray(src.read_bytes())
    off = data.find(BUILTIN)
    if off < 0:
        if data.find(NATIVE) >= 0:
            dst.write_bytes(data)
            return
        raise SystemExit(f"{src}: signature not found")
    if off != 64:
        raise SystemExit(f"{src}: unexpected signature offset {off}")
    data[off:off + len(BUILTIN)] = NATIVE
    dst.write_bytes(data)


def main() -> None:
    build = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "build"
    dist = Path(sys.argv[2]) if len(sys.argv) > 2 else ROOT / "dist"
    for arch in ARCHS:
        out = dist / arch
        out.mkdir(parents=True, exist_ok=True)
        for dll in DLLS:
            src = build / "dlls" / dll[:-4] / arch / dll
            if not src.exists():
                print(f"skip (not built): {src}")
                continue
            patch(src, out / dll)
            print(f"{src} -> {out / dll}")


if __name__ == "__main__":
    main()
