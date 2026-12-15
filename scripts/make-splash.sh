#!/usr/bin/env bash
#
# Generate the PC1 boot identity from its first-party source artwork, so the
# committed bitmaps are reproducible rather than mystery binaries.
#
# Produces:
#   os/files/usr/share/plymouth/themes/pc1/pc1.png     PC1 wordmark
#   os/files/usr/share/plymouth/themes/pc1/field.png   solid charcoal field
#   os/files/usr/share/plymouth/themes/pc1/splash.png  preview of the boot frame
#   os/branding/splash.bmp                             early UKI frame
#
# The composition follows PC1's own boot screen with the current shell palette:
# a charcoal field and the exact heavy PC1 geometry in pale blue. The static UKI
# frame and Plymouth show the same mark in the same place, so nothing moves or
# disappears during the firmware-to-userspace handoff.
#
# Requires ImageMagick 7.
#
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Native Windows ImageMagick also needs the BMP3: filename in Windows form;
# MSYS does not translate a path preceded by an ImageMagick format prefix.
if command -v cygpath >/dev/null; then REPO_ROOT="$(cygpath -m "$REPO_ROOT")"; fi
THEME_DIR="${REPO_ROOT}/os/files/usr/share/plymouth/themes/pc1"
OUT_PC1="${THEME_DIR}/pc1.png"
OUT_FIELD="${THEME_DIR}/field.png"
OUT_PNG="${THEME_DIR}/splash.png"
OUT_BMP="${REPO_ROOT}/os/branding/splash.bmp"
PC1_SOURCE="${REPO_ROOT}/os/branding/pc1-wordmark.svg"

[ -r "$PC1_SOURCE" ] || { echo "missing $PC1_SOURCE" >&2; exit 1; }

# Keep this in sync with shell/src/tv_theme.gd: BACKGROUND. The PC1 source
# uses PRIMARY.
FIELD="#11161C"

echo "==> PC1 wordmark"
magick -background none "$PC1_SOURCE" -resize 2352x708 -strip "$OUT_PC1"

echo "==> background field"
magick -size 1672x941 xc:"$FIELD" -strip "$OUT_FIELD"

echo "==> boot frame preview"
magick "$OUT_FIELD" \
    \( "$OUT_PC1" -resize 936x \) -gravity north -geometry +0+179 -composite \
    -strip "$OUT_PNG"

echo "==> UKI stub bitmap"
# The firmware stub can only show a static BMP. It gets the same frame: the
# field and PC1 position that Plymouth inherits and holds.
magick "$OUT_FIELD" \
    \( "$OUT_PC1" -resize 936x \) -gravity north -geometry +0+179 -composite \
    -type TrueColor -strip BMP3:"$OUT_BMP"

echo "==> done"
magick identify "$OUT_PC1" "$OUT_FIELD" "$OUT_PNG" "$OUT_BMP"
