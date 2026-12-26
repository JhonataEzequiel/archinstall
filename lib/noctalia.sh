#!/bin/bash
# noctalia.sh — Noctalia (shell) + Umbriel (compositor): configuração e tutorial

# ---------------------------------------------------------------------------
# Entry point
# ---------------------------------------------------------------------------

noctalia_setup() {
    [[ "$choiceDE" != "3" ]] && return

    _noctalia_detect_keyboard
    _umbriel_generate_conf
    _noctalia_generate_conf
    _noctalia_theming
    _noctalia_kde_services
    _noctalia_default_apps
    _noctalia_flatpak_theming
    sudo usermod -aG video "$USER"
    sudo systemctl enable power-profiles-daemon.service
    _noctalia_write_tutorial

    echo "Noctalia + Umbriel setup complete."
}

# ---------------------------------------------------------------------------
# Teclado: aproveita o que o archinstall configurou
# ---------------------------------------------------------------------------

_noctalia_detect_keyboard() {
    local XKBLAYOUT="" XKBVARIANT="" KEYMAP=""
    local vconsole="${VCONSOLE_CONF:-/etc/vconsole.conf}"
    [[ -f "$vconsole" ]] && source "$vconsole"
    if [[ -z "$XKBLAYOUT" ]]; then
        [[ "$KEYMAP" == br* ]] && XKBLAYOUT="br" || XKBLAYOUT="us"
    fi
    KB_LAYOUT="$XKBLAYOUT"
    KB_VARIANT="$XKBVARIANT"
}

# ---------------------------------------------------------------------------
# Umbriel
# ---------------------------------------------------------------------------

