# Noctalia + Umbriel Tutorial

Welcome! Two programs work together here:

- **Umbriel** is the *compositor*: it handles windows, workspaces, layouts and keybinds.
- **Noctalia** is the *shell*: bar, app launcher, notifications, wallpaper, lock screen and visual settings.

In the shortcuts below, **Super** is the Windows key.

---

## 1. The first five minutes

On first start, Noctalia may open a setup wizard, and Umbriel shows its keybind list (any key closes it).

| To... | Shortcut |
| --- | --- |
| Open the app launcher | tap **Super** on its own |
| Open a terminal | **Super + Enter** |
| Open the file manager | **Super + E** |
| Open the browser | **Super + B** |
| Close a window | **Super + Q** |
| See every shortcut | **Super + F1** |
| Shut down / reboot / log out menu | **Super + Esc** |

If you forget anything: **Super + F1**.

## 2. Working with windows

| To... | Shortcut |
| --- | --- |
| Move focus | **Super + arrows** (or H, J, K, L) |
| Move the window/column | **Super + Shift + arrows** |
| Move with the mouse | **Super + left-drag** |
| Resize with the mouse | **Super + right-drag** |
| Cycle widths (1/3, 1/2, 2/3) | **Super + R** |
| Fine-tune width | **Super + -** / **Super + =** |
| Fine-tune height | **Super + Ctrl + -** / **Super + Ctrl + =** |
| Fullscreen | **Super + F** |
| Maximize | **Super + Ctrl + F** (to the edges: **Super + M**) |
| Toggle floating | **Super + T** |
| Pin a floating window to all workspaces | **Super + P** |
| Switch between windows | **Alt + Tab** |

## 3. Workspaces

Workspaces are **dynamic**: there is always an empty one at the end. **To create a new one, just go to the empty one and open something there.** When you leave a workspace with no windows, it disappears.

| To... | Shortcut |
| --- | --- |
| Go to workspace 1–9 | **Super + number** |
| Send the window to workspace 1–9 | **Super + Shift + number** |
| Next / previous | **Super + Page Down** / **Super + Page Up** |
| Send the window to the next / previous | **Super + Shift + Page Down / Page Up** |
| Overview of everything | **Super + O** |

In the overview you can click a window, drag it to another workspace or close it.

### Want workspaces that never disappear?

Find your monitor's name with `umbriel outputs` and add this to the end of `~/.config/umbriel/general.toml` (replace `DP-1`):

```toml
[output.DP-1]
workspaces = 5        # always 5 workspaces on this monitor
```

## 4. Layouts

The layout decides how windows share a workspace.

| Layout | How it works | Shortcut |
| --- | --- | --- |
| **Scrolling** (default) | Columns side by side on a strip that scrolls. Nothing shrinks as you open more windows. | **Super + Alt + 1** |
| **Dwindle** | Each new window splits the focused window's space in half. | **Super + Alt + 2** |
| **Master** | One large main window with the others stacked beside it. | **Super + Alt + 3** |
| **Stacking** | Floating windows with title bars, like a traditional desktop. | **Super + Alt + 4** |

**Super + Y** cycles to the next layout. The change applies **only to the current workspace**, so each workspace can have its own.

### A fixed layout for each workspace

Switching by shortcut is temporary. To keep it, edit `~/.config/umbriel/layout.toml`:

```toml
[[workspace]]
index = 2              # second workspace
layout.mode = "dwindle"

[[workspace]]
index = 3              # third workspace
layout.mode = "master"
```

Save the file and you are done. To change the default for all of them, edit `mode` under `[layout]` in the same file.

### Tricks for each layout

- **Scrolling:** **Super + ,** and **Super + .** move the window into the column on the left/right (or out of its column). **Super + mouse wheel** walks through windows.
- **Scrolling (tabs):** **Super + W** turns the column into tabs; **Super + Alt + ← / →** switches tabs.
- **Dwindle:** **Super + Alt + T** rotates the split (side by side ↔ top and bottom).
- **Master:** **Super + Alt + =** / **Super + Alt + -** increases or decreases the number of main windows.

## 5. Wallpaper

1. Put your images in `~/Pictures/Wallpapers` (inside your home folder).
2. Press **Super + Shift + W** and click an image.

- Random wallpaper: **Super + Ctrl + W**.
- In the launcher, type `/wall` to search wallpapers by name.
- To change it automatically every so often, look for wallpaper rotation in the settings (**Super + I**).

