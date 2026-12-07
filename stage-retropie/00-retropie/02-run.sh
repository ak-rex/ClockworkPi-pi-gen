#!/bin/bash -e

install -D -m 755 files/retropie-home "${ROOTFS_DIR}/etc/firstboot-wizard.d/retropie-home"
cp -alf "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/." "${ROOTFS_DIR}/etc/skel/"
