# dotfiles

Machine setup for my Omarchy machines (FW13 and Forge), managed with
[mise bootstrap](https://mise.jdx.dev/bootstrap.html). The repository mirrors
`$HOME`: each file sits at the path it deploys to, and `etc/` mirrors `/etc`.

## Layout

- `.config/mise/` is the global mise config on every machine. `config.toml`
  applies everywhere; `config.workstation.toml`, `config.omarchy.toml` and the
  host files (`config.fw13.toml`, `config.forge.toml`) load through the env sets
  in `miserc.toml`.
- `.config/hypr/` holds shared Hyprland files. Each machine links its own
  `hosts/<machine>.lua` as `~/.config/hypr/host.lua`.
- `.ssh/hosts/` holds each machine's `~/.ssh/config`.
- `.pi/settings-seed.json` is the starting set of pi packages for a new machine,
  plus the extensions that start disabled.
  After that, use `pi install` and `pi remove` on each machine.

## New machine

```sh
git clone https://github.com/fayimora/dotfiles.git ~/Code/dotfiles
mise bootstrap --from https://github.com/fayimora/dotfiles.git \
  --from-dir ~/Code/dotfiles --config-dir .config/mise \
  -E forge --save-env --dry-run
# the same command without --dry-run applies it
```

Then, once:

- `omarchy setup security sshd` (Forge) or `omarchy setup security fingerprint` (FW13)
- `omarchy-device-keyboard-toprow fnkeys`
- `omarchy default terminal ghostty` and `omarchy default browser brave`
- create `~/.gitconfig.user` (name and email) and `~/.gitconfig-da` (work identity)
- install tern and pair devices; arrange the bar
- start tmux and press prefix + I so tpack installs the plugins

## Updates

```sh
mise bootstrap --update --dry-run
mise bootstrap --update
```

Commit subjects use `area: summary`, such as `hypr: share consume/expel bindings`.
