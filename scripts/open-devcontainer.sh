#!/usr/bin/env bash
# Thin wrapper: open istvan.code-workspace (all root folders) in VS Code inside its devcontainer.
set -euo pipefail

root="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
host_hex="$(printf '%s' "$root" | od -An -tx1 | tr -d ' \n')"

# Bind mounts in devcontainer.json fail if the host source dirs are missing.
for dir in /home/istvan/projects/home_color_system /home/istvan/projects/music_player; do
  [[ -d "$dir" ]] || { echo "missing mount source: $dir" >&2; exit 1; }
done

exec code --file-uri "vscode-remote://dev-container+${host_hex}/workspace/istvan.code-workspace" "$@"
