# ADR 0014 — The Fedora base is gone; MarwanOS is built with Yocto

**Status:** Accepted
**Date:** 2026-12-15
**Supersedes:** [ADR 0002](0002-nvidia-baseline-and-base-image.md)'s base image,
and the bootc build, update and installer mechanics described in ADRs 0003 to 0013

## Decision

MarwanOS no longer derives from Fedora or Universal Blue. The image on PC1 is
MarwanOS's own Yocto (OpenEmbedded) build: its own kernel, systemd-boot, and
signed update bundles read from a USB drive. The Fedora bootc build is removed
from this repository instead of being ported to a newer Fedora release.

Removed: the Containerfile and the workflow that published it to GHCR, the
Universal Blue base and NVIDIA sidecar pins, the gamescope RPM build, the
Anaconda installer and its branding, the bootc, bootupd and dracut
configuration, the `bootc upgrade` update service, the GRUB boot-success timer,
and the scripts, tests and setup guide that existed only for those.

## Why now

The build had stopped working. The pinned base and driver images were deleted
upstream, and the repository that supplied the 32-bit libraries Steam needs on
Fedora 43 was taken down. PC1 had already moved to the Yocto image.

## Consequences

- **This repository does not build an OS image.** The Yocto layers are not in
  it yet. Until they are, it holds the shell, browser, helpers, units and tests.
- The last commit with the Fedora build is tagged `fedora-final`.
- Godot, CEF and godot-cpp pins that lived in the Containerfile are in `config/`.
- Older ADRs, plans and dated bench records keep their wording. They describe
  what was true when they were written; their Fedora, bootc and GRUB
  instructions no longer apply.
