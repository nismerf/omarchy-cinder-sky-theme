#!/usr/bin/env bash
# Stage with --stage DIR for a dry run. No shell changes in that mode.
set -euo pipefail
cd "$(dirname "$0")"
name=nismerf.cinder-sky
dest="$HOME/.config/omarchy/plugins/$name"
if [[ $# -ne 0 ]]; then
  [[ $# = 2 && $1 = --stage && -n $2 ]] || { echo "Usage: $0 [--stage DIR]" >&2; exit 2; }
  dest="$2/$name"
fi
omarchy-plugin-validate "$PWD/plugin"
if [[ -e $dest || -L $dest ]]; then
  echo "Refusing to overwrite $dest" >&2
  exit 1
fi
mkdir -p "$(dirname "$dest")"
work=$(mktemp -d "$(dirname "$dest")/.signals-XXXXXXXX")
for f in manifest.json Signals.qml Arrival.js; do
  install -m644 "plugin/$f" "$work/"
done
omarchy-plugin-validate "$work"
mv -Tn "$work" "$dest"
[[ ! -d $work ]] || { echo "Destination exists. Staged at $work" >&2; exit 1; }
echo "Staged $dest"
if [[ $# = 0 ]]; then
  omarchy-shell shell rescanPlugins
  # The shell queues the rescan. Wait for the new id before enabling it.
  for ((attempt=0; attempt<50; attempt++)); do
    if omarchy-plugin-catalog | jq -e --arg name "$name" 'any(.[]; .id==$name)' >/dev/null; then
      break
    fi
    sleep 0.1
  done
  if ((attempt==50)); then
    echo "Plugin staged but not discovered yet. After rescan use omarchy-plugin-enable $name." >&2
    exit 1
  fi
  omarchy-plugin-enable "$name"
fi
