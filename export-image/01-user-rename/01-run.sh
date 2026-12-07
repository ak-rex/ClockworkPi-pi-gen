#!/bin/bash -e

if [ -e "${ROOTFS_DIR}/usr/sbin/firstboot-wizard" ]; then
	rm -f "${ROOTFS_DIR}/etc/xdg/autostart/piwiz.desktop"
elif [[ "${DISABLE_FIRST_BOOT_USER_RENAME}" == "0" ]]; then
	on_chroot <<- EOF
		SUDO_USER="${FIRST_USER_NAME}" rename-user -f -s
	EOF
else
	rm -f "${ROOTFS_DIR}/etc/xdg/autostart/piwiz.desktop"
fi
