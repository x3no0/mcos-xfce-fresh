#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP_DIR="/tmp/macos-xfce-build"
NEW_USER="adrian"
NEW_USER_FULLNAME="Adrian"
FORCE_FULL=false

[ "${1:-}" = "--full" ] && FORCE_FULL=true

if [ "$(id -u)" -eq 0 ]; then
    SUDO=""
else
    SUDO="sudo"
fi

echo "=================================================="
echo "  macOS Fresh XFCE4 (Smart Incremental Installer) "
echo "=================================================="

# [1/7] Cek & pasang paket hanya jika belum terinstal
NEED_PKG=false
for pkg in xfce4-panel xfce4-whiskermenu-plugin xfce4-genmon-plugin plank fonts-inter; do
    dpkg -s "$pkg" >/dev/null 2>&1 || NEED_PKG=true
done

if [ "$FORCE_FULL" = true ] || [ "$NEED_PKG" = true ]; then
    echo "[1/7] Memasang paket dependensi & plugin panel..."
    $SUDO apt-get update -y
    $SUDO apt-get install -y --no-install-recommends \
        git curl wget unzip ca-certificates dbus-x11 sudo \
        xfce4-panel xfce4-whiskermenu-plugin xfce4-genmon-plugin \
        plank gtk2-engines-murrine sassc fonts-inter librsvg2-common
else
    echo "[1/7] Paket dependensi sudah terpasang (lewati)."
fi

mkdir -p "$HOME/.themes" "$HOME/.icons" "$HOME/.config/gtk-3.0" \
         "$HOME/.config/autostart" "$HOME/.config/menus" \
         "$HOME/.local/share/plank/themes" "$HOME/Pictures/Wallpapers"

# [2/7] & [3/7] Unduh & pasang WhiteSur hanya jika belum ada (atau jika memakai --full)
if [ "$FORCE_FULL" = true ] || \
   [ ! -d "$HOME/.themes/WhiteSur-Dark-blue" ] || \
   [ ! -d "$HOME/.icons/WhiteSur-dark" ] || \
   [ ! -d "$HOME/.icons/WhiteSur-cursors" ] || \
   [ ! -d "$HOME/.local/share/plank/themes/macOS-Fresh" ]; then
    rm -rf "$TMP_DIR" && mkdir -p "$TMP_DIR"
    echo "[2/7] Mengunduh WhiteSur GTK, Icons, & Cursors..."
    git clone --depth=1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git "$TMP_DIR/gtk"
    git clone --depth=1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "$TMP_DIR/icons"
    git clone --depth=1 https://github.com/vinceliuice/WhiteSur-cursors.git "$TMP_DIR/cursors"

    echo "[3/7] Memasang tema, ikon, kursor, & tema Plank..."
    bash "$TMP_DIR/gtk/install.sh" -d "$HOME/.themes" -c Dark -t blue
    bash "$TMP_DIR/icons/install.sh" -d "$HOME/.icons"

    rm -rf "$HOME/.icons/WhiteSur-cursors"
    cp -r "$TMP_DIR/cursors/dist" "$HOME/.icons/WhiteSur-cursors"

    rm -rf "$HOME/.local/share/plank/themes/macOS-Fresh"
    cp -r "$TMP_DIR/gtk/other/plank/theme-Dark" "$HOME/.local/share/plank/themes/macOS-Fresh"
    rm -rf "$TMP_DIR"
else
    echo "[2/7] Tema & ikon WhiteSur sudah terpasang (lewati unduhan ulang)."
    echo "[3/7] Aset tema lokal sudah siap (lewati)."
fi

# [4/7] Pasang ikon SVG baterai & script monitor jika belum ada (atau mode --full)
if [ "$FORCE_FULL" = true ] || [ ! -x /usr/local/bin/tablet-battery.sh ]; then
    echo "[4/7] Memasang ikon SVG baterai tablet & script monitor..."
    $SUDO mkdir -p /usr/local/share/icons/macos-battery

    cat << 'EOF' | $SUDO tee /usr/local/share/icons/macos-battery/bat-100.svg >/dev/null
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="14" viewBox="0 0 24 14">
  <rect x="1" y="2" width="19" height="10" rx="2.5" fill="none" stroke="#f5f5f7" stroke-width="1.4"/>
  <rect x="3" y="4" width="15" height="6" rx="1.2" fill="#34c759"/>
  <path d="M21.5 5v4a1.5 1.5 0 0 0 0-4z" fill="#f5f5f7"/>
