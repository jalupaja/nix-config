{ pkgs, globals, ... }:
{
  mount = pkgs.pkgs.writeShellScript "mount" ''
    set -o pipefail

    jq() { ${pkgs.jq}/bin/jq "$@"; }
    menu() { ${globals.dmenu} "$@"; }

    get_devices() {
        lsblk --json --list --exclude 7 --output TYPE,NAME,PKNAME,SIZE,FSTYPE,MOUNTPOINTS |
            jq -r --arg action "$1" --arg disk "''${2-}" '
                def mounted: any(.mountpoints[]?; . != null and . != "");
                .blockdevices[]
                | if $action == "disks" then
                    select(.type == "disk") | [.name, .size] | @tsv
                  else
                    select(.type == "disk" or .type == "part")
                    | select(.fstype != "swap")
                    | if $action == "mount" then
                        select(.fstype != null and .fstype != "" and (mounted | not))
                        | [.name, .size] | @tsv
                      elif $action == "eject" then
                        select((.name == $disk or .pkname == $disk) and mounted)
                        | .name
                      else
                        select(mounted) | [.name, .size, .mountpoints[0]] | @tsv
                      end
                  end
            '
    }

    select_device() {
        get_devices "$1" | column -t -s $'\t' | menu "$2" | awk 'NR == 1 {print $1}'
    }

    eject_disk() {
        local disk="$1" mounted_devices device
        mounted_devices=$(get_devices eject "$disk") || return 1
        if [ -n "$mounted_devices" ]; then
            while IFS= read -r device; do
                udisksctl unmount -b "/dev/$device" || return 1
            done <<< "$mounted_devices"
        fi
        udisksctl power-off -b "/dev/$disk"
    }

    getopts "mue" flag
    case "$flag" in
        e)
            device=$(select_device disks " eject ") || exit 0
            [ -n "$device" ] || exit 0
            eject_disk "$device" || notify-send -a "umount" "Ejecting failed!"
            ;;
        u)
            device=$(select_device unmount " umount ") || exit 0
            [ -n "$device" ] || exit 0
            udisksctl unmount -b "/dev/$device" || notify-send -a "umount" "Unmounting failed!"
            ;;
        *)
            device=$(select_device mount " mount ") || exit 0
            [ -n "$device" ] || exit 0
            udisksctl mount -b "/dev/$device" || notify-send -a "mount" "Mounting failed!"
            ;;
    esac
  '';
}
