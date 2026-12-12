# macOS configuration with nix-darwin and Home Manager

This repo declares macOS settings, packages and app configuration for the `macOS` Apple Silicon
host and the `kaktus` user. CLI tools and some GUI apps come from nixpkgs; most GUI apps come from
Homebrew casks. The colour scheme is mostly Catppuccin Mocha.

<img width="1280" alt="Desktop screenshot" src="https://github.com/user-attachments/assets/af7b3e24-d8a4-4f94-a0cc-d9816baee0b7" />

## Where things live

| Path | Purpose |
|---|---|
| `flake.nix`, `flake.lock` | Pinned nixpkgs, unstable, nix-darwin, Home Manager, nix-homebrew and `hermes-agent` inputs; `macOS` host |
| `darwin-settings.nix` | macOS defaults, fonts, Nix GC, Touch ID, Control Center activation, and VPN-only `sshd` |
| `brew-pkgs.nix` | Homebrew taps, formulae, casks and App Store apps |
| `home/` | Home Manager packages, shell, editor and application settings |
| `dotfiles/` | Sources for macOS preferences, wallpaper and initial app settings |
| `dotfiles/desktop-fonts.nix` | Hash-pinned Audiowide, Megrim and Manrope (variable) fonts |
| `secrets/` | Optional, local-only files; ignored by Git and never deployed by this flake |
| `extraApps/` | Local, git-ignored installers and sources not managed by the flake |

App settings follow three patterns:

- Home Manager writes app configuration where supported. Its generated files are read-only; edit
  the corresponding `home/*.nix` module, not the generated file.
- `system.defaults.CustomUserPreferences` manages Loop, Vorssaint, Duet, Finder and other macOS
  plist preferences. Control Center layout is applied by an activation script.
- `home/apps.nix` **copies only missing files** for apps that rewrite their own settings:
  KiCad, Inkscape, Arduino IDE, Qalculate Qt, FreeCAD and OBS. Subsequent in-app changes are
  local; copy desired settings back into `dotfiles/apps/` to keep them.
  FreeCAD and OBS use curated seeds, not whole profiles, and do not restore project paths, macros,
  streaming credentials or scenes. The CLI `qalc` settings are managed separately by Home Manager.

## Daily use

```sh
re                # sudo darwin-rebuild switch --flake ~/Documents/nix#macOS
nix fmt           # format Nix files
nix flake update  # update pinned inputs, including the Homebrew executable
reup              # upgrade Homebrew formulae/casks and App Store apps; re does not
```

`nix-homebrew` supplies Homebrew itself and migrates an existing `/opt/homebrew` installation.
`brew-pkgs.nix` lists the packages, while Homebrew updates are deliberately separate from `re`.
Third-party taps are trusted explicitly there; only trust taps whose current and future contents
you accept. The flake assumes `~/Documents/nix`, `/opt/homebrew` and the user `kaktus`.

Keep secrets locally, outside Git. The optional `secrets/` directory, `.env` files and common
private-key formats are ignored; SSH keys belong in `~/.ssh/` and VNC passwords in `~/.vnc/`.
There is no age/sops setup or encrypted secret in this repo. Ignored files are not included in
flake builds or restored on a new Mac: keep a separate trusted backup. `.gitignore` is only a
safety net—review staged files before committing, and never force-add a secret.

## Packages and exceptions

- **Claude Code:** The `claude-code` cask supplies the CLI (`package = null`). With
  `mutableSettings`, the values in `home/claude-code.nix` are merged into a writable
  `~/.claude/settings.json` on every switch; other settings changed in the app are kept.
