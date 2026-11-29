#!/bin/sh
#
# Regenerate the parser and scanner from their source grammars.
#
# The generated files are committed, so a normal build does not need flex or
# bison.  Run this script after editing Scrimpter/parser.ym or
# Scrimpter/scanner.lm, and commit the result.
#
# Requirements: flex >= 2.6 and GNU bison >= 3.0.  Homebrew's flex and bison
# are keg-only; the script finds them there even when they are not on PATH.

set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OUT="$ROOT/Scrimpter/Generated"
PARSER="$ROOT/Scrimpter/parser.ym"
SCANNER="$ROOT/Scrimpter/scanner.lm"

find_tool() {
    name=$1
    # Prefer Homebrew's newer keg-only builds over macOS's old /usr/bin copy.
    for candidate in "/opt/homebrew/opt/$name/bin/$name" "/usr/local/opt/$name/bin/$name"; do
        if [ -x "$candidate" ]; then
            printf '%s\n' "$candidate"
            return 0
        fi
    done
    if command -v "$name" >/dev/null 2>&1; then
        command -v "$name"
        return 0
    fi
    return 1
}

FLEX=${FLEX:-$(find_tool flex || true)}
BISON=${BISON:-$(find_tool bison || true)}

if [ -z "$FLEX" ] || [ ! -x "$FLEX" ]; then
    echo "generate.sh: flex not found." >&2
    echo "  Install it with: brew install flex" >&2
    exit 1
fi

if [ -z "$BISON" ] || [ ! -x "$BISON" ]; then
    echo "generate.sh: GNU bison not found." >&2
    echo "  Install it with: brew install bison" >&2
    exit 1
fi

# macOS ships an old flex/bison in /usr/bin; refuse to generate with them.
bison_version=$("$BISON" --version | head -n 1 | awk '{print $NF}')
bison_major=$(printf '%s' "$bison_version" | cut -d. -f1)
if [ "$bison_major" -lt 3 ] 2>/dev/null; then
    echo "generate.sh: bison $bison_version is too old; version 3.0 or later is required." >&2
    exit 1
fi

mkdir -p "$OUT"
error_log=$(mktemp)
trap 'rm -f "$error_log"' EXIT HUP INT TERM

# Generate from the repository root with relative paths so the #line
# directives in the output are stable and reproducible.
cd "$ROOT"
if ! "$BISON" --defines=Scrimpter/Generated/parser.h \
              -o Scrimpter/Generated/parser.m \
              Scrimpter/parser.ym 2>"$error_log"; then
    cat "$error_log" >&2
    exit 1
fi
cat "$error_log" >&2
if grep -Eq 'conflict|useless' "$error_log"; then
    echo "generate.sh: the grammar has conflicts; refusing to keep the output." >&2
    exit 1
fi

"$FLEX" -o Scrimpter/Generated/scanner.m Scrimpter/scanner.lm

printf 'Generated %s\n' "$OUT/parser.h" "$OUT/parser.m" "$OUT/scanner.m"
printf '  bison %s\n  %s\n' "$bison_version" "$("$FLEX" --version | head -n 1)"
