#!/usr/bin/env sh

battery=$(pmset -g batt)
percent=$(printf '%s\n' "$battery" | grep -Eo '[0-9]+%' | head -n 1)
[ -n "$percent" ] || exit 0

case $percent in
    100%|9[0-9]%) icon= ;;
    [6-8][0-9]%) icon= ;;
    [3-5][0-9]%) icon= ;;
    [12][0-9]%) icon= ;;
    *) icon= ;;
esac
case $battery in
    *'AC Power'*) icon=󰂄 ;;
esac

sketchybar --set "$NAME" icon="$icon" label="$percent"
