{ pkgs, globals, ... }:
{
  volume = pkgs.writeShellScript "volume" ''
    set -o pipefail
    export LC_ALL=C

    pactl() { ${pkgs.pulseaudio}/bin/pactl "$@"; }
    jq() { ${pkgs.jq}/bin/jq "$@"; }
    menu() { ${globals.dmenu} "$@"; }

    list_audio() {
      pactl --format=json list "$1"
    }

    get_volume() {
      pactl "get-$1-volume" "$2" | {
        read -r line || exit 1
        if [[ "$line" =~ ([0-9]+%) ]]; then
          printf '%s\n' "''${BASH_REMATCH[1]}"
        else
          exit 1
        fi
      }
    }

    get_mute() {
      local status
      status=$(pactl "get-$1-mute" "$2") || return
      case "$status" in
        "Mute: yes") echo 1 ;;
        "Mute: no") echo 0 ;;
        *) return 1 ;;
      esac
    }

    choose_target() {
      local rows selection
      rows=$(list_audio "$1" | jq -r --arg kind "$1" --arg default "$2" '
        (if $default == "" then empty else [$default, "Default"] end),
        (.[] |
          select($kind != "sources" or (.monitor_source // "") == "") |
          if $kind == "sink-inputs" then
            [.index, ((.properties["media.name"] // .properties["application.name"] // "Stream \(.index)") +
              (if .corked then " (PAUSED)" else " (RUNNING)" end))]
          else
            [(.name), ((.description // .name) + " (\(.state))")]
          end)
        | "\(.[0])\t\(.[1] | gsub("[[:cntrl:]]"; " "))"
      ') || return 2
      [[ -n "$rows" ]] || return 1

      local -a entries
      mapfile -t entries <<< "$rows"
      selection=$(printf '%s\n' "''${entries[@]#*$'\t'}" | menu -format i -no-custom) || return 1
      [[ "$selection" =~ ^(0|[1-9][0-9]*)$ ]] || return 1
      (( selection < ''${#entries[@]} )) || return 1
      printf '%s\n' "''${entries[selection]%%$'\t'*}"
    }

    edit_volume() {
      local kind=$1 target=$2 current value
      if [[ "$kind" == sink-input ]]; then
        current=$(list_audio sink-inputs | jq -er --arg id "$target" '
          .[] | select((.index | tostring) == $id) |
          .volume | to_entries | .[0].value.value_percent
        ') || return
      else
        current=$(get_volume "$kind" "$target") || return
      fi

      value=$(printf '%s\n' toggle 5 15 50 70 99 | menu -window-title " $current ") || return 0
      case "$value" in
        toggle) pactl "set-$kind-mute" "$target" toggle ;;
        *)
          [[ "$value" =~ ^[0-9]+%?$ ]] || return 0
          pactl "set-$kind-volume" "$target" "''${value%%%}%"
          ;;
      esac
    }

    show_menu() {
      local action target output
      action=$(printf '%s\n' 'output volume' 'app volume' 'app output' 'mic volume' 'set default output' |
        menu -no-custom) || return 0
      case "$action" in
        'output volume')
          target=$(choose_target sinks @DEFAULT_SINK@) || return "$(($? - 1))"
          edit_volume sink "$target"
          ;;
        'app volume'|'app output')
          target=$(choose_target sink-inputs "") || return "$(($? - 1))"
          if [[ "$action" == 'app volume' ]]; then
            edit_volume sink-input "$target"
          else
            output=$(choose_target sinks @DEFAULT_SINK@) || return "$(($? - 1))"
            if [[ "$output" == @DEFAULT_SINK@ ]]; then
              output=$(pactl get-default-sink) || return
            fi
            pactl move-sink-input "$target" "$output"
          fi
          ;;
        'mic volume')
          target=$(choose_target sources @DEFAULT_SOURCE@) || return "$(($? - 1))"
          edit_volume source "$target"
          ;;
        'set default output')
          target=$(choose_target sinks "") || return "$(($? - 1))"
          pactl set-default-sink "$target"
          ;;
      esac
    }

    case "$1" in
      "") show_menu; exit $? ;;
      -b) get_volume source @DEFAULT_SOURCE@; exit $? ;;
      -c) get_mute source @DEFAULT_SOURCE@; exit $? ;;
      -m) pactl set-source-mute @DEFAULT_SOURCE@ toggle; exit $? ;;
      -l) pactl set-source-volume @DEFAULT_SOURCE@ -5%; exit $? ;;
      -u) pactl set-source-volume @DEFAULT_SOURCE@ +5%; exit $? ;;
      -s)
        if [[ ! "$2" =~ ^[+-]?[0-9]+%?$ ]]; then
          echo "Usage: volume -s PERCENT" >&2
          exit 2
        fi
        ;;
      -v|-a|-i|-d|-t) ;;
      *) echo "Unknown volume option: $1" >&2; exit 2 ;;
    esac

    # Follow the outputs that are playing audio, falling back to the default.
    active_sinks=$(list_audio sink-inputs |
      jq -r '[.[] | select(.corked == false) | .sink] | unique[]') || exit 1
    outputs=(@DEFAULT_SINK@)
    if [[ -n "$active_sinks" ]]; then
      mapfile -t outputs <<< "$active_sinks"
    fi

    case "$1" in
      -v) get_volume sink "''${outputs[0]}"; exit $? ;;
      -a) get_mute sink "''${outputs[0]}"; exit $? ;;
      -i) change=+5% ;;
      -d) change=-5% ;;
      -s) change="''${2%%%}%" ;;
    esac

    result=0
    for output in "''${outputs[@]}"; do
      if [[ "$1" == -t ]]; then
        pactl set-sink-mute "$output" toggle || result=$?
      else
        pactl set-sink-volume "$output" "$change" || result=$?
      fi
    done
    exit "$result"
  '';
}
