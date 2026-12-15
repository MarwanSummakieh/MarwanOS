# PC1 boot identity

The boot screen uses the first-party PC1 wordmark from
[`MarwanSummakieh/pc1-windows`](https://github.com/MarwanSummakieh/pc1-windows): the measured
PC1 wordmark geometry from `console/shell/src/surfaces/boot.js`.

`pc1-wordmark.svg` keeps the three filled letter paths editable. It is
first-party artwork with no embedded bitmaps, fonts, or external assets.

Run `scripts/make-splash.sh` with ImageMagick 7 to regenerate the Plymouth PNGs
and the static UKI bitmap. The firmware frame shows PC1 on the charcoal field,
and the `pc1` Plymouth theme holds that same frame while the OS and shell
finish starting.

The boot palette follows `shell/src/tv_theme.gd`: solid charcoal `BACKGROUND`
(`#11161C`) and pale-blue `PRIMARY` PC1 lettering (`#BCD9EC`). The PC1 path
geometry and layout are unchanged.
