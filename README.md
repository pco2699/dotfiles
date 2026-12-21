# pco2699's dotfiles

[![Test install](https://github.com/pco2699/dotfiles/actions/workflows/install.yml/badge.svg)](https://github.com/pco2699/dotfiles/actions/workflows/install.yml)

Managed with [chezmoi](https://chezmoi.io) for easy dotfiles management across multiple machines.

## Supported Platforms

- macOS (via Homebrew, installed first if missing; desktop apps as casks from `.chezmoidata/packages.yaml`)
- Ubuntu/Debian (apt)
- Fedora (dnf)
- Arch Linux/CachyOS (pacman)
- WSL2
- Windows (applications via winget; no dotfiles)

## Quick Install

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply pco2699
```

### For Windows + WSL

Windows and WSL are two separate chezmoi installations sharing this one
repository. Run both.

In Windows:

```powershell
winget install -e --id twpayne.chezmoi
chezmoi init --apply pco2699
```

That installs the applications listed in `.chezmoidata/packages.yaml`, sets up
WSL with Debian, applies the key remappings in `.chezmoidata/keyboard.yaml` and
the Explorer settings in `.chezmoidata/explorer.yaml`, and installs the pi
coding agent from `.chezmoidata/pi.yaml`. Expect UAC prompts: one for WSL, one
for the remapping, and one for each package that installs machine-wide (Git,
PowerToys). The Explorer settings and pi are per-user and prompt for nothing.

chezmoi still manages no dotfiles on Windows — nothing in `dot_config` is part
of the Windows target state. The one file written into the Windows home
directory is `~/.pi/agent/settings.json`, which the pi script merges rather
than manages.

Then reboot, run `wsl -d Debian` to create your Unix user, and follow the Quick
Install steps above inside WSL to get the shell environment.

### Updating a machine that is already set up

`chezmoi init` and `chezmoi update` each do half the job, so an existing
machine needs both:

```powershell
chezmoi update --apply=false
chezmoi init --apply pco2699
```

`chezmoi init` only clones when the source directory is not already a git
working tree — it never pulls one — so on its own it regenerates the config
from whatever template is already on disk. `chezmoi update` pulls but does not
regenerate the config. Pulling first and then re-running `init` gets both the
new source and a config built from it. `--apply=false` on the pull keeps
chezmoi from applying against the old config on the way past.

This is what to reach for if `chezmoi init` reports that a script `cannot be
loaded because running scripts is disabled on this system`: the config on disk
predates the `[interpreters.ps1]` settings that get around Windows' Restricted
execution policy, and only a pull-then-init brings them in. There is no need to
change the machine's execution policy.

To change the Windows application set, edit `.chezmoidata/packages.yaml` and run
`chezmoi apply` — the installer re-runs whenever that list changes.

### Windows key remapping

`.chezmoidata/keyboard.yaml` declares key remappings, applied on `chezmoi apply`.
Out of the box the left Windows key and caps lock both become left Ctrl. The
right Windows key still opens the Start menu, and nothing maps back to caps
lock, so a machine set up this way has no caps lock at all.

The mappings are written to the keyboard driver's `Scancode Map` — the registry
value [SharpKeys](https://github.com/randyrants/sharpkeys) edits through its GUI
— rather than to PowerToys' Keyboard Manager. That is what makes remapping the
Windows key work at all, since the shell claims its shortcuts before any
user-space remapper sees the key. It also means the change is machine-wide, is
in effect at the lock screen and in UAC prompts, and **only takes effect after a
reboot**.

Edit the list and run `chezmoi apply` to change it; empty the list to remove the
map and get the stock layout back. `Scancode Map` is a single value for the
whole machine, so applying this replaces anything SharpKeys wrote by hand.

### Windows Explorer settings

`.chezmoidata/explorer.yaml` declares the Folder Options checkboxes, applied on
`chezmoi apply`. Out of the box it shows file extensions and hidden files —
the two Explorer defaults worth undoing on a fresh machine.

These live under `HKCU`, so no administrator rights and no reboot are involved.
Explorer does cache them until it restarts, so the script restarts the shell
when (and only when) it actually changed something; any open Explorer windows
close with it. The data file lists a few other settings worth knowing.

### pi on Windows

pi is not in winget, so `.chezmoiscripts/run_onchange_after_install-pi.ps1.tmpl`
installs it with npm — the script sorts after the winget one, which is where
Node comes from. It then installs the packages from
[pco-pi-harness](https://github.com/pco2699/pco-pi-harness) and merges the
declared settings into `~/.pi/agent/settings.json`, keeping any keys already
there. Credentials are never written: run `pi /login` once per machine.

`.chezmoidata/pi.yaml` is the Windows counterpart of that repository's
`setup.sh`; if the harness changes what it installs, both need updating.

On macOS and Linux (WSL included) there is nothing to mirror:
`.chezmoiscripts/run_once_after_install-pi.sh.tmpl` runs that repository's
`setup.sh` directly, using the Node that mise installs. It is skipped quietly
where Node is not installed (Codespaces).

### Hyprland settings

`dot_config/hypr` only carries the settings customized on top of CachyOS's
stock Hyprland config (installed separately, e.g. via the `cachyos-hypr-noctalia`
package) — everything else (colors, decorations, window rules, workspace
layout) is left to whatever the distro/package already put in place:

- `natural_scroll` enabled
- AeroSpace-style `hjkl` window focus/move bindings, layered onto the arrow-key
  ones already there; `SUPER+J` (togglesplit) and `SUPER+L` (session lock)
  moved to `SUPER+Backslash` and `CONTROL+ALT+L` to free up the letters, plus
  a plain `ALT+<number>` global workspace switch
- `fcitx5` (with the `mozc` Japanese input engine) and `hypridle` started
  alongside the rest at Hyprland launch, with `hypridle.conf` set to suspend
  after 10 minutes idle

`chezmoi apply` only ever writes these files when a `Hyprland` binary is
already on `PATH` — checked fresh on every apply via `.chezmoiignore`, so a
machine that installs Hyprland later picks the config up automatically, and
one without Hyprland (macOS, Windows, a non-Hyprland Linux desktop) never sees
`~/.config/hypr` at all. The same check in `install-packages.sh.tmpl` installs
`hypridle` and the `fcitx5`/`fcitx5-mozc` stack on Arch/CachyOS whenever
Hyprland is present, since the autostart above depends on them. Machine-specific
bits (monitor names, default apps) are intentionally left out — set those by
hand per machine, same as any
dotfiles repo with a hardcoded monitor layout would require.

## What's Included

- **Fish shell** with plugins managed by fisher (pure prompt, fzf.fish), vi key bindings, git worktree helpers (`wt` via worktrunk, `gwt`, `wta`/`wtcd`/`wtl`/`wtr`), greeting a system summary via fastfetch
- **Neovim** with LazyVim configuration
- **Herdr** (terminal multiplexer) with tmux-style keybindings
- **mise** for managing runtimes (Node.js, Python, Go, Rust, Zig) and CLI tools (neovim, gh, ghq, ripgrep, fd, bat, fzf, zoxide, eza, herdr, worktrunk)
- **Claude Code** CLI (with a `cl` fish alias), plus personal preferences merged into `~/.claude/settings.json` (keys set by other tools are kept)
- **Meta corp machines** (detected by `/opt/facebook`): the company-managed tools win - mise skips Claude Code and Python, the pi setup, Tailscale, the Claude desktop app and Muse are left out, and `~/.gitconfig` is kept
- **Ghostty** terminal config (TokyoNight Storm, cursor-trail shader)
- **macOS apps** (macOS only): Karabiner-Elements, LinearMouse and AeroSpace config files, and CleanShot X / BetterCmdTab / LinearMouse preferences from `macos-defaults/`, merged into each app's defaults domain so license keys and window state are left alone
- **macOS system settings** (macOS only, `.chezmoidata/macos.yaml`): Dock auto-hidden on the left at small size, file extensions and Finder path bar shown, autocorrect off, tap to click, dark mode
- **Clipboard**: native tools locally, OSC 52 over SSH, win32yank on WSL
- **Hyprland settings** (only applied when Hyprland is already installed): `hjkl` window navigation, natural scroll, fcitx5/hypridle autostart
- **Windows key remapping** (Windows only): left Windows key and caps lock both act as left Ctrl, written straight into the keyboard driver
- **Windows Explorer** (Windows only): file extensions and hidden files shown
- **pi** coding agent (via npm) with the pco-pi-harness packages and settings with the pco-pi-harness packages and settings

## Usage

After installation:

```bash
# Set fish as your default shell
chsh -s /usr/bin/fish

# Edit dotfiles
chezmoi edit ~/.config/fish/config.fish

# Apply changes
chezmoi apply

# Update dotfiles from the repository (see the Windows section above when
# .chezmoi.toml.tmpl itself has changed - update does not regenerate the config)
chezmoi update

# Add a new dotfile
chezmoi add ~/.bashrc
```

## Customization

Edit files in `~/.local/share/chezmoi/` or use `chezmoi edit <file>` to modify your dotfiles.

`.chezmoiscripts/run_once_after_install-packages.sh.tmpl` detects your OS, installs fish + mise, then runs `mise install` to install every tool declared in `dot_config/mise/config.toml.tmpl`.

`.chezmoiscripts/run_onchange_after_install-packages.ps1.tmpl` does the Windows equivalent with winget, driven by `.chezmoidata/packages.yaml`, `.chezmoiscripts/run_onchange_after_remap-keyboard.ps1.tmpl` writes the key remappings from `.chezmoidata/keyboard.yaml`, `.chezmoiscripts/run_onchange_after_configure-explorer.ps1.tmpl` writes the Explorer settings from `.chezmoidata/explorer.yaml`, and `.chezmoiscripts/run_onchange_after_install-pi.ps1.tmpl` installs pi from `.chezmoidata/pi.yaml`. On Unix, `.chezmoiscripts/run_once_after_install-pi.sh.tmpl` runs the harness's own `setup.sh` instead. Each script is wrapped in an OS guard and renders empty on the other platform, which chezmoi treats as "do not run".

## License

[MIT License](LICENSE)
