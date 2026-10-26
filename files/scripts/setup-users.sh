#!/usr/bin/env bash
set -euo pipefail

# set default password to "tv"
echo "tv:tv" | chpasswd
