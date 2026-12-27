#!/usr/bin/env bash
# Stow stops when a real file sits where a link should go. Omarchy writes
# default configs into ~/.config, so a new machine always has some.
#
# Swap such a file for the link Stow would make, but only when nothing in it
# would be lost: it is an untouched Omarchy default, or the package has every
# line of it. Leave any other file for Stow to report.
#
# Usage: replace_defaults.sh [--dry-run] PACKAGES_DIR TARGET_DIR
set -euo pipefail

dry_run=false
if [[ $1 == --dry-run ]]; then
  dry_run=true
  shift
fi
packages=$(realpath "$1")
target=$(realpath "$2")
defaults=/usr/share/omarchy/config

replaceable() {
  local live=$1 ours=$2 default=$defaults/${3#.config/}

  if [[ -d $live || -d $ours ]]; then
    diff -rq "$live" "$ours" >/dev/null 2>&1
    return
  fi
  [[ -f $default ]] && cmp -s "$live" "$default" && return 0
  cmp -s "$live" "$ours" && return 0
  # Text files only: grep finds a line of the live file that ours lacks.
  grep -qI '' "$live" && ! grep -qvxFf "$ours" "$live"
}

for package in "$packages"/*/; do
  while IFS= read -r -d '' path; do
    [[ $path == theme-files/* || $path == .stow-local-ignore ]] && continue
    live=$target/$path
    ours=$package$path
    # Skip links, missing files, and paths that already lead into the package.
    [[ -L $live || ! -e $live || $live -ef $ours ]] && continue

    if ! replaceable "$live" "$ours" "$path"; then
      echo "conflict: ~/$path differs from the package"
    elif $dry_run; then
      echo "would replace: ~/$path"
    else
      link=$(realpath -s --relative-to="$(dirname "$live")" "$ours")
      ln -s -- "$link" "$live.stow-new"
      # A rename swaps a file in one step, so running apps never miss it.
      [[ -d $live ]] && rm -r -- "$live"
      mv -T -- "$live.stow-new" "$live"
      echo "replaced: ~/$path"
    fi
  done < <(find "$package" -mindepth 1 \( -type f -o -type l \) -printf '%P\0')
done