- **VPS remote agents & sync (`home/remote-agents.nix`, `home/herdr.nix`, `home/hermes.nix`):**
  - `home/remote-agents.nix` declares `programs.ssh` (`vps` and `vps-git`, keeping Colima's SSH
    include), ensures `~/Documents/Workspace` exists, configures `services.syncthing` (syncing
    `~/Documents/Workspace` with the VPS), and adds `claude-vps` / `codex-vps` aliases.
  - `home/herdr.nix` installs a hash-pinned `herdr` TUI binary, writes the Catppuccin Mocha theme
    (`~/.config/herdr-app/themes/catppuccin-mocha.json`), installs the hash-pinned `office` layout
    and mod (`zuccs/herdr-office-layout` into `~/.config/herdr-app/{layouts,mods}`), and merges `Herdr.app` settings
    (`~/.config/herdr-app/settings.json`), `herdr-core` machines
    (`~/.local/state/herdr-core/default/machines.json`), TUI settings
    (`~/.config/herdr/config.toml`), and the saved `VPS` TUI endpoint
    (`~/.local/state/herdr/client/endpoints.json`) into writable state on activation. `Herdr.app`
    itself comes from the `herdr-app` cask in `brew-pkgs.nix` (on first launch, Herdr also installs
    its `herdr-agent-state` hooks for Hermes, Claude Code and Codex and its `~/.local/bin/{hc,herdr-core,herdr-app}` shims).
    It also links the declarative `herdr-hc` skill (`dotfiles/skills/herdr-hc/`) into Antigravity
    (`~/.gemini/config/skills`), Claude Code (`~/.claude/skills`), Codex (`~/.codex/skills`),
    OpenCode (`~/.config/opencode/skills`), Mac Hermes (`~/.hermes/skills`), and `~/.agents/skills`.
  - `home/hermes.nix` uses the official `hermes-agent` flake (`v0.23.1`) and
    `homeManagerModules.default` (`programs.hermes-agent` + `services.hermes-agent`) to install
    Hermes Agent directly from Nix, enable the official `claude-subscription-directsdk-experimental`
    plugin (bound to `/opt/homebrew/bin/claude`), manage `~/.hermes/config.yaml` and `~/.hermes/.env`
    (optional local secrets in `secrets/hermes.env`), bootstrap `~/.hermes/brain`
    (`hermes-brain.git`) + `plans`/`skills/shared` symlinks, and run the 5-minute
    `hermes-brain-sync` LaunchAgent. No upstream `install.sh` is needed; OAuth credentials stay
    local in `~/.hermes/auth.json`.
- **KiCad and FreeCAD:** Both come from Homebrew casks and run as installed, without extra
  Python packages (no KiKit, no CadQuery workbench). `home/apps.nix` seeds KiCad's versioned
  `10.0` preferences and FreeCAD's `user.cfg` only if missing; keep personal libraries and PCM
  plugins separately. If KiCad changes its major preferences version, update that path.
- **OpenCode:** `home/opencode.nix` uses the unstable nixpkgs package from the binary cache and
  a hash-pinned Vim TUI plugin; theme and plugin go to `~/.config/opencode/cli.json` through
  `programs.opencode.cli`. Sign in once with `opencode auth login claude-agent` if using the
  Claude subscription.
- **Other package sources:** OpenSCAD, `rar` and `gcc-arm-embedded` come
  from nixpkgs, not Homebrew. `home/packages.nix` builds `gds3xtrude` and SolidPython from pinned
  PyPI sources in the Python 3.13 environment. Some SDK libraries stay in Homebrew
  intentionally. VS Code's listed extensions come from Home Manager; extensions added
  inside VS Code remain local.
- **Rosetta:** Everything declared here is native except Sikarugir (Windows x86 code). Outside
  the flake, the Arduino AVR/mbed toolchains and some Steam games are Intel-only; check them
  before macOS 28. Use ST's Mac-ARM installers for
  STM32CubeMX (6.18 or later) and STM32CubeProgrammer.
- **No duplicates:** Tools provided by Nix are not also installed from Homebrew. Homebrew
  cleanup is disabled, so an ad-hoc `brew install` of such a tool stays and shadows the Nix copy
  on PATH (`/opt/homebrew/bin` comes first) until it is removed. Both the TigerVNC GUI cask and
  the CLI formula are declared because they install different entry points.