_umbriel_generate_conf() {
    local DIR="$HOME/.config/umbriel"
    [[ -d "$DIR" ]] && cp -r "$DIR" "$DIR.bak.$(date +%s)"
    mkdir -p "$DIR"
    echo "Generating Umbriel config files..."

    local TERM_BIN="${terminal_choice:-ghostty}"
    [[ "$TERM_BIN" == "gnome-console" ]] && TERM_BIN="kgx"

    # noctalia.toml é criado pelo próprio Noctalia (template de cores);
    # enquanto não existir, o Umbriel apenas o ignora.
    cat > "$DIR/config.toml" << 'EOF'
# Edite os arquivos incluídos abaixo. Referência: https://docs.noctalia.dev/umbriel/
# Para conferir erros: umbriel config validate
[include]
files = [
  "general.toml",
  "appearance.toml",
  "input.toml",
  "layout.toml",
  "keybinds.toml",
  "rules.toml",
]

[include.optional]
files = ["noctalia.toml"]
EOF

    cat > "$DIR/general.toml" << 'EOF'
[general]
autostart = ["/usr/lib/pam_kwallet_init", "noctalia", "ibus-daemon -drx"]
# Mude para false para não ver a lista de atalhos ao entrar (Super+F1 abre quando quiser)
show_cheatsheet = true

[environment]
XCURSOR_SIZE = "24"
XCURSOR_THEME = "breeze_cursors"
QT_QPA_PLATFORM = "wayland;xcb"
# Qt5/Qt6 e apps KDE leem as cores do kdeglobals, escrito pelo Noctalia
QT_QPA_PLATFORMTHEME = "kde"
XDG_MENU_PREFIX = "arch-"
SSH_ASKPASS = "/usr/bin/ksshaskpass"
GTK_USE_PORTAL = "1"
# LibreOffice com interface KDE, seguindo as cores do Noctalia
SAL_USE_VCLPLUGIN = "kf6"
EOF
    if [[ -n "${HAS_NVIDIA:-}" && "${IS_HYBRID:-false}" != "true" ]]; then
        cat >> "$DIR/general.toml" << 'EOF'
LIBVA_DRIVER_NAME = "nvidia"
__GLX_VENDOR_LIBRARY_NAME = "nvidia"
EOF
    fi

    cat > "$DIR/appearance.toml" << 'EOF'
[appearance]
prefer_no_csd = true
border_width = 2
corner_radius = 10

[appearance.blur]
enabled = true
passes = 2
radius = 3

# Barra de título desligada; a regra em rules.toml a liga no layout stacking
[appearance.title_bar]
mode = "off"
EOF

    cat > "$DIR/input.toml" << EOF
[input.keyboard]
layout = "${KB_LAYOUT}"
variant = "${KB_VARIANT}"
numlock_toggle = true

[input.touchpad]
tap = true
natural_scroll = false
EOF

    cat > "$DIR/layout.toml" << 'EOF'
[layout]
# Layout padrão de todos os workspaces: "scrolling", "dwindle", "master" ou "stacking"
mode = "scrolling"
gap = 8
extent_presets = [0.333, 0.5, 0.667]

[layout.scrolling]
default_extent_fraction = 0.5

# Layout fixo por workspace (index = posição do workspace). Tire os "#":
# [[workspace]]
# index = 2
# layout.mode = "dwindle"
#
# [[workspace]]
# index = 3
# layout.mode = "master"
EOF

    {
        cat << EOF
# Mod = tecla Super (Windows). Definir [keybinds] substitui TODOS os atalhos padrão.
[keybinds]
"Mod+Return" = { action = "spawn ${TERM_BIN}", repeat = false }
EOF
        cat << 'EOF'
"Mod+E" = { action = "spawn luciole", repeat = false }
"Mod+B" = { action = "spawn xdg-open https://duckduckgo.com", repeat = false }

# Noctalia
"Mod" = "spawn noctalia msg panel-toggle launcher"
"Mod+S" = "spawn noctalia msg panel-toggle control-center"
"Mod+I" = "spawn noctalia msg settings-toggle"
"Mod+V" = "spawn noctalia msg panel-toggle clipboard"
"Mod+N" = "spawn noctalia msg panel-toggle control-center notifications"
"Mod+Shift+W" = "spawn noctalia msg panel-toggle wallpaper"
"Mod+Ctrl+W" = "spawn noctalia msg wallpaper-random"
"Mod+Ctrl+D" = "spawn noctalia msg theme-mode-toggle"
"Mod+Ctrl+L" = { action = "spawn noctalia msg session lock", repeat = false }
"Mod+Escape" = "spawn noctalia msg panel-toggle session"
"Print" = "spawn noctalia msg screenshot-fullscreen"
"Mod+Print" = "spawn noctalia msg screenshot-region --annotate"
"Mod+Shift+C" = "spawn noctalia msg color-pick"
"Alt+Tab" = "spawn noctalia msg window-switcher hold"
"Alt+Shift+Tab" = "spawn noctalia msg window-switcher hold reverse"

# Sessão e ajuda
"Mod+F1" = "cheatsheet-toggle"
"Mod+Ctrl+Escape" = "session-quit"
"Mod+Shift+Escape" = { action = "shortcuts-inhibit-toggle", allow_when_inhibited = true, repeat = false }

# Teclas de mídia, volume e brilho
"XF86AudioRaiseVolume" = { action = "spawn noctalia msg volume-up", allow_when_locked = true }
"XF86AudioLowerVolume" = { action = "spawn noctalia msg volume-down", allow_when_locked = true }
"XF86AudioMute" = { action = "spawn noctalia msg volume-mute", allow_when_locked = true, repeat = false }
"XF86AudioMicMute" = { action = "spawn wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", allow_when_locked = true, repeat = false }
"XF86AudioPlay" = { action = "spawn noctalia msg media toggle", allow_when_locked = true, repeat = false }
"XF86AudioNext" = { action = "spawn noctalia msg media next", allow_when_locked = true }
"XF86AudioPrev" = { action = "spawn noctalia msg media previous", allow_when_locked = true }
"XF86MonBrightnessUp" = { action = "spawn noctalia msg brightness-up", allow_when_locked = true }
"XF86MonBrightnessDown" = { action = "spawn noctalia msg brightness-down", allow_when_locked = true }

# Foco e movimento
"Mod+Left" = "window-focus-left"
"Mod+Down" = "window-focus-down"
"Mod+Up" = "window-focus-up"
"Mod+Right" = "window-focus-right"
"Mod+H" = "window-focus-left"
"Mod+J" = "window-focus-down"
"Mod+K" = "window-focus-up"
"Mod+L" = "window-focus-right"
"Mod+Shift+Left" = "column-move-left"
"Mod+Shift+Down" = "window-move-down"
"Mod+Shift+Up" = "window-move-up"
"Mod+Shift+Right" = "column-move-right"
"Mod+WheelUp" = "window-focus-left"
"Mod+WheelDown" = "window-focus-right"

# Janelas
"Mod+Q" = { action = "window-close", repeat = false }
"Mod+T" = { action = "window-toggle-floating", repeat = false }
"Mod+Shift+T" = { action = "window-focus-switch-floating", repeat = false }
"Mod+P" = { action = "window-toggle-pinned", repeat = false }
"Mod+M" = { action = "window-toggle-maximize-to-edges", repeat = false }
"Mod+F" = { action = "window-toggle-fullscreen", repeat = false }
"Mod+Ctrl+F" = { action = "window-toggle-maximize", repeat = false }
"Mod+R" = "window-cycle-primary-extent"
"Mod+Shift+R" = "window-cycle-primary-extent-back"
"Mod+Minus" = "window-modify-primary-extent -0.02"
"Mod+Equal" = "window-modify-primary-extent +0.02"
"Mod+Ctrl+Minus" = "window-modify-secondary-extent -0.02"
"Mod+Ctrl+Equal" = "window-modify-secondary-extent +0.02"
"Mod+Comma" = "window-consume-left"
"Mod+Period" = "window-consume-right"
"Mod+W" = { action = "column-toggle-tabbed", repeat = false }
"Mod+Alt+Right" = "column-focus-tab-next"
"Mod+Alt+Left" = "column-focus-tab-previous"

# Layouts (valem para o workspace atual)
"Mod+Alt+1" = "workspace-set-layout scrolling"
"Mod+Alt+2" = "workspace-set-layout dwindle"
"Mod+Alt+3" = "workspace-set-layout master"
"Mod+Alt+4" = "workspace-set-layout stacking"
"Mod+Y" = { action = "workspace-set-layout toggle", repeat = false }
"Mod+Alt+T" = "layout-toggle-split"
"Mod+Alt+Equal" = "layout-master-count-increase"
"Mod+Alt+Minus" = "layout-master-count-decrease"

# Zoom e visão geral
"Mod+Ctrl+WheelUp" = "zoom-in"
"Mod+Ctrl+WheelDown" = "zoom-out"
"Mod+O" = { action = "overview-toggle", repeat = false }

# Workspaces
"Mod+Page_Down" = "workspace-next"
"Mod+Page_Up" = "workspace-previous"
"Mod+Shift+Page_Down" = "window-move-to-workspace-next"
"Mod+Shift+Page_Up" = "window-move-to-workspace-previous"
EOF
        local i
        for i in {1..9}; do
            echo "\"Mod+$i\" = \"workspace-switch --index $i\""
            echo "\"Mod+Shift+$i\" = \"window-move-to-workspace --index $i\""
        done
        cat << 'EOF'

# Scratchpad (workspace "escondido")
"Mod+Space" = "scratchpad-toggle"
"Mod+Shift+Space" = { action = "window-move-to-scratchpad", repeat = false }
"Mod+Ctrl+Space" = { action = "window-restore-from-scratchpad", repeat = false }
"Mod+Tab" = "scratchpad-focus-next"
EOF
    } > "$DIR/keybinds.toml"

    cat > "$DIR/rules.toml" << 'EOF'
[[window_rule]]
blur = true

[[window_rule]]
match.layout = "stacking"
title_bar = "on"

[[window_rule]]
match.app_id = "^dev.noctalia.Noctalia$"
default_floating = true
default_floating_size_px = { width = 1020, height = 900 }

[[window_rule]]
match.app_id = "^dev.noctalia.UmbrielSharePicker$"
default_floating = true
default_floating_size_px = { width = 800, height = 600 }

[[window_rule]]
match.app_id = "^(org.pulseaudio.pavucontrol|pavucontrol|nm-connection-editor)$"
default_floating = true

[[window_rule]]
match.title = "^(Picture-in-Picture|Picture in picture)$"
default_floating = true
default_pinned = true

# Desfoque nas superfícies do Noctalia
[[layer_rule]]
match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$"
blur = true
blur_ignore_alpha = 0.6
EOF

    echo "Umbriel config written to $DIR"
}

