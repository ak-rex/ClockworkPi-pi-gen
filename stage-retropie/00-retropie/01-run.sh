#!/bin/bash -e

	echo -n "Downloading RetroPie: "
		mkdir -p "${STAGE_WORK_DIR}/retropie-dl"
		mkdir -p "${ROOTFS_DIR}/opt/retropie/supplementary" "${ROOTFS_DIR}/opt/retropie/emulators" "${ROOTFS_DIR}/opt/retropie/libretrocores"
		for pkg in supplementary/emulationstation supplementary/kmsxx emulators/retroarch \
			libretrocores/lr-atari800 libretrocores/lr-beetle-ngp libretrocores/lr-beetle-pce-fast libretrocores/lr-beetle-supergrafx \
			libretrocores/lr-bluemsx libretrocores/lr-caprice32 libretrocores/lr-fbneo libretrocores/lr-fceumm libretrocores/lr-fuse \
			libretrocores/lr-gambatte libretrocores/lr-genesis-plus-gx libretrocores/lr-gpsp libretrocores/lr-handy libretrocores/lr-mame2003 \
			libretrocores/lr-mgba libretrocores/lr-mupen64plus-next libretrocores/lr-nestopia libretrocores/lr-pcsx-rearmed libretrocores/lr-picodrive \
			libretrocores/lr-ppsspp libretrocores/lr-prosystem libretrocores/lr-snes9x libretrocores/lr-snes9x2005 libretrocores/lr-snes9x2010 \
			libretrocores/lr-stella2014 libretrocores/lr-vba-next libretrocores/lr-vecx; do
			curl -fsSL "https://files.retropie.org.uk/binaries/trixie-64/rpi4/kms/${pkg}.tar.gz" -o "${STAGE_WORK_DIR}/retropie-dl/${pkg##*/}.tar.gz"
			curl -fsSL "https://files.retropie.org.uk/binaries/trixie-64/rpi4/kms/${pkg}.tar.gz.asc" -o "${STAGE_WORK_DIR}/retropie-dl/${pkg##*/}.tar.gz.asc"
			gpgv --keyring "$(pwd)/files/retropie.gpg" "${STAGE_WORK_DIR}/retropie-dl/${pkg##*/}.tar.gz.asc" "${STAGE_WORK_DIR}/retropie-dl/${pkg##*/}.tar.gz"
			tar xzf "${STAGE_WORK_DIR}/retropie-dl/${pkg##*/}.tar.gz" --no-same-owner -C "${ROOTFS_DIR}/opt/retropie/${pkg%%/*}"
		done

		curl -fsSL "https://codeload.github.com/RetroPie/RetroPie-Setup/tar.gz/27e63d151fedabcbf7d7c56c79bfe24a9480214b" -o "${STAGE_WORK_DIR}/retropie-dl/RetroPie-Setup.tar.gz"
		mkdir -p "${STAGE_WORK_DIR}/retropie-dl/RetroPie-Setup"
		tar xzf "${STAGE_WORK_DIR}/retropie-dl/RetroPie-Setup.tar.gz" --no-same-owner --strip-components=1 -C "${STAGE_WORK_DIR}/retropie-dl/RetroPie-Setup"
		install -D -m 755 "${STAGE_WORK_DIR}/retropie-dl/RetroPie-Setup/scriptmodules/supplementary/runcommand/runcommand.sh" "${ROOTFS_DIR}/opt/retropie/supplementary/runcommand/runcommand.sh"
		install -D -m 644 "${STAGE_WORK_DIR}/retropie-dl/RetroPie-Setup/scriptmodules/inifuncs.sh" "${ROOTFS_DIR}/opt/retropie/lib/inifuncs.sh"
		install -D -m 644 "${STAGE_WORK_DIR}/retropie-dl/RetroPie-Setup/scriptmodules/archivefuncs.sh" "${ROOTFS_DIR}/opt/retropie/lib/archivefuncs.sh"
		mkdir -p "${ROOTFS_DIR}/opt/retropie/supplementary/emulationstation/scripts"
		cp -r "${STAGE_WORK_DIR}/retropie-dl/RetroPie-Setup/scriptmodules/supplementary/emulationstation/." "${ROOTFS_DIR}/opt/retropie/supplementary/emulationstation/scripts/"
		chmod +x "${ROOTFS_DIR}/opt/retropie/supplementary/emulationstation/scripts/inputconfiguration.sh"

		mkdir -p "${ROOTFS_DIR}/etc/emulationstation/themes/carbon-2021"
		curl -fsSL "https://codeload.github.com/RetroPie/es-theme-carbon-2021/tar.gz/15eb13ea28267148c8f8f5f5b15a80b23be29e5a" -o "${STAGE_WORK_DIR}/retropie-dl/es-theme-carbon-2021.tar.gz"
		tar xzf "${STAGE_WORK_DIR}/retropie-dl/es-theme-carbon-2021.tar.gz" --no-same-owner --strip-components=1 -C "${ROOTFS_DIR}/etc/emulationstation/themes/carbon-2021"
	echo "Done"

	echo -n "Setting up RetroPie: "
		install -m 755 files/emulationstation "${ROOTFS_DIR}/usr/bin/emulationstation"
		install -D -m 644 files/99-input.rules "${ROOTFS_DIR}/etc/udev/rules.d/99-input.rules"
		mkdir -p "${ROOTFS_DIR}/opt/retropie/configs/all/retroarch/autoconfig" "${ROOTFS_DIR}/opt/retropie/configs/all/emulationstation"
		install -m 644 files/runcommand.cfg "${ROOTFS_DIR}/opt/retropie/configs/all/runcommand.cfg"
		install -m 644 files/retroarch-core-options.cfg "${ROOTFS_DIR}/opt/retropie/configs/all/retroarch-core-options.cfg"

		prev=""
		while read -r sys id core extra; do
			if [ "${sys}" != "${prev}" ]; then
				mkdir -p "${ROOTFS_DIR}/opt/retropie/configs/${sys}" "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/RetroPie/roms/${sys}"
				printf 'input_remapping_directory = "/opt/retropie/configs/%s/"\n\n#include "/opt/retropie/configs/all/retroarch.cfg"\n' "${sys}" > "${ROOTFS_DIR}/opt/retropie/configs/${sys}/retroarch.cfg"
				echo "default = \"${id}\"" > "${ROOTFS_DIR}/opt/retropie/configs/${sys}/emulators.cfg"
				prev="${sys}"
			fi
			echo "${id} = \"/opt/retropie/emulators/retroarch/bin/retroarch -L /opt/retropie/libretrocores/${core}${extra:+ ${extra}} --config /opt/retropie/configs/${sys}/retroarch.cfg %ROM%\"" >> "${ROOTFS_DIR}/opt/retropie/configs/${sys}/emulators.cfg"
		done < files/emulators.list

		echo 'bluemsx_msxtype = "ColecoVision"' > "${ROOTFS_DIR}/opt/retropie/configs/coleco/retroarch-core-options.cfg"
		sed -i '1i core_options_path = "/opt/retropie/configs/coleco/retroarch-core-options.cfg"' "${ROOTFS_DIR}/opt/retropie/configs/coleco/retroarch.cfg"

		mkdir -p "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/RetroPie/roms/"{arcade,mame-libretro}"/mame2003/"{cfg,ctrlr,diff,hi,memcard,nvram}
		ln -snf megadrive "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/RetroPie/roms/genesis"
		mkdir -p "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/RetroPie/BIOS/fbneo/"{blend,cheats,patched,samples,ips,romdata,snesmsu1,ost,artwork}
		mkdir -p "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/RetroPie/BIOS/mame2003/samples" "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/RetroPie/BIOS/PPSSPP" "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/RetroPie/BIOS/palettes"
		cp "${ROOTFS_DIR}/opt/retropie/libretrocores/lr-fbneo/metadata/hiscore.dat" "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/RetroPie/BIOS/fbneo/"
		cp "${ROOTFS_DIR}/opt/retropie/libretrocores/lr-mame2003/metadata/"{hiscore.dat,cheat.dat} "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/RetroPie/BIOS/mame2003/"
		cp -r "${ROOTFS_DIR}/opt/retropie/libretrocores/lr-bluemsx/"{Databases,Machines} "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/RetroPie/BIOS/"
		cp "${ROOTFS_DIR}/opt/retropie/libretrocores/lr-vecx/"{fast.bin,skip.bin,system.bin} "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/RetroPie/BIOS/"
		cp -r "${ROOTFS_DIR}/opt/retropie/libretrocores/lr-ppsspp/assets/." "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/RetroPie/BIOS/PPSSPP/"
		cp "${STAGE_WORK_DIR}/retropie-dl/RetroPie-Setup/scriptmodules/libretrocores/lr-gambatte/default.pal" "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/RetroPie/BIOS/palettes/"

		mkdir -p "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/.config"
		ln -snf /opt/retropie/configs/all/retroarch "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/.config/retroarch"
		ln -snf /opt/retropie/configs/all/emulationstation "${ROOTFS_DIR}/home/${FIRST_USER_NAME}/.emulationstation"
	echo "Done"

	echo -n "Configuring RetroPie : "
		cp files/es_systems.cfg "${ROOTFS_DIR}/etc/emulationstation/es_systems.cfg"
