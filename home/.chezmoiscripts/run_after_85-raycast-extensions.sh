#!/bin/bash
#
# Installs every extension in the ~/Developer/raycast-extensions clone that
# Raycast doesn't have yet. Runs after the apps are opened, so Raycast is
# already running.
set -euo pipefail

repo="$HOME/Developer/raycast-extensions"

if [[ ! -x "$repo/install.sh" ]]; then
  echo "==> Skipping Raycast extensions: no clone at $repo" >&2
  exit 0
fi

eval "$(/opt/homebrew/bin/brew shellenv)"

# pnpm and Node.js come from the standalone tools script
export PNPM_HOME="${PNPM_HOME:-$HOME/Library/pnpm}"
export PATH="$PNPM_HOME:$PNPM_HOME/bin:$PATH"

# Raycast keeps each installed extension in a folder named after its manifest
missing=()
for manifest in "$repo"/*/package.json; do
  [[ -f "$manifest" ]] || continue
  name="$(jq -r .name "$manifest")"
  if [[ ! -f "$HOME/.config/raycast/extensions/$name/package.json" ]]; then
    missing+=("$(basename "$(dirname "$manifest")")")
  fi
done

if [[ ${#missing[@]} -eq 0 ]]; then
  exit 0
fi

echo "==> Installing Raycast extensions: ${missing[*]}"
"$repo/install.sh" "${missing[@]}" \
  || echo "==> Could not install every Raycast extension; run $repo/install.sh" >&2