# ---------------------------------------------------------------------------
# Noctalia
# ---------------------------------------------------------------------------

_noctalia_generate_conf() {
    local DIR="$HOME/.config/noctalia"
    mkdir -p "$DIR" "$HOME/Pictures/Wallpapers"

    # Não sobrescreve um config existente. O que for mudado pela interface
    # fica em ~/.local/state/noctalia/settings.toml e tem prioridade.
    if [[ ! -f "$DIR/config.toml" ]]; then
        cat > "$DIR/config.toml" << 'EOF'
[shell]
polkit_agent = true

[wallpaper]
directory = "~/Pictures/Wallpapers"
EOF
    fi

    # Só acrescenta o que ainda não existe, para não duplicar tabelas TOML
    if ! grep -qE '^\[theme' "$DIR/config.toml"; then
        cat >> "$DIR/config.toml" << 'EOF'

[theme]
mode = "dark"

[theme.templates]
enable_builtin_templates = true
builtin_ids = ["gtk3", "gtk4", "kcolorscheme", "ghostty", "kitty", "umbriel", "luciole", "btop"]
enable_community_templates = true
community_ids = ["yazi"]
EOF
    fi
    if ! grep -qE '^\[hooks' "$DIR/config.toml"; then
        cat >> "$DIR/config.toml" << 'EOF'

[hooks]
# Ícones dos apps GTK acompanham o modo claro/escuro
theme_mode_changed = 'if [ "$NOCTALIA_THEME_MODE" = light ]; then i=breeze; else i=breeze-dark; fi; gsettings set org.gnome.desktop.interface icon-theme "$i"'
EOF
    fi
}

