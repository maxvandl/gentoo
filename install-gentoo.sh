#!/bin/bash
set -e

echo "[*] Updating environment..."
source /etc/profile
export PS1="(chroot) $PS1"

# === TIMEZONE ===
echo "[*] Setting timezone to UTC..."
echo "UTC" > /etc/timezone
emerge --config sys-libs/timezone-data

# === LOCALE ===
echo "[*] Configuring locales..."
echo "en_US.UTF-8 UTF-8" >> /etc/locale.gen
locale-gen
eselect locale set en_US.utf8
env-update && source /etc/profile

# === BASIC SYSTEM TOOLS ===
echo "[*] Installing basic tools..."
emerge --ask app-admin/sysklogd sys-process/cronie syslog-ng vim dhcpcd net-misc/netifrc sudo

rc-update add sysklogd default
rc-update add cronie default
rc-update add dhcpcd default

# === KERNEL ===
echo "[*] Installing kernel sources and genkernel..."
emerge --ask sys-kernel/gentoo-sources sys-kernel/genkernel

echo "[*] Building kernel with genkernel (this may take a while)..."
genkernel all

# === FSTAB ===
echo "[*] Generating fstab..."
cat <<EOF > /etc/fstab
/dev/sda1   /boot   vfat    defaults        0 2
/dev/sda2   none    swap    sw              0 0
/dev/sda3   /       ext4    noatime         0 1
EOF

# === NETWORK ===
echo "[*] Configuring hostname and network..."
echo "gentoo" > /etc/hostname
cat <<EOF > /etc/conf.d/net
config_eth0="dhcp"
EOF
ln -s /etc/init.d/net.lo /etc/init.d/net.eth0
rc-update add net.eth0 default

# === GRUB ===
echo "[*] Installing GRUB bootloader..."
emerge --ask sys-boot/grub:2
grub-install --target=x86_64-efi --efi-directory=/boot
grub-mkconfig -o /boot/grub/grub.cfg

# === ROOT PASSWORD ===
echo "[*] Set root password:"
passwd

# === USER ===
echo "[*] Creating user maks..."
useradd -m -G users,wheel,audio,video -s /bin/bash maks
echo "[*] Set password for user maks:"
passwd maks

# Enable sudo for wheel group
echo "%wheel ALL=(ALL) ALL" > /etc/sudoers.d/wheel
chmod 440 /etc/sudoers.d/wheel

echo "[*] Basic Gentoo installation is complete!"
echo "You can now exit chroot, unmount, and reboot."