- **Power settings:** `darwin-settings.nix` uses `pmset` to keep the current 2-minute battery and
  10-minute AC display sleep timeouts. It does not restore scheduled system wakes or hardware state.
- **Launch and activation:** Home Manager starts Vorssaint and WhatsApp at login; Loop
  starts itself. The wallpaper and Control Center/keyboard shortcuts are applied on activation.

### Apps outside automatic installation

`qutebrowser` and the standalone `gstreamer-runtime` are no longer installed by this flake;
the qutebrowser Home Manager module was removed too. This does not affect GStreamer copies
bundled inside other applications. `uvtools` is also outside the cask list. Cleanup is set
to `none`: manually installed apps are not removed on switch. Use verified vendor installers
where needed; do not bypass Gatekeeper.

## Setting up a new Mac

1. Install the Command Line Tools (`xcode-select --install`) and Nix with flakes enabled.
   Install Rosetta on macOS 27 or earlier only if you need it for Intel software.
2. Clone this repo to `~/Documents/nix` under the `kaktus` account. Sign in to the App Store
   before activating, otherwise `masApps` may fail.
3. Restore private data from a trusted backup, **never from this public repo**: the required SSH
   keys and `known_hosts` to `~/.ssh/` with appropriate private-key permissions; VNC passwords to
   `~/.vnc/`; and any other local-only secret files. Verify the backup independently; this repo
   cannot restore these values.
4. Validate the locked configuration, then apply it (no changes to the live system until `switch`):

   ```sh
   nix build --no-link "$HOME/Documents/nix#darwinConfigurations.macOS.system"
   sudo nix run --inputs-from "$HOME/Documents/nix" darwin -- switch --flake "$HOME/Documents/nix#macOS"
   ```

   Subsequent switches use `re`. `nix-homebrew` installs Homebrew itself on a fresh Mac.
5. Copy any needed `extraApps/` installers and sources from a trusted backup. That directory is
   ignored by Git and is not a complete, reproducible installer archive.

The local vendor-installed apps without a verified package source in this flake include QuPath,
CHITUBOX Basic (resin slicer for the Saturn 4 Ultra 16K and Photon Mono 4; the Homebrew cask is
stuck at 1.4.1), STM32CubeMX and STM32CubeProgrammer. Install these separately from their vendors
(the Apple Silicon builds where they exist). Home Manager exports
`STM32_PRG_PATH` for STM32CubeProgrammer's CLI tools in `~/STM32CubeProgrammer.app` (where ST's
installer puts it); it does not install the vendor suite. Game installations managed by Steam and other launchers are not restored by Nix.

After the switch, complete the steps macOS or third-party apps cannot do declaratively:

- Grant Accessibility, Input Monitoring, Full Disk Access and App Management permissions where
  prompted for kitty, Loop and Vorssaint. Kitty is ad-hoc signed, so permissions
  may need to be granted again after updates. Approve the macFUSE extension in
  System Settings, then restart if requested.
- Turn on FileVault, sign in to iCloud, set up Focus modes/notifications, add WireGuard tunnels,
  add your phone's SSH public key to `~/.ssh/authorized_keys` and join Wi-Fi networks.
  Remote Login (macOS SSH) is enabled by `services.openssh.enable` and restricted to the
  WireGuard VPN subnet and key-only auth via `/etc/ssh/sshd_config.d/050-vpn-only.conf`.
- Install KiCad PCM plugins and personal libraries, sign in to Steam, and install any
  `extraApps/` tools you need manually.

### macOS 28 readiness

[Apple](https://developer.apple.com/news/?id=w5ngl9k2) limits general-purpose Rosetta to macOS 27;
the exception for some older games is not a guarantee for Sikarugir or any particular title.
Before upgrading, verify native Arduino toolchains and vendor apps you rely on. Test the same
flake on a separate macOS 28 installation: a successful Nix build does not test Homebrew/App
Store installs, permissions/extensions, Control Center defaults, or hardware. Keep a working
macOS 27 fallback until the required apps and devices pass.
