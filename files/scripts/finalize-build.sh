#!/usr/bin/env bash
set -euo pipefail

# set the proper permissions on sudoers configs
chmod 0440 /etc/sudoers.d/*

# set a default password to the tv account
systemd-sysusers && echo "tv:tv" | chpasswd

# clean build-time leftovers
rm -rf /run/* /var/log/dnf5.log* /var/cache/*

# finally run the linter
bootc container lint --fatal-warnings --skip var-tmpfiles
