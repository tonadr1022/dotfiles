#!/usr/bin/env sh

. "$(dirname "$0")/../colors.sh"

cores=$(sysctl -n hw.logicalcpu) || exit 1
stats=$(ps -axo pcpu=,uid=,comm= | awk -v cores="$cores" -v uid="$(id -u)" '
    $2 == uid { user += $1 }
    $2 != uid { kernel += $1 }
    $1 > highest {
        highest = $1
        $1 = $2 = ""
        sub(/^ +/, "")
        sub(/^.*\//, "")
        process = $0
    }
    END {
        printf "%.4f %.4f %.0f %.0f%% %s\n",
            kernel / cores / 100, user / cores / 100, (kernel + user) / cores, highest, process
    }
')
read -r system user percent top_process <<STATS
$stats
STATS

color=$WHITE
case $percent in
    [12][0-9]) color=$YELLOW ;;
    [3-6][0-9]) color=$ORANGE ;;
    [7-9][0-9]|[1-9][0-9][0-9]*) color=$RED ;;
esac

sketchybar --set cpu.percent label="$percent%" label.color="$color" \
    --set cpu.top label="$top_process" --push cpu.sys "$system" --push cpu.user "$user"
