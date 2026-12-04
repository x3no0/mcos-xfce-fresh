#!/bin/bash
set -e

echo "[1/4] Mengaktifkan compositor & panel atas transparan..."
xfconf-query -c xfwm4 -p /general/use_compositing --create -t bool -s true
xfconf-query -c xfce4-panel -p /panels/panel-1/background-style --create -t uint -s 1
xfconf-query -c xfce4-panel -p /panels/panel-1/background-rgba --create \
    -t double -s 0.0 -t double -s 0.0 -t double -s 0.0 -t double -s 0.0

mkdir -p "$HOME/.config/gtk-3.0"
touch "$HOME/.config/gtk-3.0/gtk.css"
if ! grep -q "MACOS_TOP_PANEL" "$HOME/.config/gtk-3.0/gtk.css"; then
    cat << 'EOF' >> "$HOME/.config/gtk-3.0/gtk.css"

/* MACOS_TOP_PANEL */
.xfce4-panel {
    background-color: transparent;
    color: #ffffff;
    text-shadow: 0 1px 2px rgba(0, 0, 0, 0.65);
}
.xfce4-panel button, .xfce4-panel label {
    color: #ffffff;
}
EOF
fi

mkdir -p "$HOME/.config/xfce4/scripts"
cat << 'EOF' > "$HOME/.config/xfce4/scripts/mac-menubar.sh"
#!/bin/bash
echo "<txt><span foreground='#FFFFFF'><b>Finder</b>    File    Edit    View    Go    Window    Help</span></txt>"
echo "<click>thunar</click>"
echo "<tool>Buka File Manager (Finder)</tool>"
EOF
chmod +x "$HOME/.config/xfce4/scripts/mac-menubar.sh"

for f in "$HOME"/.config/xfce4/panel/clock-*.rc; do
    [ -f "$f" ] && sed -i 's|^DigitalFormat=.*|DigitalFormat=%a %d %b %l:%M %p|' "$f"
done

echo "[2/4] Menyiapkan wallpaper senja Golden Gate..."
mkdir -p "$HOME/Pictures"
WALL="$HOME/Pictures/golden-gate-sunset.jpg"
curl -fsSL --max-time 15 -A "Mozilla/5.0" \
    "https://upload.wikimedia.org/wikipedia/commons/thumb/0/0c/GoldenGateBridge-001.jpg/1920px-GoldenGateBridge-001.jpg" \
    -o "$WALL" || true

if [ ! -s "$WALL" ] || [ "$(stat -c%s "$WALL" 2>/dev/null || echo 0)" -lt 50000 ]; then
    python3 -c "
from PIL import Image, ImageDraw
img = Image.new('RGB', (1920, 1200))
draw = ImageDraw.Draw(img)
for y in range(1200):
    r = int(95 + (145 * y / 1200))
    g = int(125 + (35 * y / 1200))
    b = int(170 - (65 * y / 1200))
    draw.line([(0, y), (1920, y)], fill=(r, g, b))
img.save('$WALL', quality=92)
"
fi

PROPS=$(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep "last-image" || true)
if [ -n "$PROPS" ]; then
    for prop in $PROPS; do
        xfconf-query -c xfce4-desktop -p "$prop" -s "$WALL"
    done
else
    xfconf-query -c xfce4-desktop -p /backdrop/screen0/monitor0/workspace0/last-image --create -t string -s "$WALL"
fi

echo "[3/4] Membuat 3 widget desktop kiri atas (Kalender, Cuaca, Photos)..."
mkdir -p "$HOME/.config/conky" "$HOME/.config/autostart"

cat << 'EOF' > "$HOME/.config/conky/widgets.lua"
require 'cairo'

function rounded_rect(cr, x, y, w, h, r)
    cairo_new_sub_path(cr)
    cairo_arc(cr, x + w - r, y + r, r, -math.pi / 2, 0)
    cairo_arc(cr, x + w - r, y + h - r, r, 0, math.pi / 2)
    cairo_arc(cr, x + r, y + h - r, r, math.pi / 2, math.pi)
    cairo_arc(cr, x + r, y + r, r, math.pi, 3 * math.pi / 2)
    cairo_close_path(cr)
end

function draw_text(cr, text, x, y, size, bold, r, g, b, a)
    cairo_select_font_face(cr, "Sans", CAIRO_FONT_SLANT_NORMAL, bold and CAIRO_FONT_WEIGHT_BOLD or CAIRO_FONT_WEIGHT_NORMAL)
    cairo_set_font_size(cr, size)
    cairo_set_source_rgba(cr, r, g, b, a or 1.0)
    cairo_move_to(cr, x, y)
    cairo_show_text(cr, text)
end

function get_weather()
    local cache = "/tmp/conky_weather.txt"
    local f = io.open(cache, "r")
    local content = f and f:read("*a") or ""
    if f then f:close() end
    if content == "" then
        os.execute("curl -fsSL --max-time 3 'https://wttr.in/Jakarta?format=%t|%C' > /tmp/conky_weather.txt 2>/dev/null &")
        return "29°", "Partly Cloudy", "H:32° L:25°"
    end
    local temp, cond = content:match("([^|]+)|([^\n]+)")
    temp = (temp or "29°"):gsub("%+", ""):gsub("%s+", "")
    cond = (cond or "Partly Cloudy"):gsub("^%s+", ""):gsub("%s+$", "")
    return temp, cond, "H:32° L:25°"
end

