# macOS configuration with nix-darwin and Home Manager

This repo declares macOS settings, packages and app configuration for the `macOS` Apple Silicon
host and the `kaktus` user. CLI tools and some GUI apps come from nixpkgs; most GUI apps come from
Homebrew casks. The colour scheme is mostly Catppuccin Mocha.

<img width="1280" alt="Desktop screenshot" src="https://github.com/user-attachments/assets/af7b3e24-d8a4-4f94-a0cc-d9816baee0b7" />

## Where things live

| Path | Purpose |
|---|---|
| `flake.nix`, `flake.lock` | Pinned nixpkgs, unstable, nix-darwin, Home Manager and nix-homebrew inputs; `macOS` host |
| `darwin-settings.nix` | macOS defaults, fonts, Nix GC, Touch ID and Control Center activation |
| `brew-pkgs.nix` | Homebrew taps, formulae, casks and App Store apps |
| `home/codexbar.nix` | Enables Claude, Antigravity, OpenCode and Codex; uses `agy` for app-free Antigravity refresh and includes local OpenCode costs in Codex history without storing credentials in Nix |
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
  Karabiner, KiCad, Inkscape, Arduino IDE, Qalculate Qt, FreeCAD and OBS. Subsequent in-app changes are
  local; copy desired settings back into `dotfiles/apps/` (or `dotfiles/Karabiner/`) to keep them.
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

- **qutebrowser:** The app is the installed Homebrew cask; `home/qutebrowser.nix` manages its
  settings with `programs.qutebrowser.package = null`. Its `,m` shortcut uses Nix's `mpv`.
  On this Mac qutebrowser is installed and works. A fresh Mac needs a separate, trusted app
  installer: Homebrew currently disables this cask, and the nixpkgs package is not used here.
- **Claude Code:** The `claude-code` cask supplies the CLI (`package = null`). With
  `mutableSettings`, the values in `home/claude-code.nix` are merged into a writable
  `~/.claude/settings.json` on every switch; other settings changed in the app are kept.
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
- **Launch and activation:** Home Manager starts CodexBar, Maccy, Vorssaint and WhatsApp at login; Loop
  starts itself. The wallpaper and Control Center/keyboard shortcuts are applied on activation.

### Disabled Homebrew casks on a fresh Mac

`gstreamer-runtime` and `qutebrowser` are still listed because they are installed
on this Mac, but Homebrew disables their casks after Gatekeeper checks. A fresh `brew bundle` may
stop on them. Temporarily omit those entries for the first switch, then obtain installers from
trusted sources (gstreamer.freedesktop.org for GStreamer, and a verified
qutebrowser upstream release or a trusted copy of the existing app). Do not disable Gatekeeper
system-wide. `uvtools` is also disabled but is **not** in the cask list; install it separately if
needed. This repo does not provide a reproducible fresh-Mac qutebrowser install.

## Setting up a new Mac

1. Install the Command Line Tools and Rosetta: `xcode-select --install` and
   `softwareupdate --install-rosetta --agree-to-license`. Install Nix with flakes enabled.
2. Clone this repo to `~/Documents/nix` under the `kaktus` account. Sign in to the App Store
   before activating, otherwise `masApps` may fail. Temporarily omit disabled casks as above.
3. Restore private data from a trusted backup, **never from this public repo**: the required SSH
   keys and `known_hosts` to `~/.ssh/` with appropriate private-key permissions; VNC passwords to
   `~/.vnc/`; and any other local-only secret files. Verify the backup independently; this repo
   cannot restore these values.
4. First switch: `sudo nix run nix-darwin -- switch --flake ~/Documents/nix#macOS`. Subsequent
   switches use `re`. `nix-homebrew` installs Homebrew itself on a fresh Mac.
5. Copy any needed `extraApps/` installers and sources from a trusted backup. That directory is
   ignored by Git and is not a complete, reproducible installer archive.

The local vendor-installed apps without a verified package source in this flake include QuPath,
CHITUBOX Basic (resin slicer for the Saturn 4 Ultra 16K and Photon Mono 4; the Homebrew cask is
stuck at 1.4.1), STM32CubeMX and STM32CubeProgrammer. Install these separately from their vendors
(the Apple Silicon builds where they exist). Home Manager exports
`STM32_PRG_PATH` for the existing STM32CubeProgrammer install path; it does not install the vendor
suite. Game installations managed by Steam and other launchers are not restored by Nix.

After the switch, complete the steps macOS or third-party apps cannot do declaratively:

- Grant Accessibility, Input Monitoring, Full Disk Access and App Management permissions where
  prompted for kitty, Karabiner, Loop, Maccy and Vorssaint. Kitty is ad-hoc signed, so permissions
  may need to be granted again after updates. Approve Karabiner-Elements and macFUSE extensions in
  System Settings, then restart if requested.
- Turn on FileVault, sign in to iCloud, set up Focus modes/notifications, add WireGuard tunnels
  and join Wi-Fi networks.
- Install KiCad PCM plugins and personal libraries and sign in to Steam. Supply any
  disabled-cask apps and other `extraApps/` tools you need manually.
