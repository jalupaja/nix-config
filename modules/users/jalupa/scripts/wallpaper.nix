{ pkgs, lib, scripts, globals, ... }:
{
  wallpaper = pkgs.writeShellScript "wallpaper" ''
    set -euo pipefail
    export PATH="${lib.makeBinPath (with pkgs; [ awww coreutils fd gawk jq rofi systemd ])}:$PATH"

    settings_dir="''${XDG_STATE_HOME:-$HOME/.local/state}/wallpaper"
    settings_file="$settings_dir/settings.json"
    starting_dir="$HOME/.wallpapers"
    mode=
    monitors_mode=
    interval=1800
    path=

    fail() {
      printf '%s\n' "$*" >&2
      exit 1
    }

    validate_settings() {
      case "$mode" in
        fixed) [[ -f "$path" ]] || fail "Wallpaper image does not exist: $path" ;;
        random|rotate) [[ -d "$path" ]] || fail "Wallpaper directory does not exist: $path" ;;
        *) fail "Unknown wallpaper mode: $mode" ;;
      esac
      case "$monitors_mode" in
        shared|per-monitor) ;;
        *) fail "Unknown monitor mode: $monitors_mode" ;;
      esac
      [[ "$interval" =~ ^[1-9][0-9]*$ ]] || fail "Enter a positive interval in seconds."
    }

    save_settings() (
      umask 077
      mkdir -p -- "$settings_dir"
      temp_file=$(mktemp "$settings_dir/.settings.XXXXXX")
      trap 'rm -f -- "$temp_file"' EXIT
      jq -n --arg mode "$mode" --arg monitors "$monitors_mode" \
        --arg path "$path" --argjson interval "$interval" \
        '{mode: $mode, monitors: $monitors, path: $path, interval: $interval}' > "$temp_file"
      if [[ "$1" == migrate ]]; then
        # A concurrent picker save takes precedence over migration.
        ln -T -- "$temp_file" "$settings_file" || [[ -f "$settings_file" ]]
      else
        mv -T -- "$temp_file" "$settings_file"
      fi
    )

    migrate_settings() {
      local legacy="$HOME/.wallpapercall" legacy_call
      local pattern='^/nix/store/[^ /]+-wallpaper -r ([123]) -m ([12])( -t ([0-9]+))? -p (/.*)$'
      [[ -f "$legacy" ]] || return 0
      legacy_call=$(<"$legacy")
      [[ "$legacy_call" =~ $pattern ]] || fail "Unrecognized wallpaper settings in $legacy"
      select_mode "''${BASH_REMATCH[1]}"
      select_monitors_mode "''${BASH_REMATCH[2]}"
      interval="''${BASH_REMATCH[4]:-1800}"
      path="''${BASH_REMATCH[5]}"
      save_settings migrate
    }

    select_mode() {
      case "$1" in
        1) mode=rotate ;;
        2) mode=random ;;
        3) mode=fixed ;;
        *) fail "Unknown wallpaper mode: $1" ;;
      esac
    }

    select_monitors_mode() {
      case "$1" in
        1) monitors_mode=per-monitor ;;
        2) monitors_mode=shared ;;
        *) fail "Unknown monitor mode: $1" ;;
      esac
    }

    monitor_names() {
      awww query | awk -F ': ' 'NF > 1 { print ($1 == "" ? $2 : $1) }'
    }

    random_image() {
      IFS= read -r -d "" image < <(fd --type f --absolute-path --print0 . "$path" | shuf -z -n 1) ||
        fail "No files found in wallpaper directory: $path"
    }

    apply_settings() {
      local output_names image output attempt
      local -a settings outputs
      if [[ ! -e "$settings_file" ]]; then
        migrate_settings
      fi
      [[ -f "$settings_file" ]] || return 0
      mapfile -d "" -t settings < <(
        jq -ej '
          select(type == "object" and (.mode | type == "string")
            and (.monitors | type == "string") and (.path | type == "string")
            and (.interval | type == "number"))
          | .mode, "\u0000", .monitors, "\u0000", .path, "\u0000", (.interval | tostring), "\u0000"
        ' "$settings_file"
      )
      [[ "''${#settings[@]}" == 4 ]] || fail "Invalid wallpaper settings: $settings_file"
      mode="''${settings[0]}"
      monitors_mode="''${settings[1]}"
      path="''${settings[2]}"
      interval="''${settings[3]}"
      validate_settings

      for ((attempt = 0; attempt < 50; attempt++)); do
        if output_names=$(monitor_names 2>/dev/null) && [[ -n "$output_names" ]]; then
          break
        fi
        sleep 0.2
      done
      [[ -n "$output_names" ]] || fail "Timed out waiting for awww outputs."

      if [[ "$mode" == fixed ]]; then
        awww img --transition-type fade -- "$path"
        return
      fi

      while true; do
        if [[ "$monitors_mode" == shared ]]; then
          random_image
          awww img --transition-type fade -- "$image"
        else
          if [[ "$mode" == random ]]; then
            random_image
          fi
          mapfile -t outputs <<< "$output_names"
          for output in "''${outputs[@]}"; do
            if [[ "$mode" == rotate ]]; then
              random_image
            fi
            awww img --outputs "$output" --transition-type fade -- "$image"
          done
        fi
        [[ "$mode" == rotate ]] || return 0
        sleep "$interval"
        if [[ "$monitors_mode" == per-monitor ]]; then
          output_names=$(monitor_names)
          while [[ -z "$output_names" ]]; do
            sleep "$interval"
            output_names=$(monitor_names)
          done
        fi
      done
    }

    if [[ "''${1:-}" == --apply ]]; then
      apply_settings
      exit
    fi

    interval_given=false
    while getopts 'r:m:t:p:h' option; do
      case "$option" in
        r) select_mode "$OPTARG" ;;
        m) select_monitors_mode "$OPTARG" ;;
        t) interval="$OPTARG"; interval_given=true ;;
        p) path="$OPTARG" ;;
        h)
          printf '%s\n' \
            'Usage: wallpaper [-r 1|2|3] [-m 1|2] [-t seconds] [-p path]' \
            '  -r  1: random repeat, 2: random once, 3: select once' \
            '  -m  1: per monitor, 2: same wallpaper on all monitors'
          exit 0
          ;;
        *) exit 2 ;;
      esac
    done

    if [[ -z "$mode" ]]; then
      choice=$(printf '%s\n' 'random repeat' 'random once' 'select once' | ${globals.dmenu}) || exit 0
      case "$choice" in
        'random repeat') mode=rotate ;;
        'random once') mode=random ;;
        'select once') mode=fixed ;;
        *) exit 0 ;;
      esac
    fi

    if [[ "$mode" == fixed ]]; then
      monitors_mode=shared
    elif [[ -z "$monitors_mode" ]]; then
      outputs=$(monitor_names 2>/dev/null) || outputs=
      monitors_mode=shared
      if [[ "$outputs" == *$'\n'* ]]; then
        choice=$(printf '%s\n' 'per monitor' 'single monitor' | ${globals.dmenu}) || exit 0
        case "$choice" in
          'per monitor') monitors_mode=per-monitor ;;
          'single monitor') monitors_mode=shared ;;
          *) exit 0 ;;
        esac
      fi
    fi

    if [[ -z "$path" ]]; then
      selector_args=(-p "$starting_dir")
      if [[ "$mode" != fixed ]]; then
        selector_args+=(-d)
      fi
      path=$(${scripts.file_selector} "''${selector_args[@]}") || exit 0
      [[ -n "$path" ]] || exit 0
    fi
    if [[ "$mode" == rotate ]] && ! "$interval_given"; then
      interval=$(printf '%s\n' '1800' | ${globals.dmenu} -p 'Rotate every (seconds)') || exit 0
      [[ -n "$interval" ]] || exit 0
    fi

    path=$(realpath -ms -- "$path")
    validate_settings
    save_settings picker
    systemctl --user restart wallpaper.service
  '';
}