# ---------------------------------------------------------------------------
# Tema de GTK, Qt/KDE e Luciole
# ---------------------------------------------------------------------------

_noctalia_theming() {
    local CFG="$HOME/.config" v
    mkdir -p "$CFG"/{gtk-3.0,gtk-4.0,luciole,btop/themes,ghostty/themes,kitty/themes,yazi} \
        "$HOME/.local/share/color-schemes"

    for v in 3.0 4.0; do
        [[ -f "$CFG/gtk-$v/settings.ini" ]] && continue
        cat > "$CFG/gtk-$v/settings.ini" << 'EOF'
[Settings]
gtk-theme-name=adw-gtk3-dark
gtk-icon-theme-name=breeze-dark
gtk-cursor-theme-name=breeze_cursors
gtk-cursor-theme-size=24
EOF
    done

    # Estamos no TTY: dbus-run-session permite gravar no dconf
    local k
    for k in "gtk-theme adw-gtk3-dark" "icon-theme breeze-dark" \
             "cursor-theme breeze_cursors" "color-scheme prefer-dark"; do
        dbus-run-session gsettings set org.gnome.desktop.interface $k 2>/dev/null || true
    done

    # O Noctalia mescla as cores neste arquivo, preservando o resto
    if [[ ! -f "$CFG/kdeglobals" ]]; then
        local term="${terminal_choice:-ghostty}" service="com.mitchellh.ghostty.desktop"
        [[ "$term" != "ghostty" ]] && service="$term.desktop"
        cat > "$CFG/kdeglobals" << EOF
[General]
TerminalApplication=$term
TerminalService=$service

[Icons]
Theme=breeze-dark

[KDE]
widgetStyle=breeze
EOF
    fi

    # Terminal usado pelo Luciole ("abrir terminal aqui")
    install_yay xdg-terminal-exec
    case "${terminal_choice:-ghostty}" in
        ghostty) echo "com.mitchellh.ghostty.desktop" > "$CFG/xdg-terminals.list" ;;
        kitty)   echo "kitty.desktop" > "$CFG/xdg-terminals.list" ;;
    esac
}

