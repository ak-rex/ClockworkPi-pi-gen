if [ "$(tty)" = "/dev/tty1" ] && [ "$(cat "/proc/$PPID/comm")" = "login" ] && command -v aio-desktop >/dev/null; then
	aio-desktop && exit
fi
