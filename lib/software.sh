#!/bin/bash
# software.sh — Wine, CachyOS, gaming, Zen kernel, extra packages & browser

# ---------------------------------------------------------------------------
# Wine
# ---------------------------------------------------------------------------

wine_setup() {
    if [[ "$mode" == "1" ]]; then
        echo "Install Wine and its dependencies?"
        echo "1) Yes  2) No"
        read -p "Enter 1-2: " choiceWI
    fi

    if [[ "$choiceWI" == "1" ]]; then
        install_yay "${wine_and_dependencies[@]}"
    else
        echo "Skipped Wine."
    fi
}


gaming_setup() {
    if [[ "$mode" == "1" ]]; then
        echo "Install gaming packages? (Steam, Proton, MangoHud...)"
        echo "1) Yes  2) No"
        read -p "Enter 1-2: " choiceGM
    fi

    if [[ "$choiceGM" == "1" ]]; then
        echo "vm.max_map_count = 2147483642" | sudo tee /etc/sysctl.d/80-gamecompatibility.conf
        install_yay "${gaming[@]}"
        echo "Gaming packages installed."
    else
        echo "Skipped gaming packages."
    fi
}

# ---------------------------------------------------------------------------
# Extra packages, fonts, browser
# ---------------------------------------------------------------------------

extra_setup() {
    echo "Installing fonts..."
    install_pacman "${font_packages[@]}"
    install_yay ttf-ms-fonts

    if [[ "$mode" == "1" ]]; then
        echo "Install extra packages? (editors, utilities, media apps, etc.)"
        echo "1) Yes  2) No"
        read -p "Enter 1-2: " choiceAUR
    fi

    if [[ "$choiceAUR" == "1" ]]; then
        install_yay "${extra[@]}"
        if [[ "$choiceDE" == "1" ]]; then
            install_yay "${gnome_extra[@]}"
            remove_yay gnome-software
        fi
    else
        echo "Skipped extra packages."
    fi

    libreoffice_setup

    # Presets não perguntam o navegador: no Noctalia + Umbriel instala o Firefox
    if [[ "$mode" != "1" && "$choiceDE" == "3" ]]; then
        install_pacman firefox
    fi

    if [[ "$mode" == "1" ]]; then
        local browsers=("firefox" "brave-bin" "zen-browser-bin" "vivaldi" "google-chrome" "floorp" "librewolf" "chromium" "firedragon" "waterfox-bin" "qutebrowser" "none")
        echo "Select a browser:"
        for i in "${!browsers[@]}"; do
            echo "$((i+1))) ${browsers[i]}"
        done
        read -p "Enter 1-${#browsers[@]}: " choiceBR
        local browser="none"
        if [[ "$choiceBR" =~ ^[0-9]+$ ]] && (( choiceBR >= 1 && choiceBR <= ${#browsers[@]} )); then
            browser="${browsers[choiceBR-1]}"
        fi
        if [[ -n "$browser" && "$browser" != "none" ]]; then
            install_yay "$browser"
            echo "$browser installed."
        else
            echo "Skipped browser installation."
        fi
    fi
}

# ---------------------------------------------------------------------------
# LibreOffice com cara de Microsoft Office
# ---------------------------------------------------------------------------

_lo_prop() { # caminho, propriedade, valor
    printf '<item oor:path="%s"><prop oor:name="%s" oor:op="fuse"><value>%s</value></prop></item>\n' "$@"
}

libreoffice_setup() {
    command -v libreoffice &>/dev/null || return 0
    install_yay "${libreoffice_extras[@]}"
    grep -qE '^(XKBLAYOUT="?br|KEYMAP=br)' /etc/vconsole.conf 2>/dev/null &&
        install_pacman libreoffice-still-pt-br

    local DIR="$HOME/.config/libreoffice/4/user"
    local FILE="$DIR/registrymodifications.xcu"
    # Não sobrescreve um perfil já usado
    [[ -f "$FILE" ]] && return 0
    mkdir -p "$DIR"

    # Noctalia: 0 = segue o sistema (escuro por padrão). Outros: 2 = escuro.
    local appearance=2 icons="colibre_dark"
    [[ "$choiceDE" == "3" ]] && { appearance=0; icons="colibre"; }

    local ui="/org.openoffice.Office.UI.ToolbarMode"
    local common="/org.openoffice.Office.Common"
    local factory="/org.openoffice.Setup/Office/Factories/org.openoffice.Setup:Factory"
    {
        echo '<?xml version="1.0" encoding="UTF-8"?>'
        echo '<oor:items xmlns:oor="http://openoffice.org/2001/registry" xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">'
        # Interface em abas (Ribbon)
        local app
        for app in Writer Calc Impress Draw; do
            _lo_prop "$ui" "Active$app" "notebookbar.ui"
            _lo_prop "$ui/Applications/org.openoffice.Office.UI.ToolbarMode:Application['$app']" Active "notebookbar.ui"
        done
        _lo_prop "$common/Appearance" ApplicationAppearance "$appearance"
        _lo_prop "$common/Misc" SymbolStyle "$icons"
        _lo_prop "$common/Misc" ShowTipOfTheDay false
        # Salvar em formatos da Microsoft, sem avisos
        _lo_prop "$common/Save/Document" WarnAlienFormat false
        _lo_prop "$factory['com.sun.star.text.TextDocument']" ooSetupFactoryDefaultFilter "MS Word 2007 XML"
        _lo_prop "$factory['com.sun.star.sheet.SpreadsheetDocument']" ooSetupFactoryDefaultFilter "Calc MS Excel 2007 XML"
        _lo_prop "$factory['com.sun.star.presentation.PresentationDocument']" ooSetupFactoryDefaultFilter "Impress MS PowerPoint 2007 XML"
        # Fontes compatíveis com Calibri
        local f
        for f in Standard Heading List Caption Index; do
            _lo_prop "/org.openoffice.Office.Writer/DefaultFont" "$f" "Carlito"
        done
        echo '</oor:items>'
    } > "$FILE"
}
