#!/bin/bash -e

	echo -n "Fix Battery Charge Rate: "
		echo 'KERNEL=="axp20x-battery", ATTR{constant_charge_current_max}="2200000", ATTR{constant_charge_current}="2000000"' >> "${ROOTFS_DIR}/etc/udev/rules.d/99-uconsole-charging.rules"
		echo "OK"
	rm -rf "${ROOTFS_DIR}/control_template"
		install -D -m 755 files/clockworkpi-initramfs "${ROOTFS_DIR}/etc/initramfs/post-update.d/clockworkpi-initramfs"
		cat files/initramfs-modules >> "${ROOTFS_DIR}/etc/initramfs-tools/modules"
		install -D -m 644 files/cloud-init-quiet.conf "${ROOTFS_DIR}/etc/systemd/system/cloud-init-main.service.d/quiet.conf"
		install -D -m 644 files/cloud-init-quiet.conf "${ROOTFS_DIR}/etc/systemd/system/cloud-init-network.service.d/quiet.conf"
		install -D -m 644 files/cloud-init-quiet.conf "${ROOTFS_DIR}/etc/systemd/system/cloud-config.service.d/quiet.conf"
		install -D -m 644 files/cloud-init-quiet.conf "${ROOTFS_DIR}/etc/systemd/system/cloud-final.service.d/quiet.conf"
