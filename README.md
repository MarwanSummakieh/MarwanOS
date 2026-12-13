# PC1 / MarwanOS

PC1 is a console experience on PC hardware: boot into a custom Linux shell,
install and play games, browse the web, and manage files using **only a
controller**. MarwanOS is the operating-system image that delivers it: a
Fedora / Universal Blue bootc image with a Godot shell, a gamescope session,
Steam, and managed Wine/Proton for Windows applications. The product aims for
the continuity of a PS5 experience; it is not affiliated with Sony.

## Product requirements

- Every supported flow works without a keyboard or mouse, including sign-in,
  text entry, errors, cancellation, and recovery.
- Windows applications install through a managed compatibility runtime and
  appear in the library. Prefixes are managed automatically; ordinary EXE/MSI
  setup wizards use the controller pointer and on-screen keyboard.
- Known recipes can install unattended in the background. Other installers run
  interactively, followed by explicit selection of the installed program.
- Steam remains a supported source of games. PC1 must retain its home/overlay
  controls instead of surrendering the experience to Steam's interface.
- An integrated browser and file manager are required product features.
- The unified game library prioritizes Playnite-style ease of use, automatic
  metadata, persistent play history, controller features and achievements.
- Bluetooth pairing is required; hardware validation is waiting for the Bluetooth
  dongle. An integrated Flathub store is outside the product scope.
- Boot, application handoff, and recovery remain inside the console experience.

See the [current roadmap](docs/roadmap.md) for priorities, dependencies and
Tekken 8's pending metadata acceptance; installation and library registration
completed on 2026-10-06.

## Current implementation

This is a bootable development distro. The current build runs in a UEFI VM
with its integrated browser, Files, controller input and Windows application
lifecycle verified. Physical NVIDIA/controller/TV acceptance remains necessary.
See the [current acceptance record](docs/acceptance-2026-10-05.md) for evidence,
artifact details and supported feature boundaries. Historical observations in
other documents describe their dated builds.

| Area | State |
|---|---|
| OS | Fedora 43 / Universal Blue bootc image, pinned NVIDIA open-module sidecar, Plymouth splash, supervised gamescope session and Xorg/Openbox compatibility session for VMs |
| Shell | Godot 4.7.1, controller navigation, library rail, app overlay, compact movable keyboard with saved position, settings, Wi-Fi, updates, power and diagnostics |
| Controller ownership | Exclusive Linux input broker, shell-owned Home/Share, gated virtual application controller, neutral controls on handoff/disconnect; see [controller routing](docs/controller-routing.md) |
| Library | Desktop applications, native and legacy Flatpak Steam libraries including custom library folders, standalone Windows executables and managed umu applications |
| Windows installation | EXE/MSI setup from Files, portable apps, explicit program selection, launch, minimize/resume, close and confirmed managed-prefix removal. The final image's service and first-use runtime passed the real 7-Zip lifecycle; see [the contract and validation](docs/windows-installation.md) |
| Steam | Native client preferred, legacy Flatpak fallback, shared launch/stop helper and controller routing; account/game compatibility requires target validation |
| Browser and files | Embedded Chromium with tabs, history/bookmarks, downloads, controller file uploads and web dialogs; Files search/path/history, split view, previews, cancellable copy/move, rename, trash and restore. See [built-in tools](docs/built-in-tools.md). |
| Verification | 55 Python regressions, controller shell suites, real Chromium workflows, kernel input routing, Windows-app lifecycle, controller-only USB installation and installed-system cold boot. Physical controller/TV/NVIDIA acceptance remains separate |

## Architecture

The Godot shell owns navigation and presentation. Linux helpers perform system
operations and publish state files; the shell sends explicit requests and renders
the answers. The session supervises the compositor and shell. Application
launches pass through `shell/src/launcher.gd` so the library and overlay share
one lifecycle.

The OS ships as a container image. `bootc upgrade` stages an OS update and
`bootc rollback` selects the previous deployment. Application installs and user
data persist separately under `/var` and the player's home; OS rollback does
not undo those files.

