#!/bin/bash -e

	echo -n "Configuring AIO Desktop: "
		install -D -m 644 files/aio-desktop.sh "${ROOTFS_DIR}/etc/profile.d/aio-desktop.sh"
		sed -i 's/^theme=.*/theme=aio/' "${ROOTFS_DIR}/etc/firstboot-wizard.conf"
		echo "Done"
