#!/bin/bash
# hyprland.sh — Launcher, screenshot stack, config generation

# ---------------------------------------------------------------------------
# Entry point
# ---------------------------------------------------------------------------

hyprland_setup() {
    [[ "$choiceDE" != "3" ]] && return

    _hyprland_choose_launcher
    _hyprland_install_launcher
    _hyprland_install_screenshot
    _hyprland_generate_conf
    sudo usermod -aG video "$USER"

    echo "Hyprland setup complete."
}

# ---------------------------------------------------------------------------
# Launcher
# ---------------------------------------------------------------------------

_hyprland_choose_launcher() {
    echo ""
    echo "Choose an application launcher for Hyprland:"
    echo "1) wofi         — lightweight, native wlroots launcher"
    echo "2) rofi-wayland — feature-rich, themeable  [default]"
    echo "3) walker       — modern, plugin-based (AUR, usa o elephant)"
    read -p "Enter 1-3 [2]: " choiceLAUNCHER
    choiceLAUNCHER=${choiceLAUNCHER:-2}
    export choiceLAUNCHER
}

_hyprland_install_launcher() {
    # hyprland_launchers is 0-indexed: wofi=0  rofi-wayland=1  walker-bin=2
    # choiceLAUNCHER is 1-indexed, so subtract 1
    local pkg="${hyprland_launchers[$((choiceLAUNCHER - 1))]}"

    # walker-bin lives in the AUR; everything else is in the official repos
    if [[ "$choiceLAUNCHER" == "3" ]]; then
        install_yay elephant-all "$pkg"
    else
        install_pacman "$pkg"
    fi
}

# ---------------------------------------------------------------------------
# Screenshot stack
# ---------------------------------------------------------------------------

_hyprland_install_screenshot() {
    echo "Installing screenshot stack..."
    install_yay "${hyprland_screenshot[@]}"
}

# ---------------------------------------------------------------------------
# Config generation — Lua (Hyprland >= 0.55; o .conf deixou de ser lido no 0.57)
# ---------------------------------------------------------------------------

_hyprland_generate_conf() {
    local HYPR_DIR="$HOME/.config/hypr"
    local CONF_DIR="$HYPR_DIR/conf"
    mkdir -p "$CONF_DIR"
    [[ -f "$HYPR_DIR/hyprland.lua" ]] && cp "$HYPR_DIR/hyprland.lua" "$HYPR_DIR/hyprland.lua.bak"
    echo "Generating Hyprland config files..."

    local TERM_BIN="${terminal_choice:-kitty}"
    [[ "$TERM_BIN" == "gnome-console" ]] && TERM_BIN="kgx"

    local MENU_CMD CLIP_CMD
    case ${choiceLAUNCHER:-2} in
        1) MENU_CMD="wofi --show drun"; CLIP_CMD="wofi --dmenu"   ;;
        3) MENU_CMD="walker";           CLIP_CMD="walker --dmenu" ;;
        *) MENU_CMD="rofi -show drun";  CLIP_CMD="rofi -dmenu"    ;;
    esac

    # Teclado: aproveita o que o archinstall configurou
    local XKBLAYOUT="" XKBVARIANT="" KEYMAP=""
    [[ -f /etc/vconsole.conf ]] && source /etc/vconsole.conf
    if [[ -z "$XKBLAYOUT" ]]; then
        [[ "$KEYMAP" == br* ]] && XKBLAYOUT="br" || XKBLAYOUT="us"
    fi

    cat > "$HYPR_DIR/hyprland.lua" << 'EOF'
-- Edite os arquivos dentro de conf/. Referência: https://wiki.hypr.land/
require("conf.autostart")
require("conf.env")
require("conf.look")
require("conf.input")
require("conf.keybinds")
require("conf.windowrules")
EOF

    {
        cat << 'EOF'
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("swaync")
    hl.exec_cmd("waybar")
    hl.exec_cmd("ibus-daemon -drx")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
EOF
        if [[ "${choiceLAUNCHER:-2}" == "3" ]]; then
            echo '    hl.exec_cmd("elephant")'
            echo '    hl.exec_cmd("walker --gapplication-service")'
        fi
        echo 'end)'
    } > "$CONF_DIR/autostart.lua"

    cat > "$CONF_DIR/env.lua" << 'EOF'
hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
EOF
    if [[ -n "${HAS_NVIDIA:-}" && "${IS_HYBRID:-false}" != "true" ]]; then
        cat >> "$CONF_DIR/env.lua" << 'EOF'
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
EOF
    fi

    cat > "$CONF_DIR/look.lua" << 'EOF'
hl.config({
    general = {
        gaps_in = 5, gaps_out = 10, border_size = 2,
        col = {
            active_border   = { colors = { "rgba(88c0d0ff)", "rgba(81a1c1ff)" }, angle = 45 },
            inactive_border = "rgba(4c566aaa)",
        },
        layout = "dwindle",
        resize_on_border = true,
    },
    decoration = {
        rounding = 10,
        blur   = { enabled = true, size = 6, passes = 3 },
        shadow = { enabled = true, range = 10, render_power = 2, color = 0xee1a1a1a },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    master  = { new_status = "master" },
    misc    = { force_default_wallpaper = 0, disable_hyprland_logo = true },
})

hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.animation({ leaf = "windows",    enabled = true, speed = 7,  bezier = "myBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7,  bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border",     enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "fade",       enabled = true, speed = 7,  bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6,  bezier = "default" })
EOF

    cat > "$CONF_DIR/input.lua" << EOF
hl.config({
    input = {
        kb_layout = "${XKBLAYOUT}",
        kb_variant = "${XKBVARIANT}",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = { natural_scroll = false, tap_to_click = true },
    },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
EOF

    {
        cat << EOF
local terminal    = "${TERM_BIN}"
local fileManager = "nautilus"
local menu        = "${MENU_CMD}"
local clipMenu    = "${CLIP_CMD}"
EOF
        cat << 'EOF'
local mod = "SUPER"
local function run(keys, cmd, opts) hl.bind(keys, hl.dsp.exec_cmd(cmd), opts) end

run(mod .. " + Return", terminal)
run(mod .. " + E", fileManager)
run(mod .. " + R", menu)
run(mod .. " + B", "xdg-open https://duckduckgo.com")

hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + M", hl.dsp.exit())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + J", hl.dsp.layout("togglesplit"))

local arrows = { left = { -20, 0 }, right = { 20, 0 }, up = { 0, -20 }, down = { 0, 20 } }
for dir, d in pairs(arrows) do
    hl.bind(mod .. " + " .. dir, hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
    hl.bind(mod .. " + CTRL + " .. dir, hl.dsp.window.resize({ x = d[1], y = d[2], relative = true }), { repeating = true })
end

for i = 1, 9 do
    hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

run("Print", "grim - | wl-copy")
run(mod .. " + Print", 'grim -g "$(slurp)" - | wl-copy')

run(mod .. " + C", "cliphist list | " .. clipMenu .. " | cliphist decode | wl-copy")
run(mod .. " + SHIFT + C", "hyprpicker -a")
run(mod .. " + N", "swaync-client -t")
run(mod .. " + SHIFT + N", "swaync-client -C")
run(mod .. " + L", "hyprlock")

local held, locked = { locked = true, repeating = true }, { locked = true }
run("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", held)
run("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", held)
run("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", locked)
run("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", locked)
run("XF86AudioPlay", "playerctl play-pause", locked)
run("XF86AudioPrev", "playerctl previous", locked)
run("XF86AudioNext", "playerctl next", locked)
run("XF86MonBrightnessUp", "brightnessctl set 5%+", held)
run("XF86MonBrightnessDown", "brightnessctl set 5%-", held)
EOF
    } > "$CONF_DIR/keybinds.lua"

    cat > "$CONF_DIR/windowrules.lua" << 'EOF'
hl.window_rule({ name = "no-maximize", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({ name = "float-pavu", match = { class = "^(org.pulseaudio.pavucontrol|pavucontrol)$" }, float = true })
hl.window_rule({ name = "float-nm", match = { class = "^(nm-connection-editor)$" }, float = true })
hl.window_rule({ name = "pip", match = { title = "^(Picture-in-Picture)$" }, float = true, pin = true })
EOF

    # o hyprlock precisa de um config próprio (este continua no formato .conf)
    [[ -f "$HYPR_DIR/hyprlock.conf" ]] || cat > "$HYPR_DIR/hyprlock.conf" << 'EOF'
background {
    color = rgb(2e3440)
}
input-field {
    size = 300, 50
    position = 0, 0
    halign = center
    valign = center
}
EOF

    echo "Hyprland config written to $HYPR_DIR"
}
