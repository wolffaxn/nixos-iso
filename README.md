# NixOS bcachefs Installation ISO

Minimal NixOS (`x86_64-linux`) installation ISO based on `nixos-unstable` with native **bcachefs** support (`boot.supportedFilesystems.bcachefs = true` and `pkgs.linuxPackages_latest`).

## Included Features

- **Base:** `installation-cd-minimal-new-kernel-no-zfs.nix` (`nixos-unstable`)
- **Filesystem:** `bcachefs` (including kernel module, `bcachefs-tools`, and `keyutils`)
- **Installer Tools:** `git`, `vim`, `parted`, `gptfdisk`, `tmux`
- **Nix Features:** `nix-command` and `flakes` pre-enabled in the live environment
- **Compression:** SquashFS with `zstd -Xcompression-level 6`

## Building the ISO via GitHub Actions

The workflow [`.github/workflows/iso.yml`](.github/workflows/iso.yml) builds the ISO reproducibly against the committed `flake.lock`:

1. **Manual build (Artifact, optional Release):**
   - On GitHub, go to **Actions → Build NixOS ISO → Run workflow**.
   - The ISO and its `.sha256` file will be available as a workflow artifact (`nixos-bcachefs-iso`).
   - Optionally enable `create_release` (with a custom `release_tag` if desired) to publish a GitHub Release directly.
2. **Automatic release build via Git tag:**
   ```bash
   git tag v0.1.0
   git push origin v0.1.0
   ```
   Any tag matching `v*` builds the ISO and publishes it along with its `.sha256` checksum as a GitHub Release.

## Updating `flake.lock`

To update to a newer `nixos-unstable` revision:

- **With Nix installed locally:**
  ```bash
  nix flake update
  ```
- **Alternatively via Docker (without a local Nix installation):**
  ```bash
  docker run --rm -v "$PWD:/work" -w /work nixos/nix \
    nix --extra-experimental-features "nix-command flakes" flake update
  ```

Then commit and push the updated `flake.lock`.

## Local Build (Linux `x86_64` with Nix)

```bash
nix build .#iso
ls -lh result/iso/
```

## Verifying the ISO and Writing to a USB Drive

Verify the checksum (with the ISO and `.sha256` file in the same directory):

```bash
sha256sum -c nixos-bcachefs-*.iso.sha256
```

Write the image to a USB drive (carefully check the target device name beforehand, e.g., with `lsblk` or `diskutil list`):

```bash
# Linux
sudo dd if=nixos-bcachefs-*.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

## Using bcachefs in the Live Environment

```bash
# Create a filesystem (example: single partition)
bcachefs format /dev/nvme0n1p2

# Mount the filesystem
mount -t bcachefs /dev/nvme0n1p2 /mnt
```

> **Note:** For the target installation itself, make sure your generated NixOS configuration (`configuration.nix` / flake) also includes `boot.supportedFilesystems = [ "bcachefs" ];` (or `boot.supportedFilesystems.bcachefs = true;`) and a compatible kernel.
