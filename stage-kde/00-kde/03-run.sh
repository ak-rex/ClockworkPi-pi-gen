#!/bin/bash -e

install -D -m 755 files/sddm-autologin "${ROOTFS_DIR}/etc/firstboot-wizard.d/sddm-autologin"
cp -r files/skel/. "${ROOTFS_DIR}/etc/skel/"

on_chroot <<EOF
	systemctl set-default graphical.target
EOF
#	echo "pi ALL=(ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/pi > /dev/null && sudo chmod 0440 /etc/sudoers.d/pi && sudo visudo -c
#	echo "rpi-first-boot-wizard ALL=(ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/rpi-first-boot-wizard > /dev/null && sudo chmod 0440 /etc/sudoers.d/rpi-first-boot-wizard && sudo visudo -c
#	adduser "${FIRST_USER_NAME}" lpadmin