#!/usr/bin/env bash
set -euo pipefail

# set default locales and timezone globally
timedatectl set-timezone Asia/Riyadh
localectl set-locale LANG=ar_SA.UTF-8 LANGUAGE=ar_SA.UTF-8:en_US.UTF-8
