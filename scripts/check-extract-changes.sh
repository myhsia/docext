#!/usr/bin/env bash
#=============================================================================
#    CHECK EXTRACT CHANGES: the Lua extractor against ctex-kit's changelogs
#=============================================================================
# The extractor is generated from `docext.dtx`; LuaCJK and other packages
# download the tracked copy under `scripts/`.  This test unpacks the dtx,
# regenerates the six changelogs of a ctex-kit checkout and compares them byte
# for byte, so a change to the extractor is checked against committed output.
# Usage: bash scripts/check-extract-changes.sh [--quiet]
#        CTEX_KIT=<dir> overrides the default ../ctex-kit checkout.
# Exit: 0 identical, 1 differs, 2 cannot run.
set -u
cd "$(dirname "$0")/.." || exit 2

quiet=no
[ "${1:-}" = "--quiet" ] && quiet=yes
note() { [ "$quiet" = yes ] || printf 'NOTE: %s\n' "$1" >&2; }

command -v texlua >/dev/null 2>&1 || { note "texlua is not on the path"; exit 2; }
command -v l3build >/dev/null 2>&1 || { note "l3build is not on the path"; exit 2; }
l3build unpack >/dev/null 2>&1 || { note "l3build unpack failed"; exit 2; }
extractor=build/unpacked/docext-extract-changes.lua
[ -f "$extractor" ] || { note "$extractor is missing"; exit 2; }
kit=${CTEX_KIT:-../ctex-kit}
[ -d "$kit" ] || { note "$kit is not a checkout"; exit 2; }
[ -z "$(git -C "$kit" status --porcelain 2>/dev/null)" ] ||
  { note "$kit has uncommitted changes, the comparison is ambiguous"; exit 2; }

tmp=$(mktemp -d) || { note "cannot create a temporary directory"; exit 2; }
trap 'rm -rf "$tmp"' EXIT

status=0
for pkg in ctex xeCJK xpinyin zhlineskip zhmetrics zhnumber; do
  # shellcheck disable=SC2046
  files=$(ls -1 "$kit/$pkg"/*.dtx | LC_ALL=C sort)
  # shellcheck disable=SC2086
  if ! texlua "$extractor" $files all -o "$tmp/$pkg.md"; then
    printf 'FAIL       %s (the extractor failed)\n' "$pkg"
    status=1
  elif cmp -s "$kit/$pkg/CHANGELOG.md" "$tmp/$pkg.md"; then
    [ "$quiet" = yes ] || printf 'IDENTICAL  %s\n' "$pkg"
  else
    printf 'DIFFERS    %s\n' "$pkg"
    diff -u "$kit/$pkg/CHANGELOG.md" "$tmp/$pkg.md" | sed -n '1,12p'
    status=1
  fi
done
exit "$status"
