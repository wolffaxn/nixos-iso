{ lib, pkgs, ... }:

{
  # Enable bcachefs filesystem support (kernel module + bcachefs-tools)
  boot.supportedFilesystems.bcachefs = true;

  # Ensure the latest kernel is used for bcachefs compatibility
  boot.kernelPackages = lib.mkForce pkgs.linuxPackages_latest;

  # Keyring support for encrypted bcachefs + useful live installer CLI tools
  environment.systemPackages = with pkgs; [
    keyutils
    git
    vim
    parted
    gptfdisk
    tmux
  ];

  # Enable flakes and nix-command inside the live installer environment
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Clear ISO edition (keeps volumeID <= 32 chars) and faster zstd compression for CI
  isoImage.edition = lib.mkForce "bcachefs";
  isoImage.squashfsCompression = "zstd -Xcompression-level 6";
}
