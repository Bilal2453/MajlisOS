#!/usr/bin/env bash
set -euo pipefail

# set the proper permissions on sudoers configs
chmod 0440 /etc/sudoers.d/*

# set a default password to the tv account
systemd-sysusers && echo "tv:tv" | chpasswd

# stamp build-time IMAGE_VERSION into os-release
source /usr/lib/os-release
IMAGE_VERSION="${VERSION_ID}.$(date -u +%Y%m%d.%H%M)"
sed -i '/^IMAGE_VERSION=/d' /usr/lib/os-release
printf '\nIMAGE_VERSION="%s"\n' "${IMAGE_VERSION}" >> /usr/lib/os-release

# update CA trust store (picks up any custom anchors in /usr/share/pki/ca-trust-source/anchors)
update-ca-trust

# install custom SELinux policy for Waydroid Android 16 APEX binder IPC
semodule -i /usr/share/selinux/packages/waydroid-apex-binder.cil

# revert build-time dnf keepcache setting
sed -i '/^keepcache=True$/d' /etc/dnf/dnf.conf

# finally run the linter
bootc container lint
