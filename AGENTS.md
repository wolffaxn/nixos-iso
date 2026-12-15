# AGENTS.md

## Project Overview

This repository builds a minimal `x86_64-linux` NixOS installation ISO based on `nixos-unstable` with native **bcachefs** filesystem support (`boot.supportedFilesystems.bcachefs = true` and `pkgs.linuxPackages_latest`). Because local builds require a Linux `x86_64` Nix host, ISO images are primarily built and published via GitHub Actions.

- **Language / Tooling:** Nix (Flakes), NixOS module system
- **Target Architecture:** `x86_64-linux`
- **Packaging:** NixOS ISO9660 image (`system.build.isoImage`, `zstd -Xcompression-level 6`)
- **CI/CD:** GitHub Actions (`.github/workflows/iso.yml` on `ubuntu-24.04`)

## Repository Structure

- `flake.nix` — Flake entry point pinning `nixpkgs` to `nixos-unstable`, importing `installation-cd-minimal-new-kernel-no-zfs.nix` and `./configuration.nix`, and exposing `nixosConfigurations.bcachefs-iso`, `packages.x86_64-linux.iso`, and `packages.x86_64-linux.default`.
- `flake.lock` — Committed lockfile pinning `nixpkgs` (`nixos-unstable`) for reproducible builds.
- `configuration.nix` — NixOS ISO module enabling `bcachefs`, `linuxPackages_latest`, live installer CLI packages (`keyutils`, `git`, `vim`, `parted`, `gptfdisk`, `tmux`), Nix flakes, and ISO metadata/compression settings.
- `.github/workflows/iso.yml` — Workflow triggered manually (`workflow_dispatch`) or on `v*` tags; builds `.#iso`, generates `.sha256`, uploads the `nixos-bcachefs-iso` artifact, and creates a GitHub Release on `v*` tags or when `create_release=true`.
- `.gitignore` — Ignores Nix and packaging outputs (`/result`, `/result-*`, `/dist`).
- `README.md` — User documentation for GitHub Actions builds, lockfile updates, USB flashing, and `bcachefs` usage.

## Build, Run & Verification Commands

### Nix (Linux `x86_64`)

```bash
# Inspect pinned flake metadata without modifying flake.lock
nix flake metadata --json --no-write-lock-file

# Build the ISO reproducibly against the committed flake.lock
nix build .#iso --no-write-lock-file --print-build-logs

# Verify built ISO output and checksum
ls -lh result/iso/
sha256sum -c nixos-bcachefs-*.iso.sha256
```

### Updating `flake.lock`

```bash
# With local Nix installed
nix flake update

# Without local Nix (using Docker)
docker run --rm -v "$PWD:/work" -w /work nixos/nix \
  nix --extra-experimental-features "nix-command flakes" flake update
```

### Workflow Validation (local, without Nix)

When editing `.github/workflows/iso.yml`, validate YAML syntax and lint all shell `run:` blocks with `bash -n` and `shellcheck` if available.

## Conventions & Important Details

- **Checked-in `flake.lock`:** `.github/workflows/iso.yml` requires `flake.lock` to exist and builds with `--no-write-lock-file`. Do not remove `flake.lock` or bypass it in CI unless explicitly requested.
- **No-ZFS latest-kernel base:** Keep `installation-cd-minimal-new-kernel-no-zfs.nix` as the base profile so `pkgs.linuxPackages_latest` does not break on ZFS kernel module incompatibilities.
- **ISO naming & 32-byte `volumeID` limit:** Customize the ISO name via `isoImage.edition = lib.mkForce "...";` (not deprecated `isoImage.isoBaseName`, and not unforced `image.baseName`). Keep `isoImage.edition` short so `isoImage.volumeID` (`nixos-<edition>-<release>-x86_64`) stays at or below 32 characters, otherwise NixOS evaluation assertions fail.
- **CI runner constraints:** `.github/workflows/iso.yml` intentionally frees disk space on `ubuntu-24.04`, expects exactly one `*.iso` in `result/iso/`, and uses `zstd -Xcompression-level 6` for faster SquashFS builds.
- **Workflow security:** Pass GitHub Actions expressions (`${{ inputs.* }}`, step outputs) to shell steps via `env:` variables rather than interpolating them directly into `run:` scripts.
- **Generated files:** Never commit `/result`, `/result-*`, `/dist`, or temporary release notes files.

## Agent Guidelines

- Keep changes minimal, idiomatic Nix, and strictly scoped to the task.
- When renaming or adding Nix modules imported by `flake.nix` (such as `configuration.nix`), update all references in `flake.nix`, `README.md`, and `AGENTS.md`.
- After editing `.github/workflows/iso.yml`, verify YAML validity and check shell blocks with `bash -n` / `shellcheck`.
- After editing `flake.nix` or `configuration.nix`, run `nix build .#iso --no-write-lock-file` on a Linux `x86_64` Nix host when available (or note clearly if local Nix is unavailable).
- Keep this `AGENTS.md` updated whenever repository structure, flake outputs, or workflow triggers/commands change.
