#!/usr/bin/env bash
set -Eeuo pipefail

# Safe, repeatable setup for the mcos-xfce-fresh XFCE desktop configuration.
# Existing files are backed up before they are replaced.

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
GTK_SOURCE="$SCRIPT_DIR/config/gtk.css"
PLANK_SOURCE="$SCRIPT_DIR/config/plank-autostart.desktop"
GTK_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/gtk-3.0"
AUTOSTART_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/autostart"

say() { printf '\n[ mcos-xfce-fresh ] %s\n' "$*"; }
die() { printf '[ mcos-xfce-fresh ] ERROR: %s\n' "$*" >&2; exit 1; }

[[ -f "$GTK_SOURCE" ]] || die "Missing config/gtk.css. Run this script from the repository checkout."
[[ -f "$PLANK_SOURCE" ]] || die "Missing config/plank-autostart.desktop. Run this script from the repository checkout."

if [[ -n "${XDG_CURRENT_DESKTOP:-}" ]] && [[ "${XDG_CURRENT_DESKTOP,,}" != *xfce* ]]; then
  say "Desktop environment reports '$XDG_CURRENT_DESKTOP', not XFCE. Continuing, but review the result before logging in."
fi

install_plank() {
  command -v plank >/dev/null 2>&1 && { say "Plank is already installed."; return 0; }

  local manager="" package="plank"
  if command -v apt-get >/dev/null 2>&1; then manager=apt-get
  elif command -v dnf >/dev/null 2>&1; then manager=dnf
  elif command -v pacman >/dev/null 2>&1; then manager=pacman
  elif command -v zypper >/dev/null 2>&1; then manager=zypper
  else
    say "No supported package manager found; skipping Plank installation. Install Plank manually if desired."
    return 0
  fi

  printf 'Plank is not installed. Install it using %s? [y/N] ' "$manager"
  read -r answer
  [[ "$answer" =~ ^[Yy]$ ]] || { say "Skipping Plank installation."; return 0; }

  case "$manager" in
    apt-get) sudo apt-get update && sudo apt-get install -y "$package" ;;
    dnf) sudo dnf install -y "$package" ;;
    pacman) sudo pacman -S --needed "$package" ;;
    zypper) sudo zypper --non-interactive install "$package" ;;
  esac
}

backup_and_copy() {
  local source="$1" destination="$2"
  mkdir -p "$(dirname -- "$destination")"
  if [[ -e "$destination" ]] && ! cmp -s "$source" "$destination"; then
    local backup="${destination}.bak.$(date +%Y%m%d-%H%M%S)"
    cp -a -- "$destination" "$backup"
    say "Backed up existing file to $backup"
  fi
  install -m 0644 -- "$source" "$destination"
  say "Installed $destination"
}

install_plank
backup_and_copy "$GTK_SOURCE" "$GTK_DIR/gtk.css"
backup_and_copy "$PLANK_SOURCE" "$AUTOSTART_DIR/plank-autostart.desktop"

say "Setup complete. Log out and back in, or restart GTK applications to apply the styling."
