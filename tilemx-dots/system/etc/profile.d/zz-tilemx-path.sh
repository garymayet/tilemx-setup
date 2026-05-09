# TileMX — make /usr/sbin and /sbin available to non-root users.
# Without this, regular users get "command not found" for reboot, poweroff,
# shutdown, halt, etc. (binaries are at /usr/sbin/* but not in default user PATH).
# Polkit grants local seats permission to reboot/poweroff so plain `reboot`
# works without sudo.
case ":$PATH:" in
    *:/usr/sbin:*) ;;
    *) PATH="$PATH:/usr/sbin:/sbin" ;;
esac
export PATH
