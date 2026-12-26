#!/bin/bash
# terminal.sh — Terminal text editors and terminal emulator setup

# ---------------------------------------------------------------------------
# Terminal text editors
# ---------------------------------------------------------------------------

terminal_text_editors_setup() {
    if [[ "$mode" == "1" ]]; then
        local editors=("${terminal_text_editors[@]}" "none")
        echo "Choose one or more terminal text editors (space-separated numbers, e.g. '1 3'):"
        for i in "${!editors[@]}"; do
            echo "$((i+1))) ${editors[i]}"
        done
        read -p "Enter numbers (1-${#editors[@]}): " -a choicesTE

        for choice in "${choicesTE[@]}"; do
            [[ "$choice" =~ ^[0-9]+$ ]] || { echo "Entrada inválida, pulando editores."; return; }
            if [[ "$choice" -eq "${#editors[@]}" ]]; then
                echo "Skipping text editors."
                return
            fi
        done

        for choice in "${choicesTE[@]}"; do
            local editor="${editors[$((choice-1))]}"
            if [[ -n "$editor" && "$editor" != "none" ]]; then
                echo "Installing $editor..."
                install_pacman "$editor"
            fi
        done
    else
        case $choiceTTE in
            1) install_pacman nano    ;;
            2) install_pacman vim     ;;
            3) install_pacman micro   ;;
            4) install_pacman neovim  ;;
        esac
    fi
}

# ---------------------------------------------------------------------------
# Terminal emulator
# ---------------------------------------------------------------------------

terminal_setup() {
    # Noctalia + Umbriel always gets terminal packages
    [[ "$choiceDE" == "3" ]] && choiceTPKG=1

    if [[ "$mode" == "1" ]]; then
        echo "Install terminal utilities? (dysk tealdeer btop fastfetch bat fd eza fzf zoxide ripgrep yazi wl-clipboard)"
        echo "1) Yes  2) No"
        read -p "Enter 1-2: " choiceTPKG
    fi

    if [[ "$choiceTPKG" == "1" ]]; then
        install_yay "${terminal_packages[@]}"
        tldr --update
    fi

    if [[ "$mode" == "1" ]]; then
        local terminals=("gnome-console" "ptyxis" "konsole" "alacritty" "ghostty" "kitty" "none")
        echo "Choose a terminal emulator:"
        for i in "${!terminals[@]}"; do
            echo "$((i+1))) ${terminals[i]}"
        done
        read -p "Enter 1-${#terminals[@]} [5 = ghostty]: " choiceTE
        choiceTE=${choiceTE:-5}
        if ! [[ "$choiceTE" =~ ^[1-9]$ ]] || [[ "$choiceTE" -gt "${#terminals[@]}" ]]; then
            echo "Invalid selection. Skipping terminal installation."
            choiceTE="${#terminals[@]}"
        fi
    fi

    local terminals=("gnome-console" "ptyxis" "konsole" "alacritty" "ghostty" "kitty" "none")
    terminal_choice="${terminals[$((choiceTE-1))]}"

    # o Umbriel não vem com terminal: sem um, não dá para usar a sessão
    [[ "$choiceDE" == "3" && "$terminal_choice" == "none" ]] && terminal_choice=ghostty

    if [[ "$terminal_choice" == "ghostty" ]] && ! _ghostty_supported; then
        echo "Este hardware pode não suportar o OpenGL exigido pelo Ghostty: usando kitty."
        terminal_choice=kitty
    fi

        case $terminal_choice in
            gnome-console|ptyxis|konsole|kitty)
                install_pacman "$terminal_choice"
                ;;
            alacritty)
                install_yay "$terminal_choice"
                ;;
            ghostty)
                if install_pacman ghostty; then
                    _ghostty_config
                else
                    echo "Ghostty falhou: instalando kitty."
                    terminal_choice=kitty
                    install_pacman kitty
                fi
                ;;
            none)
                echo "Skipping terminal emulator installation."
                ;;
        esac

    export terminal_choice
}

# Ghostty exige OpenGL 4.3: evita VMs e GPUs Intel antigas (Sandy/Ivy Bridge)
_ghostty_supported() {
    systemd-detect-virt -q && return 1
    ! lspci 2>/dev/null | grep -qE '2nd Generation Core|3rd Gen Core'
}

# Configuração pessoal do Ghostty. No Noctalia, a linha "theme" passa a ser "noctalia".
_ghostty_config() {
    local DIR="$HOME/.config/ghostty"
    mkdir -p "$DIR/themes"
    [[ -f "$DIR/config" || -f "$DIR/config.ghostty" ]] && return 0
    cat > "$DIR/config" << 'EOF'
theme = Adwaita Dark
font-size = 12
background-opacity = 0.7
font-family = CaskaydiaCove Nerd Font
window-height = 26
window-width = 86
EOF
}
