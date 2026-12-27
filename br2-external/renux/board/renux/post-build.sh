#!/usr/bin/env bash
# RENUX rootfs post-build: user presets, PAM/GNOME cleanup, GSettings defaults.
set -euo pipefail

: "${TARGET_DIR:?}" "${HOST_DIR:?}" "${STAGING_DIR:?}"

# Buildroot applies system presets later; user presets are up to us.
"${HOST_DIR}/bin/systemctl" --root="${TARGET_DIR}" --global preset-all

rm -f "${TARGET_DIR}/etc/xdg/autostart/pulseaudio.desktop" \
      "${TARGET_DIR}/usr/share/xsessions/gnome.desktop" \
      "${TARGET_DIR}/usr/share/gdm/greeter/autostart/orca-autostart.desktop"

units="${TARGET_DIR}/usr/lib/systemd/user"
for component in Color PrintNotifications Smartcard Wwan; do
    if [ -e "${units}/org.gnome.SettingsDaemon.${component}.target" ]; then
        sed -i "/^Wants=org\\.gnome\\.SettingsDaemon\\.${component}\\.target$/d" \
            "${units}/gnome-session-basic-services.target" \
            "${units}/gnome-session-services.target"
    fi
done

for component in MediaKeys Rfkill Sharing; do
    service="${units}/org.gnome.SettingsDaemon.${component}.service"
    if [ -f "${service}" ]; then
        mkdir -p "${service}.d"
        printf '%s\n' '[Unit]' 'ConditionEnvironment=!XDG_SESSION_CLASS=greeter' \
            > "${service}.d/10-renux-skip-greeter.conf"
    fi
done

# GJS also loads Mutter's private introspection types outside GNOME Shell.
mutter_dir="$(find "${TARGET_DIR}/usr/lib" -maxdepth 1 -type d -name 'mutter-*' -print -quit)"
if [ -n "${mutter_dir}" ]; then
    mkdir -p "${TARGET_DIR}/usr/lib/girepository-1.0"
    for typelib in "${mutter_dir}"/*.typelib; do
        [ -f "${typelib}" ] || continue
        ln -sfn "../$(basename "${mutter_dir}")/$(basename "${typelib}")" \
            "${TARGET_DIR}/usr/lib/girepository-1.0/$(basename "${typelib}")"
    done
fi

# Merge all MIME XML definitions into Buildroot's MIME cache.
mime="$(mktemp -d)"
trap 'rm -rf -- "${mime}"' EXIT
mkdir -p "${mime}/packages"
for x in "${STAGING_DIR}/usr/share/mime/packages"/*.xml "${TARGET_DIR}/usr/share/mime/packages"/*.xml; do
    [ -f "${x}" ] || continue
    cp "${x}" "${mime}/packages/"
done
"${HOST_DIR}/bin/update-mime-database" "${mime}"
install -m 644 "${mime}/mime.cache" "${TARGET_DIR}/usr/share/mime/mime.cache"

# Compile the system dconf database from our overlay's local.d keys.
"${HOST_DIR}/bin/dconf" compile \
    "${TARGET_DIR}/etc/dconf/db/local" \
    "${TARGET_DIR}/etc/dconf/db/local.d"
chmod 644 "${TARGET_DIR}/etc/dconf/db/local"
# AccountsService user record is private.
chmod 600 "${TARGET_DIR}/var/lib/AccountsService/users/renux" 2>/dev/null || true
