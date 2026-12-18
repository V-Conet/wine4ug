#!/usr/bin/env bash
# Apply patches to the wine submodule, build Wine, and generate dist/.
# Usage: ./scripts/build.sh [all|dll]
#   all (default): build all of Wine (64 + 32 bit)
#   dll:           build only the patched DLLs (user32, dssenh)
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
MODE=${1:-all}

case "$MODE" in
    all|dll) ;;
    *) echo "usage: $0 [all|dll]" >&2; exit 2 ;;
esac

if [ ! -f "$ROOT/wine/configure" ]; then
    git -C "$ROOT" submodule update --init --recursive
fi

for p in "$ROOT"/patches/*.patch; do
    if git -C "$ROOT/wine" apply --reverse --check "$p" 2>/dev/null; then
        echo "already applied: $(basename "$p")"
    elif git -C "$ROOT/wine" apply --check "$p" 2>/dev/null; then
        git -C "$ROOT/wine" apply "$p"
        echo "applied: $(basename "$p")"
    else
        echo "failed to apply: $(basename "$p")" >&2
        exit 1
    fi
done

mkdir -p "$ROOT/build"
cd "$ROOT/build"
if [ ! -f Makefile ]; then
    "$ROOT/wine/configure" --enable-archs=x86_64,i386 --disable-tests --without-cups --without-sane
fi

if [ "$MODE" = all ]; then
    make -j"$(nproc)"
else
    make -j"$(nproc)" \
        dlls/user32/x86_64-windows/user32.dll \
        dlls/user32/i386-windows/user32.dll \
        dlls/dssenh/x86_64-windows/dssenh.dll \
        dlls/dssenh/i386-windows/dssenh.dll
fi

python3 "$ROOT/scripts/patchdll.py"
echo "done: $ROOT/build, $ROOT/dist/"