</svg>
EOF

    cat << 'EOF' | $SUDO tee /usr/local/share/icons/macos-battery/bat-80.svg >/dev/null
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="14" viewBox="0 0 24 14">
  <rect x="1" y="2" width="19" height="10" rx="2.5" fill="none" stroke="#f5f5f7" stroke-width="1.4"/>
  <rect x="3" y="4" width="12" height="6" rx="1.2" fill="#f5f5f7"/>
  <path d="M21.5 5v4a1.5 1.5 0 0 0 0-4z" fill="#f5f5f7"/>
</svg>
EOF

    cat << 'EOF' | $SUDO tee /usr/local/share/icons/macos-battery/bat-60.svg >/dev/null
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="14" viewBox="0 0 24 14">
  <rect x="1" y="2" width="19" height="10" rx="2.5" fill="none" stroke="#f5f5f7" stroke-width="1.4"/>
  <rect x="3" y="4" width="9" height="6" rx="1.2" fill="#f5f5f7"/>
  <path d="M21.5 5v4a1.5 1.5 0 0 0 0-4z" fill="#f5f5f7"/>
</svg>
EOF

    cat << 'EOF' | $SUDO tee /usr/local/share/icons/macos-battery/bat-40.svg >/dev/null
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="14" viewBox="0 0 24 14">
  <rect x="1" y="2" width="19" height="10" rx="2.5" fill="none" stroke="#f5f5f7" stroke-width="1.4"/>
  <rect x="3" y="4" width="6" height="6" rx="1.2" fill="#ff9f0a"/>
  <path d="M21.5 5v4a1.5 1.5 0 0 0 0-4z" fill="#f5f5f7"/>
</svg>
EOF

    cat << 'EOF' | $SUDO tee /usr/local/share/icons/macos-battery/bat-20.svg >/dev/null
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="14" viewBox="0 0 24 14">
  <rect x="1" y="2" width="19" height="10" rx="2.5" fill="none" stroke="#ff3b30" stroke-width="1.4"/>
  <rect x="3" y="4" width="3.5" height="6" rx="1" fill="#ff3b30"/>
  <path d="M21.5 5v4a1.5 1.5 0 0 0 0-4z" fill="#ff3b30"/>
</svg>
EOF

    cat << 'EOF' | $SUDO tee /usr/local/share/icons/macos-battery/bat-charging.svg >/dev/null
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="14" viewBox="0 0 24 14">
  <rect x="1" y="2" width="19" height="10" rx="2.5" fill="none" stroke="#34c759" stroke-width="1.4"/>
  <rect x="3" y="4" width="15" height="6" rx="1.2" fill="#34c759" fill-opacity="0.45"/>
  <polygon points="11.5,3 8,7.5 10.5,7.5 9.5,11 13.5,6.5 11,6.5" fill="#ffffff"/>
  <path d="M21.5 5v4a1.5 1.5 0 0 0 0-4z" fill="#34c759"/>
</svg>
EOF

    cat << 'EOF' | $SUDO tee /usr/local/bin/tablet-battery.sh >/dev/null
#!/usr/bin/env bash
ICON_DIR="/usr/local/share/icons/macos-battery"
CAP=""
STAT=""

if [ -r "/data/data/com.termux/files/usr/tmp/tablet_battery.txt" ]; then
    CAP=$(awk -F= '/^CAP=/{print $2}' /data/data/com.termux/files/usr/tmp/tablet_battery.txt 2>/dev/null)
    STAT=$(awk -F= '/^STAT=/{print $2}' /data/data/com.termux/files/usr/tmp/tablet_battery.txt 2>/dev/null)
fi

if [ -z "$CAP" ] && [ -r "/sys/class/power_supply/battery/capacity" ]; then
    CAP=$(cat /sys/class/power_supply/battery/capacity 2>/dev/null)
    STAT=$(cat /sys/class/power_supply/battery/status 2>/dev/null)
