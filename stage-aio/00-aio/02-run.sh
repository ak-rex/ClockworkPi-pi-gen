#!/bin/bash -e

	echo "Removing Packages: "
on_chroot << EOF
	apt-get -y -o APT::AutoRemove::SuggestsImportant=false purge --autoremove \
		build-essential gcc make dpkg-dev gdb pkg-config manpages-dev \
		python-is-python3 python3-venv python3-libgpiod python3-gpiozero python3-rpi-lgpio python3-spidev python3-smbus2 python3-rich \
		cloud-init rpi-cloud-init-mods \
		rpicam-apps-lite mkvtoolnix v4l-utils kms++-utils \
		cifs-utils ntfs-3g libmtp-runtime p7zip-full \
		lua5.1 luajit strace ed ncdu \
		apt-listchanges debconf-utils pastebinit ssh-import-id \
		rpi-update rpi-eeprom rpi-connect-lite rpi-keyboard-config rpi-keyboard-fw-update rpi-usb-gadget raspi-utils \
		fonts-nanum fonts-baekmuk fonts-unfonts-core \
		firmware-atheros firmware-libertas \
		libdecor-0-plugin-1-gtk
EOF
	echo "Done"
