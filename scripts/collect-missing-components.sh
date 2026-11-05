#!/usr/bin/env bash
# Local-only collection of missing final Corposlave sources and visual candidates.
# DOES NOT use network, Git, sudo, modify installed files, or gather original
# Cyberpunk sound samples. Upload each archive to chat ONLY after local review.
set -euo pipefail
if (( EUID == 0 )); then
  echo 'Run as the corposlave user, never root.' >&2
  exit 1
fi
umask 077
stamp="$(date +%Y%m%d-%H%M%S)"
review="$HOME/Downloads/corposlave-missing-review-$stamp"
[[ ! -e "$review" ]] || { echo "Already exists: $review" >&2; exit 1; }
mkdir -p -m 700 "$review/code/files" "$review/visual-review/files"

copy_one() {
  local rel="$1" kind="$2" src="$HOME/$1" dest="$review/$2/files/$1"
  # Avoid symlinks, special files, large unexpected payloads.
  [[ -f "$src" && ! -L "$src" ]] || return 0
  if (( $(stat -c %s -- "$src") > 2097152 )); then
    printf 'SKIPPED (over 2 MiB): %s\n' "$rel" >> "$review/SKIPPED.txt"
    return 0
  fi
  mkdir -p -- "$(dirname -- "$dest")"
  cp -p -- "$src" "$dest"
  printf '%s\n' "$rel" >> "$review/$kind/FILE_LIST.txt"
}

# Dedicated receiver and possible associated project source (text files only).
# The original compiled event sender is intentionally NOT copied.
while IFS= read -r rel; do
  [[ -z "$rel" || "$rel" == \#* ]] && continue
  copy_one "$rel" code
done <<'SOURCES'
.local/share/arasaka-keyfx/receiver.py
.local/share/arasaka-keyfx/README.md
.local/share/arasaka-keyfx/config.toml
.local/share/arasaka-keyfx/requirements.txt
.local/share/arasaka-keyfx/sender.c
.local/share/arasaka-keyfx/sender.cpp
.local/share/arasaka-keyfx/keyfx-send.c
.local/share/arasaka-keyfx/keyfx-send.cpp
.local/share/arasaka-keyfx/Makefile
.local/src/arasaka-keyfx/receiver.py
.local/src/arasaka-keyfx/sender.c
.local/src/arasaka-keyfx/sender.cpp
.local/src/arasaka-keyfx/Makefile
Downloads/arasaka_keyfx_v03/receiver.py
Downloads/arasaka_keyfx_v03/sender.c
Downloads/arasaka_keyfx_v03/sender.cpp
Downloads/arasaka_keyfx_v03/install.sh
Downloads/arasaka_keyfx_v03/enable-hook.py
Downloads/arasaka_keyfx_v03/patch-bar.py
Downloads/arasaka_keyfx_v03/README.md
SOURCES

# These are visual review candidates only — NOT automatically for GitHub.
# Includes original/icon-derived material whose redistribution rights are unknown.
while IFS= read -r rel; do
  [[ -z "$rel" || "$rel" == \#* ]] && continue
  copy_one "$rel" visual-review
done <<'IMAGES'
.config/hypr/arasaka-lock-logo.png
.config/quickshell/corposlave/arasaka-logo.png
.config/quickshell/arasaka-splash/arasaka-logo.png
.config/quickshell/arasaka-dock/icons/apps.png
.config/quickshell/arasaka-dock/icons/apps.svg
.config/quickshell/arasaka-dock/icons/discord.png
.config/quickshell/arasaka-dock/icons/discord.svg
.config/quickshell/arasaka-dock/icons/notes.png
.config/quickshell/arasaka-dock/icons/notes.svg
.config/quickshell/arasaka-dock/icons/spotify.png
.config/quickshell/arasaka-dock/icons/spotify.svg
.config/quickshell/arasaka-dock/icons/zen.png
.config/quickshell/arasaka-dock/icons/zen.svg
IMAGES
for n in {00..11}; do
  copy_one ".config/quickshell/corposlave/glitch_frames/frame_${n}.png" visual-review
done

{
  echo '# Review needed before sharing any file'
  echo 'Code: inspect receiver.py for secrets, logging, input behavior, device permissions, networking and sound paths.'
  echo 'Visual: inspect all images; logos, app icons and game-derived frames may require rights-holder permission.'
  echo 'Excluded: original game sound samples, browser profiles, compiled sender ELF, shell startup files and any passwords.'
  echo 'No files were installed, committed or uploaded by this script.'
} > "$review/README_REVIEW_FIRST.txt"

# Preserve metadata about the existing sender without copying its executable.
if [[ -f "$HOME/.local/bin/arasaka-keyfx-send" ]]; then
  {
    echo 'Sender executable exists (not captured).'
    command -v file >/dev/null && file -- "$HOME/.local/bin/arasaka-keyfx-send" || true
    sha256sum -- "$HOME/.local/bin/arasaka-keyfx-send" || true
  } > "$review/SENDER_METADATA.txt"
fi

# Locally record only candidate source *paths*, not contents.
{
  echo '# Candidate source paths (inspect before transferring):'
  for dir in "$HOME/.local/share/arasaka-keyfx" "$HOME/.local/src/arasaka-keyfx" "$HOME/Downloads/arasaka_keyfx_v03"; do
    [[ -d "$dir" ]] || continue
    find "$dir" -maxdepth 3 -type f \
      \( -name '*.py' -o -name '*.c' -o -name '*.cpp' -o -name '*.h' -o -name '*.rs' -o -name '*.sh' -o -name 'Makefile' -o -name '*.md' \) \
      -print | LC_ALL=C sort
  done
} > "$review/SOURCE_CANDIDATES.txt"

# Do not collect shell rc files; they may contain credentials. Search privately.
cat > "$review/SHELL_HOOK_REVIEW.txt" <<'SHELL'
To discover where the Kitty/arasaka-welcome hook is started, review locally:
  rg -n 'arasaka-welcome|kitty|ARASAKA_NO_ANIM' ~/.bashrc ~/.zshrc ~/.zprofile ~/.profile ~/.config/fish/config.fish 2>/dev/null
Do not send entire shell profile files if they contain secrets.
SHELL

if [[ -s "$review/code/FILE_LIST.txt" ]]; then
  tar -czf "$HOME/Downloads/corposlave-missing-code-review-$stamp.tar.gz" -C "$review" code README_REVIEW_FIRST.txt SOURCE_CANDIDATES.txt SENDER_METADATA.txt 2>/dev/null || \
    tar -czf "$HOME/Downloads/corposlave-missing-code-review-$stamp.tar.gz" -C "$review" code README_REVIEW_FIRST.txt SOURCE_CANDIDATES.txt
  echo "Code archive: $HOME/Downloads/corposlave-missing-code-review-$stamp.tar.gz"
else
  echo 'No missing code was located at the known paths. See SOURCE_CANDIDATES.txt.'
fi
if [[ -s "$review/visual-review/FILE_LIST.txt" ]]; then
  tar -czf "$HOME/Downloads/corposlave-visual-review-$stamp.tar.gz" -C "$review" visual-review README_REVIEW_FIRST.txt
  echo "Visual-review archive: $HOME/Downloads/corposlave-visual-review-$stamp.tar.gz"
fi
printf 'Review directory: %s\n' "$review"
echo 'Nothing was uploaded or changed in the running desktop.'
