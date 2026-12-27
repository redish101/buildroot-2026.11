#!/usr/bin/env bash
# RENUX Buildroot build helper (run inside the 'buildroot' Docker container).
#   /work/br2-external/renux/build.sh          -> build the preconfigured image
#   /work/br2-external/renux/build.sh configure -> regenerate .config from defconfig
set -euo pipefail

here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
top="$(cd -- "${here}/../.." && pwd)"
external="$(cd -- "${here}/../tpmdd" && pwd) ${here}"
out="${RENUX_BUILD_DIR:-${top}/output-renux}"
export BR2_EXTERNAL="${external}"

# /work is a case-insensitive macOS share. glibc 2.44 writes both stamp.os and
# stamp.oS, which collide there and cause a "No rule to make target .../stamp.os"
# failure. Keep the old path as a symlink to a case-sensitive directory inside
# the container. (The symlink already exists on the current container.)
if [ "${out}" = "${top}/output-renux" ] && [ -d /home/builder ]; then
    if [ -L "${out}" ] && [ ! -e "${out}" ]; then
        mkdir -p "$(readlink -- "${out}")"
    elif [ ! -e "${out}" ]; then
        mkdir -p /home/builder/output-renux
        ln -s /home/builder/output-renux "${out}"
    fi
fi

# make resolves its -C directory through getcwd(); use the same real path
# explicitly so HOST_DIR and the host-tool RUNPATHs stay consistent.
if [ -L "${out}" ]; then
    out="$(readlink -f -- "${out}")"
fi

if [ "${1:-}" = configure ]; then
    shift
    make -C "${top}" O="${out}" renux_x86_64_gnome_defconfig
    make -C "${top}" O="${out}" olddefconfig
    exit 0
fi

if [ ! -f "${out}/.config" ]; then
    make -C "${top}" O="${out}" renux_x86_64_gnome_defconfig
    make -C "${top}" O="${out}" olddefconfig
fi
exec make -C "${top}" O="${out}" "$@"
