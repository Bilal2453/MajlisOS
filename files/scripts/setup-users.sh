#!/usr/bin/env bash
set -euo pipefail

chmod 644 /usr/lib/userdb/tv.user
ln -s /usr/lib/userdb/tv.user /usr/lib/userdb/1000.user

chmod 600 /usr/lib/userdb/tv.user-privileged
ln -s /usr/lib/userdb/tv.user-privileged /usr/lib/userdb/1000.user-privileged

chmod 644 /usr/lib/userdb/nopasswd.group
ln -s /usr/lib/userdb/nopasswd.group /usr/lib/userdb/900.group
