#!/usr/bin/env bash
set -euo pipefail

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"

install_profile() {
  local profile_dir="$1"
  [[ -d "$profile_dir" ]] || return 0

  mkdir -p "$profile_dir/chrome"
  cp -f "$SRC_DIR/chrome/userChrome.css" "$profile_dir/chrome/userChrome.css"
  rm -rf "$profile_dir/chrome/titlebuttons"
  cp -r "$SRC_DIR/chrome/titlebuttons" "$profile_dir/chrome/titlebuttons"

  local pref='user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);'
  if [[ ! -f "$profile_dir/user.js" ]] || ! grep -Fq "toolkit.legacyUserProfileCustomizations.stylesheets" "$profile_dir/user.js"; then
    printf '%s\n' "$pref" >> "$profile_dir/user.js"
  fi

  echo "Installed WhiteSur Firefox titlebuttons to: $profile_dir"
}

if [[ $# -gt 0 ]]; then
  for dir in "$@"; do
    install_profile "$dir"
  done
  exit 0
fi

found=0
for base in "$HOME/.config/mozilla/firefox" "$HOME/.mozilla/firefox"; do
  [[ -f "$base/profiles.ini" ]] || continue
  while IFS= read -r rel; do
    [[ -n "$rel" ]] || continue
    if [[ "$rel" == /* ]]; then
      target="$rel"
    else
      target="$base/$rel"
    fi
    if [[ -d "$target" ]]; then
      install_profile "$target"
      found=1
    fi
  done < <(awk -F= '/^Path=/{print $2}' "$base/profiles.ini")
done

if [[ $found -eq 0 ]]; then
  echo "No Firefox profiles found. Pass a profile path explicitly: $0 /path/to/profile" >&2
  exit 1
fi

echo "Restart Firefox for the new window buttons to take effect."
