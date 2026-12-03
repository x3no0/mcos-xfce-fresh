#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP_DIR="/tmp/macos-xfce-build"

if [ "$(id -u)" -eq 0 ]; then
    SUDO=""
else
    SUDO="sudo"
fi

echo "=================================================="
echo "  Installing macOS Fresh for XFCE4...             "
echo "=================================================="

echo "[1/6] Memasang paket dependensi..."
$SUDO apt-get update -y
$SUDO apt-get install -y --no-install-recommends \
    git curl wget unzip ca-certificates dbus-x11 \
    xfce4-panel xfce4-whiskermenu-plugin plank \
    gtk2-engines-murrine sassc fonts-inter librsvg2-common

# Paket opsional Global Menu & system info (aman jika tidak tersedia di repo)
$SUDO apt-get install -y --no-install-recommends \
    xfce4-appmenu-plugin appmenu-gtk2-module appmenu-gtk3-module fastfetch || true

mkdir -p "$HOME/.themes" "$HOME/.icons" "$HOME/.config/gtk-3.0" \
         "$HOME/.config/autostart" "$HOME/.local/share/plank/themes" \
         "$HOME/Pictures/Wallpapers"
rm -rf "$TMP_DIR" && mkdir -p "$TMP_DIR"

echo "[2/6] Mengunduh WhiteSur GTK, Icons, & Cursors..."
git clone --depth=1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git "$TMP_DIR/gtk"
git clone --depth=1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "$TMP_DIR/icons"
git clone --depth=1 https://github.com/vinceliuice/WhiteSur-cursors.git "$TMP_DIR/cursors"

echo "[3/6] Memasang tema, ikon, kursor, & tema Plank..."
bash "$TMP_DIR/gtk/install.sh" -d "$HOME/.themes" -c Dark -t blue
bash "$TMP_DIR/icons/install.sh" -d "$HOME/.icons"

rm -rf "$HOME/.icons/WhiteSur-cursors"
cp -r "$TMP_DIR/cursors/dist" "$HOME/.icons/WhiteSur-cursors"

rm -rf "$HOME/.local/share/plank/themes/macOS-Fresh"
cp -r "$TMP_DIR/gtk/other/plank/theme-Dark" "$HOME/.local/share/plank/themes/macOS-Fresh"

echo "[4/6] Mengunduh wallpaper macOS Sequoia..."
WALLPAPER_PATH="$HOME/Pictures/Wallpapers/macos-sequoia.jpg"
curl -fsSL "https://raw.githubusercontent.com/vinceliuice/WhiteSur-wallpapers/main/1080p/Sequoia-Dark.jpg" \
    -o "$WALLPAPER_PATH" || true

echo "[5/6] Menerapkan konfigurasi CSS, Dock, & Global Menu..."
if [ -f "$REPO_DIR/config/gtk.css" ]; then
    cp "$REPO_DIR/config/gtk.css" "$HOME/.config/gtk-3.0/gtk.css"
else
    cat << 'EOF' > "$HOME/.config/gtk-3.0/gtk.css"
.xfce4-panel {
    background-color: rgba(24, 24, 28, 0.76);
    border-bottom: 1px solid rgba(255, 255, 255, 0.12);
    color: #f5f5f7;
    font-weight: 500;
}
.xfce4-panel button,
.-vala-panel-appmenu-core > menuitem {
    border-radius: 6px;
    padding: 2px 8px;
    color: #f5f5f7;
    transition: all 120ms ease;
}
.xfce4-panel button:hover,
.-vala-panel-appmenu-core > menuitem:hover {
    background-color: rgba(255, 255, 255, 0.16);
}
.-vala-panel-appmenu-core > menuitem:first-child {
    font-weight: 700;
}
#whiskermenu-window,
menu,
.menu,
popover {
    border-radius: 12px;
    border: 1px solid rgba(255, 255, 255, 0.14);
    background-color: rgba(30, 30, 35, 0.94);
}
EOF
fi

if [ -f "$REPO_DIR/config/plank-autostart.desktop" ]; then
    cp "$REPO_DIR/config/plank-autostart.desktop" "$HOME/.config/autostart/plank.desktop"
else
    cat << 'EOF' > "$HOME/.config/autostart/plank.desktop"
[Desktop Entry]
Type=Application
Name=Plank Dock
Comment=macOS Style Floating Dock
Exec=plank
Icon=plank
Terminal=false
Categories=Utility;
X-GNOME-Autostart-enabled=true
EOF
fi

for file in "$HOME/.xprofile" "$HOME/.bashrc" "$HOME/.profile"; do
    [ -f "$file" ] || touch "$file"
    grep -qxF 'export GTK_MODULES="appmenu-gtk-module"' "$file" || echo 'export GTK_MODULES="appmenu-gtk-module"' >> "$file"
done

run_xfconf() {
    if [ -z "$DBUS_SESSION_BUS_ADDRESS" ]; then
        dbus-run-session -- xfconf-query "$@"
    else
        xfconf-query "$@"
    fi
}

