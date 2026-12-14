#!/usr/bin/env nu

# All supported fields in /etc/locale.conf beside LANG (the only required field)
const LC_OPTIONAL_FIELDS = [
  'lang',
  'language',
  'lc_ctype',
  'lc_numeric',
  'lc_time',
  'lc_collate',
  'lc_monetary',
  'lc_messages',
  'lc_paper',
  'lc_name',
  'lc_address',
  'lc_telephone',
  'lc_measurement',
  'lc_identification'
]
const ZONEINFO_PATH = '/usr/share/zoneinfo/'

# Sets the default system locale using /etc/locale.conf.
# Field names are verified to be correct, values are used as is without verification.
def set_locale [locale_config: record]: nothing -> nothing {
  let conf = $locale_config
    | default 'en_US.UTF-8' lang

  # validate that the input field names exist
  for field in ($conf | columns) {
    if not ($field in $LC_OPTIONAL_FIELDS) {
      return (error make {
        msg: $'Unknown locale.conf field "($field)"'
      })
    }
  }

  # serialize to a `NAME=value\n...` format
  let content = $conf
    | items {|field, val| $"($field | str trim | str upcase)=($val | str trim)"}
    | str join "\n"
  print $"(ansi green)Setting locale.conf to:(ansi reset)\n(ansi cyan)($content)(ansi reset)"

  try {
    $content | save -f /etc/locale.conf
  } catch {|err|
    return (error make {
      msg: $"Failed to set locale\n($err.msg)"
    })
  }
}

# Set the system default timezone `/etc/localtime`.
# All values in `/usr/share/zoneinfo` are a valid `timezone` value,
# so for example `Asia/Damascus` would resolve to `/usr/share/zoneinfo/Asia/Damascus`.
def set_timezone [timezone: string]: nothing -> nothing {
  print $'(ansi green)Setting system timezone to: (ansi cyan)($timezone)(ansi reset)'

  # ensure the input timezone name is a valid path
  if not ($ZONEINFO_PATH ++ $timezone | path exists) {
    return (error make {
      msg: $'Unknown timezone specified: ($timezone)',
    })
  }

  try {
    ^ln -sf $"($ZONEINFO_PATH)($timezone)" /etc/localtime
  } catch {|err|
    return (error make {
      msg: $"Failed to set timezone\n($err.msg)"
    })
  }
}

# Set the keyboard layouts, variants, model and options for X11.
# Sadly on Wayland handling adding layouts is different from one compositor to another,
# so we can't do it here, this is dedicated for x11.
def set_x11_keyboard [config: record]: nothing -> nothing {
  let config = $config
    | default [] layouts
    | default '' model
    | default '' options
  let layouts = $config.layouts

  # collect layout names/variants
  mut names = []
  mut variants = []
  for layout in $layouts {
    if ($layout | get -o name) == null {
      return (error make {
        msg: 'Layout name is required'
      })
    }
    $names = $names | append $layout.name
    $variants = $variants | append ($layout | get -o variant | default "")
  }

  # serialize into a comma separated string
  let layout_str = ($names | str join ',')
  let variant_str = if ($variants | all {|v| $v == ''}) { '' } else { ($variants | str join ',') }

  print $'(ansi green)Setting keyboard layout to: (ansi cyan)($layout_str)(ansi reset)'

  let xorg_content = $"Section \"InputClass\"
\tIdentifier \"system-keyboard\"
\tMatchIsKeyboard \"on\"
\tOption \"XkbLayout\" \"($layout_str)\"
\tOption \"XkbModel\" \"($config.model)\"
\tOption \"XkbVariant\" \"($variant_str)\"
\tOption \"XkbOptions\" \"($config.options)\"
EndSection
"
  mkdir /etc/X11/xorg.conf.d
  $xorg_content | save -f /etc/X11/xorg.conf.d/00-keyboard.conf
}

def main [config: string]: nothing -> nothing {
  let config = $config
    | from json
  if ($config | get -o timezone) != null {
    set_timezone $config.timezone
  }
  if ($config | get -o locale) != null {
    set_locale $config.locale
  }
  if ($config | get -o x11_keyboard) != null {
    set_x11_keyboard $config.x11_keyboard
  }
}