# ---------------------------------------------------------------------------
# Serviços KDE: KWallet como chaveiro e portais
# ---------------------------------------------------------------------------

_noctalia_kde_services() {
    # Quem pedir org.freedesktop.secrets (libsecret) inicia o KWallet.
    # O desbloqueio no login é feito pelo kwallet-pam, já previsto no PAM do ly.
    local DBUS_DIR="$HOME/.local/share/dbus-1/services"
    mkdir -p "$DBUS_DIR" "$HOME/.config/xdg-desktop-portal"
    cat > "$DBUS_DIR/org.freedesktop.secrets.service" << 'EOF'
[D-BUS Service]
Name=org.freedesktop.secrets
Exec=/usr/bin/ksecretd
EOF

    # "Settings=gtk": o Noctalia publica claro/escuro via gsettings
    cat > "$HOME/.config/xdg-desktop-portal/umbriel-portals.conf" << 'EOF'
[preferred]
default=umbriel;kde;gtk
org.freedesktop.impl.portal.FileChooser=luciole;kde
org.freedesktop.impl.portal.Secret=kwallet
org.freedesktop.impl.portal.Settings=gtk
EOF
}

# ---------------------------------------------------------------------------
# Aplicativos padrão
# ---------------------------------------------------------------------------

_noctalia_default_apps() {
    local FILE="$HOME/.config/mimeapps.list" m
    [[ -f "$FILE" ]] && cp "$FILE" "$FILE.bak"
    {
        echo "[Default Applications]"
        echo "inode/directory=dev.noctalia.luciole.desktop"
        for m in jpeg png gif webp bmp tiff svg+xml avif heif jxl; do
            echo "image/$m=org.kde.gwenview.desktop"
        done
        for m in mp4 x-matroska webm quicktime x-msvideo mpeg x-flv ogg; do
            echo "video/$m=mpv.desktop"
        done
        for m in mpeg mp4 flac ogg x-wav aac x-opus+ogg; do
            echo "audio/$m=vlc.desktop"
        done
        for m in pdf epub+zip vnd.comicbook+zip vnd.djvu; do
            echo "application/$m=org.kde.okular.desktop"
        done
        echo "image/vnd.djvu=org.kde.okular.desktop"
        for m in plain markdown x-csrc x-python; do
            echo "text/$m=org.kde.kate.desktop"
        done
        echo "application/x-shellscript=org.kde.kate.desktop"
        for m in zip x-tar x-compressed-tar x-xz-compressed-tar x-zstd-compressed-tar x-7z-compressed vnd.rar; do
            echo "application/$m=org.kde.ark.desktop"
        done
    } > "$FILE"
}

# ---------------------------------------------------------------------------
# Flatpak: tema GTK/Qt dentro do sandbox
# ---------------------------------------------------------------------------

_noctalia_flatpak_theming() {
    command -v flatpak &>/dev/null || return 0
    sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    sudo flatpak install -y --noninteractive flathub \
        org.gtk.Gtk3theme.adw-gtk3 org.gtk.Gtk3theme.adw-gtk3-dark ||
        echo "AVISO: não foi possível instalar o tema adw-gtk3 no Flatpak."
    flatpak override --user \
        --filesystem=xdg-config/gtk-3.0:ro \
        --filesystem=xdg-config/gtk-4.0:ro \
        --filesystem=xdg-config/kdeglobals:ro \
        --filesystem=xdg-data/color-schemes:ro \
        --env=QT_QPA_PLATFORMTHEME=kde
}

# ---------------------------------------------------------------------------
# Tutorial na home — português se o teclado for br, senão inglês
# ---------------------------------------------------------------------------

_noctalia_write_tutorial() {
    local lang="en"
    [[ ",${KB_LAYOUT}," == *",br,"* ]] && lang="pt"

    local target="$HOME/Tutorial Noctalia.md"
    [[ -f "$target" ]] && cp "$target" "$target.bak"
    if cp "tutorials/noctalia.${lang}.md" "$target"; then
        echo "Tutorial criado em: $target"
    else
        echo "AVISO: não foi possível criar o tutorial."
    fi
}