## 6. Colors and theme

Open the settings with **Super + I**.

- In **Appearance → Theme** pick a ready-made palette (Noctalia, Catppuccin, Gruvbox, Nord...) or colors **generated from your wallpaper**.
- **Super + Ctrl + D** toggles light and dark.
- To make **window borders** follow the theme, enable **Umbriel** under **Settings → Templates → Compositors**.

## 7. Bar, control center and notifications

- **Super + S** opens the control center (sound, network, Bluetooth, power, calendar...).
- **Super + N** opens the notification history.
- Bar items are clickable, and you can rearrange them in **Super + I**, in the bar section.

## 8. The launcher

Tap **Super** and start typing a program's name. It does more, too:

| Type | What it does |
| --- | --- |
| a sum, such as `12*7` | calculator |
| `/` | lists the special commands |
| `/emo` | emoji |
| `/win` | find an open window |
| `/wall` | wallpapers |
| `/session` | lock, log out, reboot, shut down |

## 9. Screenshots and clipboard

| To... | Shortcut |
| --- | --- |
| Capture the screen | **Print** |
| Capture a region and open the editor | **Super + Print** |
| Pick a color code | **Super + Shift + C** |
| Clipboard history | **Super + V** |

With **Super + Print**, select the area: the editor opens so you can draw, write or blur before saving or copying. Screenshots go to your pictures folder.

The keyring is **KWallet**. If it asks you to create a wallet, use **your login password** so it unlocks automatically. Manage passwords in **KWalletManager**.

## 10. Scratchpad: the hidden drawer

Great for music, chat or a spare terminal.

- **Super + Shift + Space**: put the window in the drawer.
- **Super + Space**: show or hide the drawer.
- **Super + Ctrl + Space**: return the window to the workspace.
- **Super + Tab**: cycle through the drawer's windows.

## 11. Locking and leaving

- Lock: **Super + Ctrl + L**
- Power menu: **Super + Esc**
- Quit Umbriel directly: **Super + Ctrl + Esc** (asks for confirmation)

## 12. Customizing

| File in `~/.config/umbriel/` | What it holds |
| --- | --- |
| `general.toml` | startup programs, environment variables, monitors |
| `keybinds.toml` | every shortcut |
| `layout.toml` | default layout, gaps, per-workspace layout |
| `appearance.toml` | borders, rounded corners, blur |
| `input.toml` | keyboard and touchpad |
| `rules.toml` | rules for specific windows |

Umbriel applies changes when you save. If something is wrong it shows the error on screen; you can also run `umbriel config validate`.

**Example: a new shortcut.** In `keybinds.toml`:

```toml
"Mod+D" = "spawn discord"
```

Each shortcut can appear only **once** in the file.

**Example: monitor settings.** See the name and modes with `umbriel outputs` and add to `general.toml`:

```toml
[output.DP-1]
mode = "2560x1440@144"
scale = 1.0
```

Noctalia is configured mostly through its interface (**Super + I**).

## 13. Theming every application

Theme templates are already enabled: GTK 3, GTK 4, KColorScheme (Qt and KDE), Ghostty, Kitty, Umbriel, Luciole, btop and Yazi. Just change the theme in Noctalia.

- Some applications only update after being **closed and reopened**.
- GTK and KDE Flatpaks already have the permissions they need.
- Applications with their own themes (Discord, Steam, browsers, Electron apps) may not follow. See more templates in **Settings → Templates**.

## 14. Default applications

| Type | Application |
| --- | --- |
| Files | Luciole |
| Images | Gwenview |
| Video / audio | mpv / VLC (music library: Elisa) |
| PDF and e-books | Okular |
| Text | Kate |
| Archives | Ark |
| Terminal | Ghostty (kitty on unsupported hardware) |

**LibreOffice** (if installed) starts with the tabbed interface, saves as .docx/.xlsx/.pptx and has English and Portuguese dictionaries.

## 15. If something goes wrong

- **The bar is gone:** open a terminal (**Super + Enter**) and run `noctalia`.
- **No network shown:** Noctalia uses NetworkManager. If your system does not use another network manager, enable it with `sudo systemctl enable --now NetworkManager`.
- **Logs:** `~/.cache/umbriel/umbriel.log` and `~/.cache/noctalia/noctalia.log`.
- **Updating:** `yay -Syu`. Umbriel and Noctalia are young and move fast; check the documentation after big updates.

Official documentation: <https://docs.noctalia.dev/>

Have fun experimenting!
