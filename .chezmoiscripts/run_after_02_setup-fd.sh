#!/usr/bin/env bash
set -euo pipefail

# Debian ships fd as fdfind. Do not shadow a native fd.
[[ -x /usr/bin/fdfind ]] || exit 0

bin="$HOME/.local/bin"
target="$bin/fd"
export PATH="$PATH:$bin"

if command -v fd >/dev/null 2>&1; then
    exit 0
fi

if [[ -e "$target" || -L "$target" ]]; then
    printf 'Skipping fd compatibility link: %s already exists\n' "$target" >&2
    exit 0
fi

mkdir -p "$bin"
ln -sT -- /usr/bin/fdfind "$target"
printf 'Created fd compatibility link: %s\n' "$target"
