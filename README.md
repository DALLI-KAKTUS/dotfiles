# macOS configuration with nix-darwin and Home Manager

macOS settings, packages and app configuration for the `macOS` Apple Silicon host and the
`kaktus` user. CLI tools and some GUI apps come from nixpkgs, most GUI apps from Homebrew casks.
Colour scheme: Catppuccin Mocha.

<img width="1280" alt="Desktop screenshot" src="https://github.com/user-attachments/assets/af7b3e24-d8a4-4f94-a0cc-d9816baee0b7" />

## Layout

| Path | Contents |
|---|---|
| `flake.nix`, `flake.lock` | Pinned inputs (nixpkgs 26.11 + unstable, nix-darwin, Home Manager, nix-homebrew, hermes-agent) |
| `darwin-settings.nix` | macOS defaults, fonts, Nix GC, Touch ID, firewall, power, Control Center, VPN-only `sshd` |
| `brew-pkgs.nix` | Homebrew taps, formulae, casks and App Store apps |
| `home/` | Home Manager: packages, shell, editor, terminal and app settings |
| `dotfiles/` | Exported plist settings, first-run app settings, wallpaper, fonts, agent skills |
| `secrets/`, `extraApps/` | Local only, ignored by Git (secrets, vendor installers) |

The flake assumes `~/Documents/nix`, `/opt/homebrew` and the user `kaktus`.

## Daily use

```sh
re                # apply: sudo darwin-rebuild switch --flake ~/Documents/nix#macOS
reup              # upgrade Homebrew and App Store apps (re does not)
nix flake update  # update pinned inputs, then re
nix fmt           # format Nix files
```

Before `re`, a full build catches errors without changing the system:
`nix build --no-link .#darwinConfigurations.macOS.system`. `--dry-run` is not enough: it skips the
shellcheck of activation scripts.

## How settings are managed

| Method | Behaviour | Used for |
|---|---|---|
| Home Manager module | Generated files are read-only; change the `home/*.nix` module | shell tools, nvim, tmux, git, kitty, qalc, VS Code, SSH, Syncthing |
| Merge | Nix keys are written into a writable file on every switch; keys added in the app stay | Claude Code, Herdr, OpenCode favourites |
| Copy if missing | Written only when absent; copy later in-app changes back into `dotfiles/apps/` | Qalculate Qt, KiCad 10, Arduino IDE, Inkscape, FreeCAD, OBS |
| macOS defaults | Reset to the Nix value on every switch; re-export settings changed in the app | Dock, Finder, trackpad, Loop, Vorssaint, Duet, Hammerspoon, shortcuts |

## Non-standard definitions

- **Claude Code:** the CLI comes from the `claude-code` cask (`package = null`); settings are merged.
- **OpenCode:** from nixpkgs-unstable; favourite models are merged by an activation script.
- **Herdr:** the CLI is a hash-pinned GitHub release binary, the app is the `herdr-app` cask. Theme,
  the `office` layout/mod and settings go to `~/.config/herdr-app`; TUI settings and the `VPS`
  machine are merged into writable state. The `herdr-hc` skill (`dotfiles/skills/`) is linked into
  the skill folders of Claude Code, Codex, OpenCode, Antigravity, Hermes and `~/.agents`.
- **Hermes Agent:** from its own flake (v0.23.1) with the pnpm hash overridden for macOS; optional
  secrets in `secrets/hermes.env`; `hermes-brain-sync` runs every 5 minutes.
- **VPS access:** `home/remote-agents.nix` sets SSH hosts `vps` and `vps-git`, Syncthing for
  `~/Documents/Workspace` and the `claude-vps` / `codex-vps` aliases.
- **`openscad`:** `openscad-unstable` only installs `openscad-unstable`; a `symlinkJoin` adds `openscad`.
- **Packaged here:** SolidPython 1.x and `gds3xtrude` (PyPI), three desktop fonts (pinned commit).
- **Scripts:** `pmset` for separate battery/AC display sleep; Control Center layout written with
  `defaults -data`; Wacom and WireGuard background services turned off with `launchctl`.
- **Login items:** Vorssaint and WhatsApp via launchd `open -a`; Loop starts itself.
- **sshd:** on, but key-only and only from the WireGuard subnet (`050-vpn-only.conf`).
- **`STM32_PRG_PATH`:** points at the vendor-installed `~/STM32CubeProgrammer.app`.

## Homebrew rules

- Removing an entry does not uninstall it (cleanup is off); run `brew uninstall --cask <name>`.
- Third-party taps need `trusted = true`, otherwise `re` stops. Trust only taps you accept.
- Do not also `brew install` a tool Nix provides: `/opt/homebrew/bin` comes first on PATH.
- Exceptions on purpose: `mole` (broken in nixpkgs), `inetutils` (g-prefixed), TigerVNC as both
  cask (app) and formula (CLI).

## Secrets

Nothing secret is in this public repo: no age/sops, no encrypted files. SSH keys live in
`~/.ssh/`, VNC passwords in `~/.vnc/`, other local secrets in `secrets/`. Ignored files are not
restored on a new Mac, so keep a separate trusted backup. Review staged files before committing.

## New Mac

1. Install the Command Line Tools (`xcode-select --install`) and Nix with flakes.
2. Clone this repo to `~/Documents/nix` and sign in to the App Store.
3. Restore `~/.ssh/`, `~/.vnc/` and `secrets/` from a trusted backup.
4. Build, then switch (later switches use `re`):

   ```sh
   nix build --no-link "$HOME/Documents/nix#darwinConfigurations.macOS.system"
   sudo nix run --inputs-from "$HOME/Documents/nix" darwin -- switch --flake "$HOME/Documents/nix#macOS"
   ```

5. Then by hand:
   - permissions for kitty, Loop and Vorssaint (kitty is ad-hoc signed and may need them again
     after updates), and approval of the macFUSE extension;
   - FileVault, iCloud, Focus, Wi-Fi, WireGuard tunnels, your phone's SSH key in
     `~/.ssh/authorized_keys`;
   - vendor apps: STM32CubeMX and STM32CubeProgrammer (Mac-ARM installers, in `extraApps/`),
     CHITUBOX Basic (the cask is stuck at 1.4.1), QuPath, UVtools;
   - KiCad PCM plugins and libraries, Arduino cores, Steam games and sign-ins.

## macOS 28

Apple keeps Rosetta after macOS 27 only for some older games. Everything declared here is native
except Sikarugir (Windows x86 code). Outside the flake, the Arduino `avr` / `mbed_rp2040` toolchains
and a few Steam games are Intel-only. Test on a separate macOS 28 install and keep a macOS 27
fallback until the apps and devices you need work.