#		cp files/es_input.cfg "${ROOTFS_DIR}/opt/retropie/configs/all/emulationstation/es_input.cfg"
		cp files/es_settings.cfg "${ROOTFS_DIR}/opt/retropie/configs/all/emulationstation/es_settings.cfg"
#		cp -r files/controllers/* "${ROOTFS_DIR}/opt/retropie/configs/all/retroarch/autoconfig/"
		cp files/retroarch.cfg "${ROOTFS_DIR}/opt/retropie/configs/all/retroarch.cfg"
		cp files/retropie-device "${ROOTFS_DIR}/usr/local/bin/retropie-device"
		cp files/uconsole.conf "${ROOTFS_DIR}/etc/triggerhappy/triggers.d/uconsole.conf"
		install -m 755 files/vol-up "${ROOTFS_DIR}/usr/local/bin/vol-up"
		install -m 755 files/vol-down "${ROOTFS_DIR}/usr/local/bin/vol-down"
		install -m 755 files/vol-mute "${ROOTFS_DIR}/usr/local/bin/vol-mute"
	echo "Done"

on_chroot << EOF
	dialog --create-rc /opt/retropie/configs/all/runcommand-launch-dialog.cfg
	chown -R ${FIRST_USER_NAME}:${FIRST_USER_NAME} /opt/retropie/configs /home/${FIRST_USER_NAME}/RetroPie /home/${FIRST_USER_NAME}/.config
	chown -h ${FIRST_USER_NAME}:${FIRST_USER_NAME} /home/${FIRST_USER_NAME}/.config/retroarch /home/${FIRST_USER_NAME}/.emulationstation
	raspi-config nonint do_boot_behaviour B2
EOF