fi

if [ -z "$CAP" ] && [ -x "/data/data/com.termux/files/usr/bin/termux-battery-status" ]; then
    JSON=$(timeout 1 /data/data/com.termux/files/usr/bin/termux-battery-status 2>/dev/null || true)
    CAP=$(echo "$JSON" | grep -oE '"percentage":[[:space:]]*[0-9]+' | grep -oE '[0-9]+')
    STAT=$(echo "$JSON" | grep -oE '"status":[[:space:]]*"[^"]+"' | cut -d'"' -f4)
fi

if [ -z "$CAP" ]; then
    echo "<img>${ICON_DIR}/bat-80.svg</img>"
    echo "<tool>Baterai Tablet: Jalankan bridge Termux untuk pembacaan</tool>"
    exit 0
fi

if [[ "$STAT" =~ ^(Charging|CHARGING|Full|FULL)$ ]]; then
    ICON="${ICON_DIR}/bat-charging.svg"
    LABEL="Mengisi daya"
elif [ "$CAP" -gt 80 ]; then
    ICON="${ICON_DIR}/bat-100.svg"
    LABEL="Daya baterai"
elif [ "$CAP" -gt 60 ]; then
    ICON="${ICON_DIR}/bat-80.svg"
    LABEL="Daya baterai"
elif [ "$CAP" -gt 40 ]; then
    ICON="${ICON_DIR}/bat-60.svg"
    LABEL="Daya baterai"
elif [ "$CAP" -gt 20 ]; then
    ICON="${ICON_DIR}/bat-40.svg"
    LABEL="Baterai sedang"
else
    ICON="${ICON_DIR}/bat-20.svg"
    LABEL="Baterai lemah"
fi

echo "<img>${ICON}</img>"
echo "<tool>${LABEL}: ${CAP}%</tool>"
EOF
    $SUDO chmod +x /usr/local/bin/tablet-battery.sh
else
    echo "[4/7] Ikon & monitor baterai sudah terpasang (lewati)."
fi

# [5/7] Perbarui konfigurasi CSS, Menu Tools, & Autostart Dock
echo "[5/7] Menerapkan pembaruan CSS, Menu Tools, & Autostart..."
WALLPAPER_PATH="$HOME/Pictures/Wallpapers/macos-sequoia.jpg"
if [ "$FORCE_FULL" = true ] || [ ! -s "$WALLPAPER_PATH" ]; then
    curl -fsSL "https://raw.githubusercontent.com/vinceliuice/WhiteSur-wallpapers/main/1080p/Sequoia-Dark.jpg" \
        -o "$WALLPAPER_PATH" 2>/dev/null || true
fi

