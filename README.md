# dotfiles

Config, packages and services for my [Omarchy](https://omarchy.org) machines, applied with [mise bootstrap](https://mise.jdx.dev/bootstrap.html).

| Machine | Hardware | Env set |
| --- | --- | --- |
| FW13 | Framework Laptop 13 | `fw13` |
| Forge | Desktop with a 32-inch 4K monitor | `forge` |

## Layout

The repository mirrors `$HOME`, so `.config/nvim` here becomes `~/.config/nvim`. mise links most files into place, so an edit in `~/Code/dotfiles` changes the live config. Files under `etc/` are copied to `/etc`.

| Path | Contents |
| --- | --- |
| `.config/mise/config.toml` | The zsh, Git, tmux, Neovim and Yazi config every machine gets |
| `.config/mise/config.workstation.toml` | Languages, CLIs and terminal config |
| `.config/mise/config.omarchy.toml` | Packages, desktop config and services shared by the Omarchy machines |
| `.config/mise/config.<machine>.toml` | Packages, services and `/etc` files for one machine |
| `.config/mise/miserc.toml` | The env sets, which choose the config files each machine loads |
| `.config/hypr/hosts/` | Monitors and input settings per machine, linked as `~/.config/hypr/host.lua` |
| `.ssh/hosts/` | The SSH client config for each machine, linked as `~/.ssh/config` |
| `.pi/settings-seed.json` | The pi packages a new machine starts with |

The configs for AeroSpace, SketchyBar and JankyBorders are for macOS. No machine deploys them yet.

## Set up a new machine

These steps set up Forge. For FW13, replace `forge` with `fw13`.

1. Install Omarchy with the username `fayi`.

2. Set the hostname, update, then reboot.

   ```sh
   omarchy setup hostname forge
   omarchy update
   ```

3. Clone the repository and preview the changes. On Forge, expect a warning that the `rasdaemon` unit is missing, because its package isn't installed yet.

   ```sh
   git clone https://github.com/fayimora/dotfiles.git ~/Code/dotfiles

   mise bootstrap --from https://github.com/fayimora/dotfiles.git \
     --from-dir ~/Code/dotfiles --config-dir .config/mise \
     -E forge --save-env --force-dotfiles --dry-run
   ```

   `--force-dotfiles` overwrites existing config files without a backup. On a new machine those are Omarchy's defaults. On a machine you already use, back up your config first.

4. Run the same `mise bootstrap` command without `--dry-run`. If it stops with an error, fix the cause and run it again.

5. Log out and back in, then check that nothing is left to apply. The last line should show 0 to create, update or remove.

   ```sh
   mise bootstrap plan
   ```

### Finish by hand

mise doesn't manage these. Do each one once.

1. Create `~/.gitconfig.user` with your name and email, and `~/.gitconfig-da` with your work identity.
2. Sign in to GitHub with `gh auth login --git-protocol https --web`, so you can push changes.
3. Set the default apps and theme.

   ```sh
   omarchy default terminal ghostty
   omarchy default browser brave
   ```

   Pick a theme with `omarchy theme set "Forest Night"`.

   If the top row of an Apple-style keyboard sends media keys instead of F1 to F12, run `omarchy-device-keyboard-toprow fnkeys`.

4. Connect to Tailscale with `sudo tailscale up`.
5. On Forge, run `sudo tailscale set --ssh` so other machines on Tailscale can connect. On FW13, run `omarchy setup security fingerprint`.
6. Install Tern and pair your devices.
7. Open tmux and press prefix + I to install its plugins.
8. Turn on Omacast. Super + Space does nothing until you do, because the shared bindings point it there.

   ```sh
   ~/.config/omarchy/plugins/typecraft.omacast/bin/omacast install
   omacast doctor
   ```

   Skip `omacast setup hyprland`. It edits `hyprland.lua` in this repository to add a second shortcut.

9. Enable the other bar plugins you want with `omarchy plugin enable <id>`, then arrange the bar. `omarchy plugin list` shows the ids. The bar layout isn't in this repository.

### Pi Roam over Tailscale on Forge

Install Pi Roam at `~/.local/bin/pi-roam` before applying Forge’s user units. The `dev.mise.pi-roam` unit starts Pi Roam’s supervisor. Enable lingering once with `sudo loginctl enable-linger "$USER"` to start it at boot without a desktop login. Check the running server with `pi-roam status`.

After connecting Forge to Tailscale, run this once:

```sh
tailscale serve --bg --https=8799 http://127.0.0.1:8799
```

Add the HTTPS hostname and port printed by Tailscale (without `https://`) in Pi Roam’s **Public address** settings. Use **Sign in another device** to authorize a browser on the tailnet.

Tailscale remembers the route across reboots. To remove only this route, run `tailscale serve --https=8799 off`.

### USB microphone recovery on Forge

The Forge bootstrap enables `mic-watch` at graphical login. After a USB switch, it resets a running USB input if its hardware frame counter stays at zero. It reads ALSA counters without recording audio.

```sh
journalctl --user -u dev.mise.mic-watch -b  # Check recovery attempts
mic-reset                                  # Reset the default input manually
mic-reset --list                           # List inputs for mic-reset <ID>
```

## Make changes

Edit the files in `~/Code/dotfiles`. To add a package, tool or new config file, add it to the matching file in `.config/mise/`, then preview and apply.

```sh
mise bootstrap --dry-run
mise bootstrap
```

Removing a package from the config doesn't uninstall it. Uninstall it on each machine with `pacman -Rns`.

To add an Omarchy theme from GitHub, add its repository under `[bootstrap.repos]` in `config.omarchy.toml`. Omarchy names a theme after its folder, so drop `omarchy-` and `-theme` from the repository name.

```toml
"~/.config/omarchy/themes/forest-night" = { url = "https://github.com/ForrestKnight/omarchy-forest-night-theme.git" }
```

Commit subjects are one line in the form `area: summary`, such as `hypr: share consume/expel bindings`.

## Update a machine

Pull the latest commit, preview, then apply.

```sh
git -C ~/Code/dotfiles pull
mise bootstrap --dry-run
mise bootstrap
```

Omarchy updates can edit linked files, which changes this checkout. After `omarchy update`, run `git status` here and commit or revert what it changed.
