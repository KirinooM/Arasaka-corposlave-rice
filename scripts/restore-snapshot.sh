#!/usr/bin/env bash
# Safe, user-local restoration of reviewed Corposlave text/config snapshot.
# DEFAULT: DRY RUN. --apply is explicit. NEVER uses sudo or --delete.
set -euo pipefail

usage() {
  cat <<'HELP'
Usage: bash scripts/restore-snapshot.sh [--dry-run | --apply]
Default: --dry-run. Review file diffs before applying.
Requires rsync; only runs under the corposlave user; never touches other accounts.
Does not restore missing assets/binaries, start services or reload Hyprland.
HELP
}
mode="dry-run"
case "${1:-}" in
  ""|--dry-run) ;;
  --apply) mode="apply" ;;
  -h|--help) usage; exit 0 ;;
  *) usage >&2; exit 2 ;;
esac
if (( EUID == 0 )); then
  echo 'Refusing to run as root.' >&2
  exit 1
fi
if [[ "$(id -un)" != 'corposlave' ]]; then
  echo 'This is a single-user archive; refusing to alter a non-corposlave home.' >&2
  exit 1
fi
if [[ "$HOME" != '/home/corposlave' ]]; then
  echo 'Unexpected HOME; review and edit hardcoded paths first.' >&2
  exit 1
fi
if ! command -v rsync >/dev/null 2>&1; then
  echo 'Missing rsync; install with your normal system administration workflow.' >&2
  exit 1
fi
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
repo="$(cd "$script_dir/.." && pwd -P)"
[[ -d "$repo/workstation/config" && -d "$repo/workstation/bin" ]] || {
  echo 'Missing workstation source paths.' >&2
  exit 1
}

if [[ "$mode" == 'dry-run' ]]; then
  echo 'DRY RUN — no files will be changed.'
  rsync -ani -- "$repo/workstation/config/" "$HOME/.config/"
  rsync -ani -- "$repo/workstation/bin/" "$HOME/.local/bin/"
  echo 'Review the results above before using --apply.'
  exit 0
fi

umask 077
backup="$HOME/Downloads/corposlave-restore-backup-$(date +%Y%m%d-%H%M%S)"
[[ ! -e "$backup" ]] || { echo "Refusing existing backup path: $backup" >&2; exit 1; }
mkdir -p -m 700 "$backup/config" "$backup/bin" "$HOME/.config" "$HOME/.local/bin"
echo "Backup of any overwritten files: $backup"
rsync -av --backup --backup-dir="$backup/config" -- \
  "$repo/workstation/config/" "$HOME/.config/"
rsync -av --backup --backup-dir="$backup/bin" -- \
  "$repo/workstation/bin/" "$HOME/.local/bin/"
cat <<'MESSAGE'
Files copied to user home; existing replaced files have backups.
No services were started, no binaries were built, and no session was reloaded.
Verify missing assets, custom locker, KeyFX receiver, startup services and paths
before manually restarting the graphical session.
MESSAGE
