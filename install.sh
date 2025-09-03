#!/bin/bash
set -e

# === CONFIG ===
DISK="/dev/sda"
EFI_PART="${DISK}1"
SWAP_PART="${DISK}2"
ROOT_PART="${DISK}3"
STAGE3_URL="https://distfiles.gentoo.org/releases/amd64/autobuilds/current-stage3-amd64-desktop-openrc/stage3-amd64-desktop-openrc-latest.tar.xz"

# === CHECKS ===
echo "[*] WARNING: This will wipe $DISK"
read -p "Type YES to continue: " confirm
[ "$confirm" == "YES" ] || exit 1

# === PARTITIONING ===
echo "[*] Partitioning $DISK ..."
sgdisk --zap-all "$DISK"
sgdisk -n 1:0:+512M -t 1:ef00 "$DISK"     # EFI
sgdisk -n 2:0:+2G    -t 2:8200 "$DISK"    # swap
sgdisk -n 3:0:0      -t 3:8300 "$DISK"    # root

# === FORMATTING ===
echo "[*] Formatting partitions ..."
mkfs.vfat -F32 "$EFI_PART"
mkswap "$SWAP_PART"
mkfs.ext4 "$ROOT_PART"

# === MOUNTING ===
echo "[*] Mounting filesystems ..."
mount "$ROOT_PART" /mnt/gentoo
mkdir /mnt/gentoo/boot
mount "$EFI_PART" /mnt/gentoo/boot
swapon "$SWAP_PART"

# === STAGE3 ===
echo "[*] Downloading and extracting Stage3 ..."
cd /mnt/gentoo
wget "$STAGE3_URL" -O stage3.tar.xz
tar xpvf stage3.tar.xz --xattrs-include='*.*' --numeric-owner

# === PREPARE CHROOT ===
echo "[*] Preparing chroot environment ..."
mount --types proc /proc /mnt/gentoo/proc
mount --rbind /sys /mnt/gentoo/sys
mount --make-rslave /mnt/gentoo/sys
mount --rbind /dev /mnt/gentoo/dev
mount --make-rslave /mnt/gentoo/dev
cp -L /etc/resolv.conf /mnt/gentoo/etc/

echo "[*] Done! Now run:"
echo "    chroot /mnt/gentoo /bin/bash"
echo "    source /etc/profile"
echo "    export PS1=\"(chroot) \$PS1\""

