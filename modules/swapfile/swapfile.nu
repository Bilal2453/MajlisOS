#!/usr/bin/env nu
# Generated with Gemini Neon 4

# Generates a bash script that runs at runtime to set up swap

const INIT_SCRIPT_PATH = '/usr/libexec/swapfile-init'
const SYSTEMD_UNIT_DIR = '/usr/lib/systemd/system'

const INIT_SCRIPT_TEMPLATE = '#!/usr/bin/env bash
set -euo pipefail

SWAP_FILE="@SWAP_FILE@"
SWAP_DIR="@SWAP_DIR@"
SWAP_SIZE="@SWAP_SIZE@"

if [[ -f "$SWAP_FILE" ]]; then
    exit 0
fi

mkdir -p -m 0700 "$SWAP_DIR"
chown root:root "$SWAP_DIR"

FS_TYPE=$(findmnt -no FSTYPE -T "$SWAP_DIR")

if [[ "$FS_TYPE" == "btrfs" ]]; then
    btrfs filesystem mkswapfile --size "$SWAP_SIZE" "$SWAP_FILE"
else
    fallocate -l "$SWAP_SIZE" "$SWAP_FILE"
    chown root:root "$SWAP_FILE"
    chmod 0600 "$SWAP_FILE"
    mkswap "$SWAP_FILE"
fi

restorecon -RF "$SWAP_DIR" 2>/dev/null || true
chcon -t swapfile_t "$SWAP_FILE" 2>/dev/null || true
'

def write_init_script [swap_size: string, swap_file_path: string, swap_dir_path: string]: nothing -> nothing {
  let content = $INIT_SCRIPT_TEMPLATE
    | str replace --all '@SWAP_FILE@' $swap_file_path
    | str replace --all '@SWAP_DIR@' $swap_dir_path
    | str replace --all '@SWAP_SIZE@' $swap_size

  print $'(ansi green)Writing swapfile init script to: (ansi cyan)($INIT_SCRIPT_PATH)(ansi reset)'
  mkdir ($INIT_SCRIPT_PATH | path dirname)
  $content | save -f $INIT_SCRIPT_PATH
  ^chmod 0755 $INIT_SCRIPT_PATH
}

def write_systemd_units [swap_file_path: string, swap_unit: string]: nothing -> nothing {
  let init_unit_path = ($SYSTEMD_UNIT_DIR | path join 'swapfile-init.service')
  let swap_unit_path = ($SYSTEMD_UNIT_DIR | path join $swap_unit)

  let init_unit_content = $"[Unit]
Description=Initialize persistent swapfile at ($swap_file_path)
DefaultDependencies=no
ConditionPathExists=!($swap_file_path)

After=local-fs.target
Before=($swap_unit) swap.target shutdown.target
Conflicts=shutdown.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=($INIT_SCRIPT_PATH)

[Install]
WantedBy=swap.target
"

  let swap_unit_content = $"[Unit]
Description=Persistent swapfile at ($swap_file_path)
After=swapfile-init.service

[Swap]
What=($swap_file_path)

[Install]
WantedBy=swap.target
"

  print $'(ansi green)Writing systemd units: (ansi cyan)swapfile-init.service(ansi reset), (ansi cyan)($swap_unit)(ansi reset)'
  mkdir $SYSTEMD_UNIT_DIR
  $init_unit_content | save -f $init_unit_path
  $swap_unit_content | save -f $swap_unit_path
}

def main [config: string]: nothing -> nothing {
  let config = $config
    | from json

  let swap_size = $config.size? | default '4G' | str trim
  let swap_file_path = $config.path? | default '/var/swap/swapfile' | str trim

  if not ($swap_file_path | str starts-with '/') {
    return (error make {
      msg: $'Swapfile path must be absolute: "($swap_file_path)"'
    })
  }

  let swap_dir_path = $swap_file_path | path dirname
  if $swap_dir_path == '/' {
    return (error make {
      msg: $'Swapfile should be placed inside a subdirectory (e.g. /var/swap/swapfile), got: "($swap_file_path)"'
    })
  }

  let swap_unit = (^systemd-escape --path --suffix=swap $swap_file_path | str trim)

  write_init_script $swap_size $swap_file_path $swap_dir_path
  write_systemd_units $swap_file_path $swap_unit

  print $'(ansi green)Enabling swapfile systemd units(ansi reset)'
  ^systemctl enable swapfile-init.service $swap_unit
}
