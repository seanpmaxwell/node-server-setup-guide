# Configurations for the Ghostty Terminal

## macOS

In this example we configure Ghostty to look like Ptyxis. You need to configuration two files for this

Ghostty config: `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`

```config
# Ghostty config: Ptyxis (GNOME dark) look
# Location: ~/Library/Application Support/com.mitchellh.ghostty/config.ghostty

# --- Font (Menlo is closely related to the DejaVu font on Linux) ---
font-family = Menlo
font-size = 13

# --- Colors ---
background = #1d1d20
# background-opacity = 0.95
foreground = #d0cfcc
cursor-color = #d0cfcc
cursor-text = #1d1d20

# GNOME palette: normal
palette = 0=#241f31
palette = 1=#c01c28
palette = 2=#26a269
palette = 3=#a2734c
palette = 4=#12488b
palette = 5=#a347ba
palette = 6=#2aa1b3
palette = 7=#d0cfcc
# GNOME palette: bright
palette = 8=#5e5c64
palette = 9=#f66151
palette = 10=#33da7a
palette = 11=#e9ad0c
palette = 12=#2a7bde
palette = 13=#c061cb
palette = 14=#33c7de
palette = 15=#ffffff

# --- Cursor ---
cursor-style = block
shell-integration-features = no-cursor

# --- Window ---
window-padding-x = 6
window-padding-y = 4
window-theme = dark
macos-titlebar-style = native
```

zsh config: `~/.zrshrc`

```config
# So the prompt color can be changed in the Ghostty settings
PROMPT='%B%F{2}%n@%m%f%b:%B%F{4}%~%f%b$ '
export CLICOLOR=1
export LSCOLORS=Exfxcxdxbxegedabagacad
```
