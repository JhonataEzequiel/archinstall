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

## Customization
You can change the settings for some packages by altering the dotfiles. Example:
To change the ascii art for fastfetch, change it in the "fastfetch/logo.txt" file