| Path | Purpose |
|---|---|
| [os/Containerfile](os/Containerfile) | OS packages, pinned build inputs, shell export and image assertions |
| [os/files/](os/files/) | Helpers, systemd units, boot configuration and image-owned resources |
| [os/installer/](os/installer/) | Controller-driven installer media: input, keyboard and theme |
| [shell/](shell/) | Godot project and controller UI |
| [mowser/](mowser/) | The CEF (Chromium) GDExtension behind the shell's browser |
| [scripts/](scripts/) | Build, installer media, development and verification tooling |
| [pc1-components.json](pc1-components.json) | Pinned commits and file ownership for the component repositories |
| [docs/dev-setup.md](docs/dev-setup.md) | Existing build-host and hardware development setup |
| [docs/adr/](docs/adr/) | Historical architectural decisions; newer product requirements can supersede their scope |

## Repositories

Development is organized through the
[PC1 GitHub Project](https://github.com/users/MarwanSummakieh/projects/3).
This repository is the OS integration repository; the components are developed
in their own repositories and copied here at pinned commits
(see [docs/repositories.md](docs/repositories.md)).

| Repository | Owns |
|---|---|
| [pc1-shell](https://github.com/MarwanSummakieh/pc1-shell) | Godot shell, embedded Chromium (Mowser), Files and keyboard |
| [pc1-installers](https://github.com/MarwanSummakieh/pc1-installers) | Windows/Proton installation worker, setup bridge and recipes |
| [pc1-controllers](https://github.com/MarwanSummakieh/pc1-controllers) | Linux input broker and application-controller routing |
| [pc1-services](https://github.com/MarwanSummakieh/pc1-services) | Audio manager and notification inbox |
| [pc1-fdm](https://github.com/MarwanSummakieh/pc1-fdm) | Controller-friendly FDM Classic download manager (GPLv3) |

```bash
# Check that the integrated copies match the pinned component commits:
python3 scripts/components.py --verify
```

The earlier Windows-based attempt is [pc1-windows](https://github.com/MarwanSummakieh/pc1-windows).

## Development

The production target is x86-64 Linux with NVIDIA Turing or newer using the
pinned open-module stack. Linux/WSL with Podman is the build environment. Keep
the Godot editor and export templates aligned with `GODOT_VERSION` in the
Containerfile. Do not update the base/driver pair casually: the existing hardware
regression investigation is in [docs/flicker-nvidia-610.md](docs/flicker-nvidia-610.md).

```bash
# From a configured Linux/WSL build host, at the repository root:
./scripts/build-push.sh --no-push

# Controller, Files, keyboard and lifecycle regressions (pinned editor):
bash scripts/check-shell.sh
python3 -m unittest discover -s tests -v

# Export and exercise the shell against a locally built runtime image:
./scripts/xvfb-shell-verify.sh
```

See [shell/README.md](shell/README.md) for shell structure and verification.
Image publication and USB flashing are separate operations; inspect the relevant
script and target before using them.

## Image and updates

The `build` workflow (`.github/workflows/build.yml`) runs the regression suites,
builds `os/Containerfile` and pushes `ghcr.io/marwansummakieh/marwanos:latest`
plus a `0.0.<timestamp>` tag. An installed system tracks that image; on the
target, `bootc upgrade && systemctl reboot` moves to the new build.
`scripts/make-installer.sh` turns the image into installable media with
bootc-image-builder. The `checks` workflow verifies the pinned component copies
and runs the test suites on every push and pull request.

## Documentation status

This README and the [current roadmap](docs/roadmap.md) describe the current product
direction. The phase plans, Steam
client contract, and handoff notes record earlier iterations, including removed
features. In particular, “a console has no browser” and removing Steam entirely
are not the current requirements. Proposed shell replacement or Steam removal
documents are not implementation instructions for this milestone.

## License

MIT. See [LICENSE](LICENSE). Bundled third-party assets keep their own licenses
(for example the Inter font in `os/branding/fonts/` and the Phosphor icons in
`shell/assets/phosphor/`).
