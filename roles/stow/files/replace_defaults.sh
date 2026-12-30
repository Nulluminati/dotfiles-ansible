#!/usr/bin/env bash
# Stow stops when a real file sits where a link should go. Omarchy writes
# default configs into ~/.config, so a new machine always has some. Overwrite
# each one with the link Stow would make.
#
# With --adopt, first copy the real file into the package. The after-update
# hook uses this: an Omarchy update can swap a link for a changed file, and
# the change then shows up in git instead of being lost.
#
# A few packages link a whole folder. A real folder there can hold app data, so
# it is only replaced when it matches the package.
#
# Usage: replace_defaults.sh [--dry-run | --adopt] PACKAGES_DIR TARGET_DIR
set -euo pipefail

mode=replace
if [[ $1 == --dry-run || $1 == --adopt ]]; then
  mode=${1#--}
  shift
fi
packages=$(realpath "$1")
target=$(realpath "$2")

for package in "$packages"/*/; do
  while IFS= read -r -d '' path; do
    [[ $path == theme-files/* || $path == plugin-files/* || $path == .stow-local-ignore ]] && continue
    live=$target/$path
    ours=$package$path
    # Skip links, missing files, and paths that already lead into the package.
    [[ -L $live || ! -e $live || $live -ef $ours ]] && continue

    if [[ -d $live ]] && ! diff -rq "$live" "$ours" >/dev/null 2>&1; then
      echo "conflict: ~/$path is a folder that differs from the package"
      continue
    fi
    if [[ $mode == dry-run ]]; then
      echo "would replace: ~/$path"
      continue
    fi
    if [[ $mode == adopt && -f $live ]] && ! cmp -s "$live" "$ours"; then
      # Writes through a link into dotfiles/shared and keeps the file mode.
      cat -- "$live" >"$ours"
      echo "changed: ~/$path"
    fi

    link=$(realpath -s --relative-to="$(dirname "$live")" "$ours")
    ln -s -- "$link" "$live.stow-new"
    # A rename swaps a file in one step, so running apps never miss it.
    [[ -d $live ]] && rm -r -- "$live"
    mv -T -- "$live.stow-new" "$live"
    echo "replaced: ~/$path"
  done < <(find "$package" -mindepth 1 \( -type f -o -type l \) -printf '%P\0')
done
