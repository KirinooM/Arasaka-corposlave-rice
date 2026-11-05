#!/bin/sh
# Read-only status for Corposlave / Quickshell. Never needs sudo.
printf 'DATE|%s\n' "$(date '+%m/%d/%Y %H:%M')"

if command -v wpctl >/dev/null 2>&1; then
    vol=$(wpctl get-volume '@DEFAULT_AUDIO_SINK@' 2>/dev/null)
    pct=$(printf '%s\n' "$vol" | awk '{printf "%.0f", $2 * 100}')
    case "$pct" in ''|*[!0-9]*) pct=0;; esac
    case "$vol" in *MUTED*) muted=1;; *) muted=0;; esac
    printf 'VOLUME|%s|%s\n' "$pct" "$muted"
else
    printf 'VOLUME|0|0\n'
fi

battery=''
for p in /sys/class/power_supply/BAT*/capacity; do
    if [ -r "$p" ]; then battery=${p%/capacity}; break; fi
done
if [ -n "$battery" ]; then
    pct=$(cat "$battery/capacity" 2>/dev/null)
    state=$(cat "$battery/status" 2>/dev/null)
    case "$pct" in ''|*[!0-9]*) pct=-1;; esac
    printf 'BATTERY|%s|%s\n' "$pct" "${state:-Unknown}"
else
    printf 'BATTERY|-1|Unavailable\n'
fi

# Read backlight values from sysfs (no UPower required).
for p in /sys/class/backlight/*/brightness; do
    if [ -r "$p" ]; then
        max="${p%/brightness}/max_brightness"
        if [ -r "$max" ]; then
            b=$(cat "$p" 2>/dev/null); m=$(cat "$max" 2>/dev/null)
            if [ "${m:-0}" -gt 0 ] 2>/dev/null; then
                pct=$(( (100*b + m/2) / m ))
                printf 'BRIGHTNESS|%s\n' "$pct"
                break
            fi
        fi
    fi
done

if command -v powerprofilesctl >/dev/null 2>&1; then
    profile=$(powerprofilesctl get 2>/dev/null)
    if [ -n "$profile" ]; then printf 'PROFILE|1|%s\n' "$profile"; else printf 'PROFILE|0|unavailable\n'; fi
else
    printf 'PROFILE|0|unavailable\n'
fi
if command -v cava >/dev/null 2>&1; then printf 'CAVA|1\n'; else printf 'CAVA|0\n'; fi

# Repair-bench Awake mode, read-only status for the dashboard.
if systemctl --user is-active --quiet arasaka-awake.service; then
    printf 'AWAKE|1\n'
else
    printf 'AWAKE|0\n'
fi
