#!/bin/bash -e

	echo -n "Configuring AIO Desktop: "
		install -D -m 644 files/aio-desktop.sh "${ROOTFS_DIR}/etc/profile.d/aio-desktop.sh"
		sed -i 's/^theme=.*/theme=aio/' "${ROOTFS_DIR}/etc/firstboot-wizard.conf"
		echo "Done"

	echo -n "Configuring Volume and Brightness Keys: "
		sed -i 's/rootwait/rootwait usbhid.quirks=0x1d50:0x615e:0x0040/' "${ROOTFS_DIR}/boot/firmware/cmdline.txt"
		grep -q 'usbhid.quirks=0x1d50:0x615e:0x0040' "${ROOTFS_DIR}/boot/firmware/cmdline.txt"
		echo "Done"
