#!/usr/bin/env bash
# Lists every file in lib/ and client/ with its state, read from its first line:
# "// RATTLE: written", "// RATTLE: partly written", a crate or folder root, or
# reference source that isn't written in Rattle yet.
set -euo pipefail
cd "$(dirname "$0")/.."
# Turbo: read each first line with a bash builtin instead of forking
# head(1) per file. Output is identical.
find client lib -name '*.rt' | sort | while read -r f; do
    IFS= read -r first < "$f" || first=""
    case "$first" in
        "// RATTLE: written"*) state="written" ;;
        "// RATTLE: partly"*) state="partly written" ;;
        "// The root"*|"// lib/"*) state="root" ;;
        *) state="reference" ;;
    esac
    printf '%-15s %s\n' "$state" "$f"
done