echo "[6/6] Mengonfigurasi XFCE4 Theme, Global Menu, & Top Panel..."
run_xfconf -c xsettings -p /Net/ThemeName --create -t string -s "WhiteSur-Dark-blue"
run_xfconf -c xsettings -p /Net/IconThemeName --create -t string -s "WhiteSur-dark"
run_xfconf -c xsettings -p /Gtk/CursorThemeName --create -t string -s "WhiteSur-cursors"
run_xfconf -c xsettings -p /Gtk/FontName --create -t string -s "Inter 10"
run_xfconf -c xsettings -p /Gtk/Modules --create -t string -s "appmenu-gtk-module"
run_xfconf -c xsettings -p /Gtk/ShellShowsMenubar --create -t bool -s true
run_xfconf -c xsettings -p /Gtk/ShellShowsAppmenu --create -t bool -s true

run_xfconf -c xfwm4 -p /general/theme --create -t string -s "WhiteSur-Dark-blue"
run_xfconf -c xfwm4 -p /general/title_font --create -t string -s "Inter Semi-Bold 10"
run_xfconf -c xfwm4 -p /general/button_layout --create -t string -s "CMH|"
run_xfconf -c xfwm4 -p /general/use_compositing --create -t bool -s true

run_xfconf -c xfce4-panel -p /panels -r -R 2>/dev/null || true
run_xfconf -c xfce4-panel -p /plugins -r -R 2>/dev/null || true

run_xfconf -c xfce4-panel -p /panels --create -a -t int -s 1
run_xfconf -c xfce4-panel -p /panels/panel-1/position --create -t string -s "p=6;x=0;y=0"
run_xfconf -c xfce4-panel -p /panels/panel-1/position-locked --create -t bool -s true
run_xfconf -c xfce4-panel -p /panels/panel-1/size --create -t uint -s 28
run_xfconf -c xfce4-panel -p /panels/panel-1/length --create -t uint -s 100
run_xfconf -c xfce4-panel -p /panels/panel-1/plugin-ids --create -a \
    -t int -s 1 -t int -s 2 -t int -s 3 -t int -s 4 -t int -s 5

run_xfconf -c xfce4-panel -p /plugins/plugin-1 --create -t string -s "whiskermenu"
run_xfconf -c xfce4-panel -p /plugins/plugin-1/button-icon --create -t string -s "start-here"
run_xfconf -c xfce4-panel -p /plugins/plugin-1/show-button-title --create -t bool -s false

# Plugin 2: Global Menu (otomatis fallback ke Window Menu jika appmenu tidak tersedia)
if ls /usr/lib/*/xfce4/panel/plugins/libappmenu.so /usr/lib/xfce4/panel/plugins/libappmenu.so >/dev/null 2>&1; then
    run_xfconf -c xfce4-panel -p /plugins/plugin-2 --create -t string -s "appmenu"
    run_xfconf -c xfce4-panel -p /plugins/plugin-2/compact-mode --create -t bool -s false
    run_xfconf -c xfce4-panel -p /plugins/plugin-2/bold-application-name --create -t bool -s true
else
    run_xfconf -c xfce4-panel -p /plugins/plugin-2 --create -t string -s "windowmenu"
    run_xfconf -c xfce4-panel -p /plugins/plugin-2/style --create -t uint -s 1
fi

run_xfconf -c xfce4-panel -p /plugins/plugin-3 --create -t string -s "separator"
run_xfconf -c xfce4-panel -p /plugins/plugin-3/expand --create -t bool -s true
run_xfconf -c xfce4-panel -p /plugins/plugin-3/style --create -t uint -s 0

run_xfconf -c xfce4-panel -p /plugins/plugin-4 --create -t string -s "systray"
run_xfconf -c xfce4-panel -p /plugins/plugin-4/square-icons --create -t bool -s true

run_xfconf -c xfce4-panel -p /plugins/plugin-5 --create -t string -s "clock"
run_xfconf -c xfce4-panel -p /plugins/plugin-5/digital-layout --create -t uint -s 3
run_xfconf -c xfce4-panel -p /plugins/plugin-5/digital-time-format --create -t string -s "%a %b %e  %H:%M"

if [ -f "$WALLPAPER_PATH" ]; then
    WALL_PROPS=$(run_xfconf -c xfce4-desktop -l 2>/dev/null | grep "last-image" || true)
    if [ -n "$WALL_PROPS" ]; then
        for prop in $WALL_PROPS; do
            run_xfconf -c xfce4-desktop -p "$prop" -s "$WALLPAPER_PATH"
        done
    else
        run_xfconf -c xfce4-desktop -p /backdrop/screen0/monitor0/workspace0/last-image --create -t string -s "$WALLPAPER_PATH"
    fi
fi

if command -v gsettings >/dev/null 2>&1; then
    run_gsettings() {
        if [ -z "$DBUS_SESSION_BUS_ADDRESS" ]; then
            dbus-run-session -- gsettings "$@"
        else
            gsettings "$@"
        fi
    }
    run_gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ theme 'macOS-Fresh' 2>/dev/null || true
    run_gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ icon-size 44 2>/dev/null || true
    run_gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ zoom-enabled true 2>/dev/null || true
    run_gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ zoom-percent 135 2>/dev/null || true
    run_gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ hide-mode 'intellihide' 2>/dev/null || true
fi

rm -rf "$TMP_DIR"
export GTK_MODULES="appmenu-gtk-module"

if [ -n "$DISPLAY" ]; then
    xfce4-panel -r >/dev/null 2>&1 || true
    pkill -x plank 2>/dev/null || true
    nohup plank >/dev/null 2>&1 &
fi

echo "=================================================="
echo "  SUKSES! Instalasi macOS Fresh XFCE4 Selesai.    "
echo "=================================================="