cat << 'EOF' > "$HOME/.config/gtk-3.0/gtk.css"
.xfce4-panel {
    background-color: rgba(24, 24, 28, 0.78);
    border-bottom: 1px solid rgba(255, 255, 255, 0.12);
    color: #f5f5f7;
    font-weight: 500;
}
.xfce4-panel button {
    border-radius: 6px;
    padding: 2px 8px;
    color: #f5f5f7;
    transition: all 120ms ease;
}
.xfce4-panel button:hover {
    background-color: rgba(255, 255, 255, 0.16);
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

cat << 'EOF' > "$HOME/.config/menus/macos-tools.menu"
<!DOCTYPE Menu PUBLIC "-//freedesktop//DTD Menu 1.0//EN"
 "http://www.freedesktop.org/standards/menu-spec/1.0/menu.dtd">
<Menu>
  <Name>Tools</Name>
  <DefaultAppDirs/>
  <DefaultDirectoryDirs/>
  <Include>
    <Or>
      <Category>System</Category>
      <Category>Settings</Category>
      <Category>Utility</Category>
    </Or>
  </Include>
</Menu>
EOF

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

run_xfconf() {
    if [ -z "$DBUS_SESSION_BUS_ADDRESS" ]; then
        dbus-run-session -- xfconf-query "$@"
    else
        xfconf-query "$@"
    fi
}

# [6/7] Terapkan pembaruan tata letak panel & tema XFCE4
echo "[6/7] Memperbarui tata letak Top Panel & tema XFCE4..."
APPLE_ICON=$(find "$HOME/.icons/WhiteSur" -name "start-here.svg" -o -name "distributor-logo.svg" 2>/dev/null | head -n 1)
[ -z "$APPLE_ICON" ] && APPLE_ICON="start-here"

run_xfconf -c xsettings -p /Net/ThemeName --create -t string -s "WhiteSur-Dark-blue"
run_xfconf -c xsettings -p /Net/IconThemeName --create -t string -s "WhiteSur-dark"
run_xfconf -c xsettings -p /Gtk/CursorThemeName --create -t string -s "WhiteSur-cursors"
run_xfconf -c xsettings -p /Gtk/FontName --create -t string -s "Inter 10"

run_xfconf -c xfwm4 -p /general/theme --create -t string -s "WhiteSur-Dark-blue"
run_xfconf -c xfwm4 -p /general/title_font --create -t string -s "Inter Semi-Bold 10"
run_xfconf -c xfwm4 -p /general/button_layout --create -t string -s "CMH|"
run_xfconf -c xfwm4 -p /general/use_compositing --create -t bool -s true

# Matikan panel terlebih dahulu agar cache memori tidak menimpa posisi jam tengah
if [ -n "$DISPLAY" ]; then
    xfce4-panel -q 2>/dev/null || true
    sleep 1
fi

run_xfconf -c xfce4-panel -p /panels -r -R 2>/dev/null || true
run_xfconf -c xfce4-panel -p /plugins -r -R 2>/dev/null || true

run_xfconf -c xfce4-panel -p /panels --create -a -t int -s 1
run_xfconf -c xfce4-panel -p /panels/panel-1/position --create -t string -s "p=6;x=0;y=0"
run_xfconf -c xfce4-panel -p /panels/panel-1/position-locked --create -t bool -s true
run_xfconf -c xfce4-panel -p /panels/panel-1/size --create -t uint -s 28
run_xfconf -c xfce4-panel -p /panels/panel-1/length --create -t uint -s 100
run_xfconf -c xfce4-panel -p /panels/panel-1/plugin-ids --create -a \
    -t int -s 1 -t int -s 2 -t int -s 3 -t int -s 4 -t int -s 5 -t int -s 6 -t int -s 7

run_xfconf -c xfce4-panel -p /plugins/plugin-1 --create -t string -s "whiskermenu"
run_xfconf -c xfce4-panel -p /plugins/plugin-1/button-icon --create -t string -s "$APPLE_ICON"
run_xfconf -c xfce4-panel -p /plugins/plugin-1/button-title --create -t string -s "Applications"
run_xfconf -c xfce4-panel -p /plugins/plugin-1/show-button-title --create -t bool -s true
run_xfconf -c xfce4-panel -p /plugins/plugin-1/show-button-icon --create -t bool -s true

run_xfconf -c xfce4-panel -p /plugins/plugin-2 --create -t string -s "applicationsmenu"
run_xfconf -c xfce4-panel -p /plugins/plugin-2/button-title --create -t string -s "Tools"
run_xfconf -c xfce4-panel -p /plugins/plugin-2/show-button-title --create -t bool -s true
run_xfconf -c xfce4-panel -p /plugins/plugin-2/show-button-icon --create -t bool -s false
run_xfconf -c xfce4-panel -p /plugins/plugin-2/custom-menu --create -t bool -s true
run_xfconf -c xfce4-panel -p /plugins/plugin-2/custom-menu-file --create -t string -s "$HOME/.config/menus/macos-tools.menu"

run_xfconf -c xfce4-panel -p /plugins/plugin-3 --create -t string -s "genmon"
run_xfconf -c xfce4-panel -p /plugins/plugin-3/Command --create -t string -s "/usr/local/bin/tablet-battery.sh"
run_xfconf -c xfce4-panel -p /plugins/plugin-3/UseLabel --create -t bool -s false
run_xfconf -c xfce4-panel -p /plugins/plugin-3/UpdatePeriod --create -t int -s 15000

run_xfconf -c xfce4-panel -p /plugins/plugin-4 --create -t string -s "separator"
run_xfconf -c xfce4-panel -p /plugins/plugin-4/expand --create -t bool -s true
run_xfconf -c xfce4-panel -p /plugins/plugin-4/style --create -t uint -s 0

run_xfconf -c xfce4-panel -p /plugins/plugin-5 --create -t string -s "clock"
run_xfconf -c xfce4-panel -p /plugins/plugin-5/digital-layout --create -t uint -s 3
run_xfconf -c xfce4-panel -p /plugins/plugin-5/digital-time-format --create -t string -s "%A, %d %b  %H:%M"

run_xfconf -c xfce4-panel -p /plugins/plugin-6 --create -t string -s "separator"
run_xfconf -c xfce4-panel -p /plugins/plugin-6/expand --create -t bool -s true
run_xfconf -c xfce4-panel -p /plugins/plugin-6/style --create -t uint -s 0

run_xfconf -c xfce4-panel -p /plugins/plugin-7 --create -t string -s "systray"
run_xfconf -c xfce4-panel -p /plugins/plugin-7/square-icons --create -t bool -s true

if [ -s "$WALLPAPER_PATH" ]; then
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

# [7/7] Pasang perintah pintasan global 'update-macos' & sinkronkan akun adrian
echo "[7/7] Mendaftarkan perintah cepat 'update-macos'..."
if [ "$FORCE_FULL" = true ] || [ ! -x /usr/local/bin/update-macos ]; then
    cat << 'EOF' | $SUDO tee /usr/local/bin/update-macos >/dev/null
#!/usr/bin/env bash
set -e
REPO_URL="https://github.com/x3no0/mcos-xfce-fresh.git"
TARGET_DIR="$HOME/mcos-xfce-fresh"

echo "Mengambil pembaruan terbaru dari GitHub..."
if [ -d "$TARGET_DIR/.git" ]; then
    cd "$TARGET_DIR"
    git fetch origin
    git reset --hard origin/main
else
    rm -rf "$TARGET_DIR"
    git clone "$REPO_URL" "$TARGET_DIR"
    cd "$TARGET_DIR"
fi

chmod +x install.sh
bash ./install.sh "$@"
EOF
    $SUDO chmod +x /usr/local/bin/update-macos
fi

if [ "$(id -u)" -eq 0 ] && [ -n "$NEW_USER" ]; then
    if ! id -u "$NEW_USER" >/dev/null 2>&1; then
        useradd -m -s /bin/bash -G sudo "$NEW_USER"
        chfn -f "$NEW_USER_FULLNAME" "$NEW_USER" 2>/dev/null || true
        echo "Atur password untuk akun $NEW_USER:"
        passwd "$NEW_USER"
    fi

    mkdir -p "/home/$NEW_USER/.config" "/home/$NEW_USER/.local/share" "/home/$NEW_USER/Pictures"
    cp -rf "$HOME/.themes" "/home/$NEW_USER/"
    cp -rf "$HOME/.icons" "/home/$NEW_USER/"
    cp -rf "$HOME/.config/gtk-3.0" "/home/$NEW_USER/.config/"
    cp -rf "$HOME/.config/autostart" "/home/$NEW_USER/.config/"
    cp -rf "$HOME/.config/menus" "/home/$NEW_USER/.config/"
    cp -rf "$HOME/.config/xfce4" "/home/$NEW_USER/.config/" 2>/dev/null || true
    cp -rf "$HOME/.local/share/plank" "/home/$NEW_USER/.local/share/"
    cp -rf "$HOME/Pictures/Wallpapers" "/home/$NEW_USER/Pictures/"

    find "/home/$NEW_USER/.config/xfce4" -type f -exec sed -i "s|/root|/home/$NEW_USER|g" {} + 2>/dev/null || true
    chown -R "$NEW_USER:$NEW_USER" "/home/$NEW_USER"
fi

if [ -n "$DISPLAY" ]; then
    nohup xfce4-panel >/dev/null 2>&1 &
    pkill -x plank 2>/dev/null || true
    nohup plank >/dev/null 2>&1 &
fi

echo "=================================================="
echo "  SUKSES! Pembaruan diterapkan tanpa ulang awal.  "
echo "  Selanjutnya cukup ketik: update-macos           "
echo "=================================================="