function conky_draw_widgets()
    if conky_window == nil then return end
    local cs = cairo_xlib_surface_create(conky_window.display, conky_window.drawable, conky_window.visual, conky_window.width, conky_window.height)
    local cr = cairo_create(cs)

    rounded_rect(cr, 10, 10, 175, 175, 22)
    cairo_set_source_rgba(cr, 0.98, 0.98, 0.99, 0.96)
    cairo_fill(cr)

    local month_name = string.upper(os.date("%B"))
    draw_text(cr, month_name, 24, 34, 11, true, 0.90, 0.32, 0.22, 1.0)

    local days = {"M", "T", "W", "T", "F", "S", "S"}
    for i, d in ipairs(days) do
        local col_r = (i >= 6) and 0.55 or 0.20
        draw_text(cr, d, 24 + (i - 1) * 22, 52, 10, true, col_r, col_r, col_r, 1.0)
    end

    local now = os.date("*t")
    local first_wday = os.date("*t", os.time{year=now.year, month=now.month, day=1}).wday
    local offset = (first_wday == 1) and 6 or (first_wday - 2)
    local days_in_month = os.date("*t", os.time{year=now.year, month=now.month + 1, day=0}).day

    local row, col = 0, offset
    for day = 1, days_in_month do
        local cx = 24 + col * 22
        local cy = 72 + row * 21
        if day == now.day then
            cairo_arc(cr, cx + 5, cy - 4, 9, 0, 2 * math.pi)
            cairo_set_source_rgba(cr, 0.92, 0.34, 0.23, 1.0)
            cairo_fill(cr)
            draw_text(cr, tostring(day), (day < 10) and (cx + 2) or (cx - 1), cy, 10, true, 1, 1, 1, 1)
        else
            local c = (col >= 5) and 0.55 or 0.18
            draw_text(cr, tostring(day), (day < 10) and (cx + 2) or (cx - 1), cy, 10, false, c, c, c, 1)
        end
        col = col + 1
        if col > 6 then col = 0; row = row + 1 end
    end

    local pat = cairo_pattern_create_linear(198, 10, 198, 185)
    cairo_pattern_add_color_stop_rgba(pat, 0, 0.16, 0.36, 0.58, 0.95)
    cairo_pattern_add_color_stop_rgba(pat, 1, 0.34, 0.56, 0.78, 0.95)
    rounded_rect(cr, 198, 10, 175, 175, 22)
    cairo_set_source(cr, pat)
    cairo_fill(cr)
    cairo_pattern_destroy(pat)

    local temp, cond, hilo = get_weather()
    draw_text(cr, "Jakarta", 214, 35, 13, true, 1, 1, 1, 1)
    draw_text(cr, temp, 212, 78, 36, false, 1, 1, 1, 1)
    cairo_arc(cr, 220, 126, 6, 0, 2 * math.pi)
    cairo_set_source_rgba(cr, 1.0, 0.82, 0.15, 1.0)
    cairo_fill(cr)
    draw_text(cr, cond, 214, 150, 11, true, 1, 1, 1, 0.95)
    draw_text(cr, hilo, 214, 167, 11, false, 1, 1, 1, 0.90)

    rounded_rect(cr, 10, 198, 363, 170, 22)
    cairo_set_source_rgba(cr, 0.98, 0.98, 0.99, 0.96)
    cairo_fill(cr)

    local petals = {
        {0, -14, 0.96, 0.52, 0.18}, {10, -10, 0.98, 0.78, 0.16},
        {14, 0, 0.42, 0.78, 0.32},  {10, 10, 0.20, 0.70, 0.62},
        {0, 14, 0.22, 0.52, 0.92},  {-10, 10, 0.48, 0.36, 0.84},
        {-14, 0, 0.86, 0.28, 0.58}, {-10, -10, 0.92, 0.26, 0.28}
    }
    for _, p in ipairs(petals) do
        cairo_arc(cr, 191 + p[1], 262 + p[2], 7, 0, 2 * math.pi)
        cairo_set_source_rgba(cr, p[3], p[4], p[5], 0.90)
        cairo_fill(cr)
    end
    draw_text(cr, "Photos will appear here when they are", 84, 314, 11, false, 0.35, 0.35, 0.38, 1)
    draw_text(cr, "finished processing", 138, 330, 11, false, 0.35, 0.35, 0.38, 1)

    cairo_destroy(cr)
    cairo_surface_destroy(cs)
end
EOF

cat << EOF > "$HOME/.config/conky/conky.conf"
conky.config = {
    alignment = 'top_left',
    gap_x = 12,
    gap_y = 38,
    minimum_width = 385,
    minimum_height = 380,
    own_window = true,
    own_window_class = 'Conky',
    own_window_type = 'desktop',
    own_window_transparent = true,
    own_window_argb_visual = true,
    own_window_argb_value = 0,
    own_window_hints = 'undecorated,below,sticky,skip_taskbar,skip_pager',
    double_buffer = true,
    update_interval = 10,
    lua_load = '$HOME/.config/conky/widgets.lua',
    lua_draw_hook_pre = 'draw_widgets',
};
conky.text = [[]];
EOF

cat << EOF > "$HOME/.config/autostart/conky-widgets.desktop"
[Desktop Entry]
Type=Application
Name=Desktop Widgets
Exec=conky -c $HOME/.config/conky/conky.conf
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
EOF

echo "[4/4] Memuat ulang desktop, panel, dan widget..."
xfdesktop --reload >/dev/null 2>&1 || true
xfce4-panel -r >/dev/null 2>&1 || true
pkill -x conky 2>/dev/null || true
nohup conky -c "$HOME/.config/conky/conky.conf" >/dev/null 2>&1 &

echo "Selesai tanpa galat!"
