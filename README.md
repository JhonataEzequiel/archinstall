# ArchInstall-auxiliar Project

## Required Packages and Steps
- you are in a tty environment (at least)
- btrfs partioned disk (UEFI)
- git

## Installation Instructions
To run the installation execute the following command:
```
git clone https://github.com/JhonataEzequiel/archinstall.git
cd archinstall
chmod +x install.sh
./install.sh
```

## Noctalia + Umbriel
Choosing this option installs the [Noctalia](https://docs.noctalia.dev/noctalia/) shell on the [Umbriel](https://docs.noctalia.dev/umbriel/) compositor, and writes `Tutorial Noctalia.md` to your home folder (in Portuguese for a `br` keyboard, in English otherwise).

It comes with theme templates enabled for GTK, Qt/KDE and Flatpak apps, KDE applications and services (KWallet, Gwenview, Okular, Kate, Ark), Luciole as file manager, mpv, VLC and Ghostty.

## Customization
You can change the settings for some packages by altering the dotfiles. Example:
To change the ascii art for fastfetch, change it in the "fastfetch/logo.txt" file