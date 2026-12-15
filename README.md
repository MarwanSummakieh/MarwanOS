# PC1 / MarwanOS

PC1 is a console experience on PC hardware: boot into a custom Linux shell,
install and play games, browse the web, and manage files using **only a
controller**. MarwanOS is the operating system that delivers it: its own Linux
image, built with Yocto, with a Godot shell, Steam, and managed Wine/Proton for
Windows applications. The product aims for
the continuity of a PS5 experience; it is not affiliated with Sony.

> **Build status, December 2026.** The Fedora / Universal Blue base has been
> removed ([ADR 0014](docs/adr/0014-yocto-replaces-fedora.md)). PC1 runs a Yocto
> image whose layers are not in this repository yet, so nothing here builds an
> OS image. This repository holds the shell, browser, helpers, units and tests.
> The last Fedora build is tagged
> [`fedora-final`](https://github.com/MarwanSummakieh/MarwanOS/tree/fedora-final).

## Product requirements

- Every supported flow works without a keyboard or mouse, including sign-in,
  text entry, errors, cancellation, and recovery.
- Windows applications install through a managed compatibility runtime and
  appear in the library. Prefixes are managed automatically; ordinary EXE/MSI
  setup wizards use the controller pointer and on-screen keyboard.
- Known recipes can install unattended in the background. Other installers run
  interactively, then identifiable programs appear on home automatically;
  ambiguous or interrupted installs offer program selection in Downloads.
- Steam remains a supported source of games. PC1 must retain its home/overlay
  controls instead of surrendering the experience to Steam's interface.
- An integrated browser and file manager are required product features.
- The unified game library prioritizes Playnite-style ease of use, automatic
  metadata, persistent play history, controller features and achievements.
- Bluetooth pairing is required; sustained two-pad hardware acceptance remains
  open. An integrated Flathub store is outside the product scope.
- Boot, application handoff, and recovery remain inside the console experience.

## Current implementation

The candidate and acceptance records in [docs/](docs/) up to October 2026 were
made on the Fedora image. They are kept as dated evidence and do not describe
the Yocto image.

| Area | State |
|---|---|
| OS | Yocto (OpenEmbedded) image with its own kernel and systemd-boot; layers not in this repository yet |
| Shell | Godot 4.7.1, controller navigation, library rail, app overlay, compact movable keyboard with saved position, settings, Wi-Fi, updates, power and diagnostics |
| Controller ownership | Exclusive Linux input broker, four remembered player slots with virtual devices only for attached pads, hardware model identities, native virtual-device hotplug, Linux rumble forwarding, Steam Input recapture protection, all-pad Home and gated game input; physical Tekken hotplug/rumble and two-pad acceptance pending; see [controller routing](docs/controller-routing.md) |
| Library | Desktop applications, Steam libraries, standalone Windows executables and managed umu apps; automatic Steam Store metadata/artwork with persistent offline cache, continuous Home game actions and Options → Metadata refresh/match; Settings refreshes all games; see [metadata evidence](docs/game-metadata.md) |
| History and achievements | Persistent actual foreground sessions, totals and recent sorting; per-profile local/Steam achievement providers, automatic keyless Steam catalogs, progress, offline viewing and first-sync-safe unlock notifications. Unsupported schemas/profiles stay explicit; see [achievements](docs/achievements.md) |
| Bluetooth | Controller pairing page, BlueZ agent, codes/confirmation, trust/removal/reconnect; actual dongle acceptance pending; see [Bluetooth](docs/bluetooth.md) |
| Downloads | Native shell queue for HTTP/HTTPS, torrents and browser progress, persistent Linux transfer service, pause/resume, file selection and installer receipts; source integration, target acceptance pending. See [native Downloads](docs/native-downloads.md) and [download flow](docs/download-install-flow.md). |
| Steam | Native client preferred, legacy Flatpak fallback, shared launch/stop helper and controller routing; account/game compatibility requires target validation |
| Browser and files | Embedded Chromium with tabs, history/bookmarks, downloads, controller file uploads and web dialogs; Files search/path/history, split view, previews, cancellable copy/move, rename, trash and restore. See [built-in tools](docs/built-in-tools.md). |
| Windows installation | EXE/MSI setup from Files, portable apps, explicit program selection, launch, minimize/resume, close and confirmed managed-prefix removal; see [the contract and validation](docs/windows-installation.md) |

## Architecture

The Godot shell owns navigation and presentation. Linux helpers perform system
operations and publish state files; the shell sends explicit requests and renders
the answers. The session supervises the compositor and shell. Application
launches pass through `shell/src/launcher.gd` so the library and overlay share
one lifecycle.

The OS root is replaced as a whole by an update. Application installs and user
data live separately under `/var` and the player's home.

| Path | Purpose |
|---|---|
| [os/files/](os/files/) | Helpers, systemd units and image-owned resources |
| [shell/](shell/) | Godot project and controller UI |
| [mowser/](mowser/) | The CEF (Chromium) GDExtension behind the shell's browser |
| [config/](config/) | Pinned Godot, CEF and godot-cpp versions |
| [scripts/](scripts/) | Development, bench and verification tooling |
| [pc1-components.json](pc1-components.json) | Pinned commits and file ownership for the component repositories |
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

The production target is x86-64 Linux with NVIDIA Turing or newer using the open
kernel modules. Run the checks on Linux or WSL with the editor pinned in
[config/godot.env](config/godot.env):

```bash
python3 scripts/components.py --verify
python3 -m unittest discover -s tests -v
GODOT_BIN=/path/to/Godot_v4.7.1-stable_linux.x86_64 bash scripts/check-shell.sh
```

See [shell/README.md](shell/README.md) for shell structure and verification. The
`checks` workflow runs the same three on every pull request and on `main`.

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
