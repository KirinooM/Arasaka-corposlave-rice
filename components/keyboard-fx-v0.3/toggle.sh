#!/usr/bin/env bash
set -euo pipefail
case "${1:-toggle}" in
  on) systemctl --user start arasaka-keyfx.service ;;
  off) systemctl --user stop arasaka-keyfx.service ;;
  toggle)
    if systemctl --user --quiet is-active arasaka-keyfx.service; then
      systemctl --user stop arasaka-keyfx.service
    else
      systemctl --user start arasaka-keyfx.service
    fi ;;
  status)
    if systemctl --user --quiet is-active arasaka-keyfx.service; then echo on; else echo off; fi ;;
  *) echo 'Usage: arasaka-keyfx {on|off|toggle|status}' >&2; exit 2 ;;
esac
