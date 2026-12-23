## MY-OMARCHY

Scripts to take a fresh [Omarchy](https://omarchy.org/) install and turn it into
my working setup — the Arch/Hyprland counterpart to
[`dev`](https://github.com/gabrielforster/dev), which does the same for
Debian/Ubuntu + i3.

The guiding rule: **use what Omarchy already ships wherever it is a good
substitute, and only bring over the things it does not cover.** Omarchy is an
opinionated distro; fighting it means losing its theming, its menus and its
update path. A large part of the old `dev` repo turned out to be unnecessary
here — see [What Omarchy already provides](#what-omarchy-already-provides).

## Layout

- `scripts/` — base installers (packages, terminal, AUR, docker, shell, swap). Run first.
- `after/` — things that depend on `scripts/` (fonts, configs, git, runtimes, CLIs, Hyprland, shell plugins, `ovpn`, AirPods AAC). Run after.
- `files/` — shell plugin and bar layout assets for `after/07-plugins`, the `ovpn` command, and the AirPods AAC script and systemd user unit.
- `run` — orchestrator that iterates over `scripts/` then `after/`.

Both directories are numbered because `run` executes in sorted order and some
steps genuinely depend on earlier ones (`05-cli-tools` needs the Rust toolchain
that `04-mise` installs). The numbers are the dependency order, not decoration.

## Game development

See [Unreal Engine and Blender](game-dev/README.md) for the optional Linux editor, Vulkan checks and Git LFS setup. These steps run separately from `./run`.

## Usage

Run everything:

```sh
./run
```

### Parameters

The runner accepts the same flags as `dev/run` and stops if a step fails.

| Arg                    | Effect                                                                 |
|------------------------|------------------------------------------------------------------------|
| `--dry`                | Dry run. Prints what would execute, prefixed with `[DRY_RUN]:`. No changes made. |
| `--filter <list>`      | Comma separated substrings. Only scripts whose path matches at least one are executed. |
| `--filter-out <list>`  | Comma separated substrings. Scripts whose path matches any of them are skipped. |
| `<filter>`             | Any other positional arg is treated as `--filter`. |

```sh
./run --dry                    # preview the whole run
./run configs,hypr             # sync dotfiles and apply Hyprland settings
./run --filter mise,cli-tools  # runtimes and the CLIs that need them
./run --filter-out after       # base installs only
```

### Prerequisites

`after/02-configs` installs [dotfiles](https://github.com/gabrielforster/dotfiles)
as a bare repository in `~/.dotfiles` with home as its work tree. Dotfiles,
Zsh and Neovim all follow `master`. Run `./run configs` to fast-forward
them again. Git stops on conflicting edits or divergent history. Existing
checkouts must already be on `master` with the expected SSH remotes.
The previous X11 configurations are on `i3`.

A working SSH key must
be registered on GitHub before running it:

```sh
ssh-keygen -t ed25519 -C "rochafrgabriel@gmail.com" -f ~/.ssh/id_ed25519 -N ""
wl-copy < ~/.ssh/id_ed25519.pub    # paste at https://github.com/settings/ssh/new
ssh -T git@github.com              # expect "Hi gabrielforster!"
```

Add the same key a **second** time as a *Signing Key*. Authentication and
signing are separate entries on GitHub, and commits will not show as Verified
without it even though `after/03-git` configures signing correctly.

## What Omarchy already provides

These were all steps in `dev` and are simply gone here. Omarchy's versions are
Wayland-native, themed, and updated with the system.

| `dev` installed | Omarchy equivalent |
|---|---|
| `rofi` | omarchy-menu (`SUPER+SPACE`, rebound to `SUPER+D` — it is also the app launcher) |
| `dunst` | omarchy-shell notifications |
| `flameshot` | `omarchy capture screenshot/region`, with an editor |
| `copyq` | Omarchy clipboard history (`SUPER+CTRL+V`) |
| `picom`, `feh`, `arandr`, `lxappearance`, `nm-applet`, `xss-lock`, `dex` | Hyprland + omarchy-shell natively |
| `i3`, `i3blocks`, `i3status` | Hyprland + the Omarchy bar |
| `asdf` (+ Go, to build it) | `mise`, already installed and used by Omarchy itself |
| `starship`, `eza`, `bat`, `fd`, `ripgrep`, `fzf`, `zoxide`, `tmux`, `neovim`, `docker`, `gh`, `jq` | preinstalled |
| Nerd Fonts from GitHub zips | packaged: `ttf-ubuntu-nerd`, `ttf-ubuntu-mono-nerd`, `ttf-firacode-nerd`, `otf-firamono-nerd`, `ttf-adwaitamono-nerd` |
| neovim built from source | packaged `neovim` is current (0.12.5, the latest stable tag). On Ubuntu the source build existed because apt's was ancient; that reason does not apply here. |
| `xclip` | `wl-clipboard` (`wl-copy` / `wl-paste`) |

Only fonts that are not in any repo are downloaded, by `after/01-fonts`:
**IoskeleyMonoTerm** (the ghostty font) and whatever Nerd Fonts are listed in
its `NERD_FONTS` array.

## Decisions

Where my setup and Omarchy's disagreed, and which won.

| Area | Choice | Why |
|---|---|---|
| Terminal | **ghostty** over Omarchy's foot | Kept my config. Installed via `omarchy install terminal ghostty`, which also sets it as the `xdg-terminal-exec` default — that is why `SUPER+Return` needs no keybinding override. |
| Shell | **zsh** over Omarchy's bash | Kept my modular config. Omarchy's bash config is untouched. |
| Swap | **`vm.swappiness=100`** over Omarchy's 1 | Swap is zram, so compressing idle app memory is usually cheaper than dropping cached files and rereading them from disk. It only matters when RAM is nearly full. Set by `scripts/06-swap`. |
| Runtimes | **mise** over my asdf | Already installed and driving Omarchy's own tooling. asdf-compatible (reads `.tool-versions`). Running both would mean two sets of shims fighting over `PATH`. |
| Neovim | **my config**, Omarchy's **binary** | `~/.config/nvim` is my repo; the packaged nvim stays and updates with the system. |
| Launcher / notifications / screenshots | **Omarchy's** | Wayland-native and themed. rofi/dunst/flameshot are X11 and behave badly under Hyprland. |
| Screenshot saving | **Omasnap with autosave off** | Since 4.5 every capture is written to `~/Pictures/Screenshots` as well as copied. `~/.config/omasnap/omasnap.conf` turns that off: captures go to the clipboard and preview only, and Save keeps one. |
| tmux | **my config** over Omarchy's | Trade-off taken knowingly: loses theme-following colours and the `omarchy menu tmux-keybindings` popup, keeps my prefix and bindings. |
| herdr | **my config** over Omarchy's | Consistency with the tmux choice — mine is `ctrl+b`, Omarchy's mirrors its own `ctrl+space` tmux. |
| starship | **my config** | `STARSHIP_CONFIG` points at `~/.config/zsh/starship.toml`, so zsh uses mine and Omarchy's bash keeps `~/.config/starship.toml`. No conflict. |
| ghostty theme | **Omarchy's dynamic theme** over my static Vesper | Terminal follows `omarchy theme set`. My font/padding/decoration settings layered on top. |
| Commit signing | **SSH** over GPG | The GPG private key is not on this machine, and the SSH key already exists for auth. |
| Global node | **Omarchy's 26.7.0** | Omarchy's `claude`/`codex` run through mise. My versions are installed and selected per-project. |

## i3 → Hyprland keybindings

`~/.config/hypr/bindings.lua` carries this mapping with the reasoning inline. Summary:

**Already identical — nothing bound.** `SUPER+Return`, `SUPER+F` (fullscreen),
`SUPER+arrows` (focus) and every `XF86`
media/brightness key.

**Shared workspaces, not per monitor.** Omarchy 4.5 gave every monitor its own
workspaces 1-10 (each monitor owns a block of ids: laptop 1-10, external
11-20, …) with no switch to turn it off. `~/.config/hypr/workspaces.lua` puts back
the i3 behaviour: `SUPER+1..0` / `SUPER+Shift+1..0` address one global set of
workspaces, `SUPER+Tab` / `SUPER+scroll` walk every workspace (`e+1`), and the
module's per-monitor renumbering is replaced by one that folds any workspace
past 10 (leftovers like the external monitor's 11-20) back into 1-10. It replaces `o.workspaces.*` in place,
so the bar's workspace widget follows along. Remove `require("hypr.workspaces")`
from `~/.config/hypr/hyprland.lua` to go back to per-monitor workspaces.

**Tiling as before 4.5.** Diffing `omarchy-settings` 4.0.6 against 4.5.0, the
layout itself is unchanged (dwindle, `preserve_split`, `force_split = 2`, same
gaps and borders). What changed around it is undone by `~/.config/hypr/tiling.lua`
and the unbound layout keys:

- `resize_on_border` went `false` → `true`, with an 8px extended grab area, so
  every border between tiles became a drag handle. Back off.
- The scratchpad lost its vertical slide animation. Back on.
- `SUPER+L` became a three-way cycle dwindle → scrolling → **floating** (which
  floats every window, makes the workspace click-to-focus and adds titlebars),
  and the choice is saved per workspace in
  `~/.local/state/omarchy/workspace-layouts/`. Layout switching is gone
  altogether: `SUPER+L`, `SUPER+ALT+L` and `XF86Display` are unbound, so every
  workspace stays dwindle. `after/06-hypr` deletes the saved layouts of
  workspaces 1–6 and 10 so they start in dwindle again.

Remove `require("hypr.tiling")` from `~/.config/hypr/hyprland.lua` to go back
to 4.5's border resizing.

**Rebound, displacing an Omarchy default:**

| Key | Now | Was, and where it went |
|---|---|---|
| `SUPER+SPACE` | focus tiling/floating toggle | Omarchy menu → moved to `SUPER+D` |
| `SUPER+D` | Omarchy menu | *(was unbound)* |
| `SUPER+P` | screenshot region | Pseudo window → **dropped** |
| `SUPER+Shift+P` | OCR region to clipboard | Google Photos webapp → **dropped** |
| `SUPER+Shift+SPACE` | float toggle | toggle top bar → moved to `SUPER+T` |
| `SUPER+T` | toggle top bar | float toggle → moved to `SUPER+Shift+SPACE` |
| `SUPER+Shift+C` / `+R` | reload config | Calendar webapp → **dropped** |
| `SUPER+Shift+E` | system menu (exit) | Email webapp → **dropped** |
| `SUPER+Shift+X` | lock | X webapp → **dropped** |
| `SUPER+Shift+O` | OBS | Obsidian webapp → **dropped** |
| `SUPER+Shift+Q` | close window | Calculator (new in 4.5) → still on `XF86Calculator` |
| `SUPER+V` | next window opens below (dwindle preselect) | universal paste → `CTRL+V` |
| `SUPER+Shift+arrows` | move window, i3-style (the layout reshapes) | swap with the neighbour → **dropped** |

**Added on free keys:** `SUPER+N` (file manager),
`SUPER+E` (toggle split), `SUPER+H` (next window opens right),
`SUPER+Shift+V` (clipboard history), `SUPER+R`
(resize submap, same `j`/`k`/`l`/`ç` keys as i3).

A preselect (`SUPER+H` / `SUPER+V`) applies to the next window only. While
one is pending, the focused window gets a thick bar on the side where the next
window will open, like i3's split indicator. Hyprland draws one border width
all round, so the bar comes from a small shell plugin,
`files/omarchy/plugins/io.github.gabrielforster.preselect-edge`, which
`after/07-plugins` installs and enables. It follows focus and moves, and goes
away when the next tiled window opens. Without a preselect, a new window
splits the focused one along its longer side, to the right or below.

**Not ported:**

- `$mod+a` focus parent — dwindle has no focusable parent container.
- `$mod+s` stacking, `$mod+w` tabbed — dwindle has no such layouts. The real
  equivalent is window groups: `SUPER+G` toggles grouping and draws a tab bar,
  `SUPER+CTRL+←/→` moves within the group.

i3 had separate reload (`$mod+Shift+c`) and restart (`$mod+Shift+r`); in
Hyprland these are one operation, so both keys are bound to it.

## Caveats

On first install, files that collide with dotfiles are moved under
`~/.local/state/my-omarchy/backups/` before checkout. Machine-specific
monitor settings stay in place. Edit shared configs in dotfiles. Commit
Zsh and Neovim changes in their own repositories, then update the gitlinks
in dotfiles. The installer follows each submodule’s current `master` tip.

**The herdr Claude integration lives outside this repo.** `after/05-cli-tools`
runs `herdr integration install claude`, which writes
`~/.claude/hooks/herdr-agent-state.sh` and registers it as a `SessionStart`
hook in `~/.claude/settings.json` — neither file is tracked here. The hook
reports Claude's session id to herdr; without it `[session]
resume_agents_on_restore` has nothing to resume and a server restart brings the
pane layout back as bare shells. Re-run `after/05-cli-tools` (or
`herdr integration install claude`) after a herdr update to refresh the hook
version; `herdr integration status` shows whether it is current.

## Scripts in `~/.config/scripts/`

Deployed to `~/.config/scripts/`; `display-mirror` and `display-extend` are also symlinked into `~/.local/bin` so they are on `PATH`.

| Script | Purpose |
|---|---|
| `tmux-sessionizer.sh` | fzf project picker → tmux session. Scans `~/Work`, `~/Work/*`, `~/Projects`, `~/.config`. |
| `herdr-sessionizer.sh` | Same picker → herdr workspace. Focuses by `label` if it exists, else creates with `--cwd --label --focus`. |
| `herdr-focus-blocked.sh` | Cycles focus through agents waiting on you: `blocked` first, then `done` with an unseen completion (focusing marks it seen). Bound to `prefix+shift+o`. |
| `herdr-new-worktree.sh` | Popup on `prefix+shift+g` (replacing herdr's built-in worktree dialog): asks for a branch name, creates the worktree with `--focus`, then focuses it again — on herdr 0.9 the built-in dialog leaves the attached client on the old workspace about half the time. `prefix+shift+d` removes a worktree, so closing a workspace moves to `prefix+d`. |
| `hypr-focus-mode-toggle.sh` | i3's `focus mode_toggle` — Hyprland has no equivalent, so this walks the client list. Bound to `SUPER+SPACE`. |
| `discord-mic-mute.sh` | `1`/`0` mutes or unmutes only Discord's mic stream in PipeWire, leaving the mic itself live. `F9` holds it around push-to-talk dictation, so Superwhisper hears you and the Discord call does not. |
| `display-mirror.sh` / `display-extend.sh` | Mirror the laptop display onto the first external monitor, or go back to extended. Wrappers over Omarchy's `omarchy-hyprland-monitor-internal-mirror on/off` (also toggled by `SUPER+CTRL+ALT+Delete`). |

## Notes on Omarchy defaults worth knowing

**Some windows are slightly transparent out of the box.** Since Omarchy 4.5
apps are opaque by default, but terminals, Nautilus, 1Password and Omawrite get
`opacity = "0.985 0.96"` (active, inactive) through `o.transparent_window` in
`/usr/share/omarchy/default/hypr/windows.lua`. It is a *window rule*, not a
global setting — `decoration:inactive_opacity` reads `1.0`, so checking that
option suggests nothing is transparent. `after/06-hypr` runs
`omarchy hyprland window transparency opaque` (also under Appearance → Window
Transparency) to make those solid too. `SUPER+BACKSPACE` toggles it per window
without any config change.

## Secure Boot

`./secureboot` sets up Secure Boot with custom keys while keeping the Windows
dual-boot working, following
[omarchy#2296](https://github.com/omacom/omarchy/discussions/2296).

It is **not** part of `./run` — `run` only walks `scripts/` and `after/`, and
this lives at the repo root so a full run can never trigger it by accident.

It cannot finish in one pass. Enrolling custom keys requires the firmware to be
in **Setup Mode**, which means clearing the UEFI keys from the BIOS by hand. The
script reads `SetupMode` straight out of efivars and stops with vendor-specific
instructions when it is not enabled, rather than failing halfway through.

Four deviations from the guide, all deliberate:

- The guide prints a full `HOOKS=` line to paste into `/etc/mkinitcpio.conf`.
  That line is the **udev** initramfs flavour (`udev`, `keymap`, `consolefont`);
  this machine runs the **systemd** flavour (`systemd`, `sd-vconsole`). Pasting
  it verbatim swaps the initramfs init system and risks an unbootable system for
  reasons that have nothing to do with Secure Boot. The script appends only
  `btrfs-overlayfs` to whatever `HOOKS=` line is already there, and backs the
  file up first.
- `enroll-keys` is always run with `-m`. This machine has a
  `Windows Boot Manager` EFI entry, and Windows' loader is signed by Microsoft —
  enrolling without `-m` drops Microsoft's keys and makes Windows unbootable.
- Limine's own BLAKE2b verification (`ENABLE_VERIFICATION`) is turned off before
  the images are built. Limine records a hash of each boot file when mkinitcpio
  builds it, but sbctl signs those files *afterwards*, which changes them and
  invalidates the hash — producing `Blake2b hash for URI ... does not match!` at
  every boot, and recurring on every kernel update because the same race repeats.
  Secure Boot already verifies the UKI against the enrolled keys, so the BLAKE2b
  check is redundant.
- `ENABLE_LIMINE_FALLBACK=no` is pinned, and **signing runs last**, after
  `limine-update`. `limine-update` calls `limine-install`, which reinstalls
  `/boot/EFI/BOOT/BOOTX64.EFI` *unsigned* on every run — limine's own config
  file documents this ("the default fallback is not signed automatically by
  limine-update for some reason"). Signing before `limine-update` therefore
  produces a silently un-signed fallback loader. Anything that rewrites the ESP
  has to happen before the signing step, never after.

### Out-of-tree kernel modules

With Secure Boot on, the kernel boots with `lockdown=integrity` and refuses
unsigned modules (`Lockdown: modprobe: unsigned module loading is restricted`).
`*-dkms` packages build unsigned modules on the machine, so use Omarchy's
prebuilt `linux-omarchy-*` module packages instead. This bit the OBS virtual
camera: `v4l2loopback-dkms` never loaded, and OBS only reported "Starting the
output failed". `scripts/01-packages` installs `linux-omarchy-v4l2loopback`
and removes the DKMS package if it is there.

### Windows in the boot menu

Not covered by [omarchy#2296][sb-guide]: the guide gets Windows *booting* under
Secure Boot (via `enroll-keys -m`), but says nothing about getting it back into
the Limine menu, which is a separate problem with a separate cause.

`FIND_BOOTLOADERS` only scans the Limine ESP. When Windows sits on its own ESP —
often a different disk entirely — Limine cannot generate an entry for it and
Windows silently vanishes from the menu. The script detects this and prints the
entry to add, reading the GUID out of the Windows EFI boot entry rather than
scanning for unmounted vfat partitions (that also matches USB installers):

```
/Windows
comment: order-priority=20
protocol: efi
path: guid(<windows-esp-guid>):/EFI/Microsoft/Boot/bootmgfw.efi
```

Deliberately no `#hash` on that entry — the file belongs to Windows and changes
on its update schedule. Secure Boot still validates it through the enrolled
Microsoft keys. Re-add the entry if a future `limine-update` drops it.

**Recovery:** if the machine will not boot after enabling Secure Boot, disable
Secure Boot in the BIOS. Nothing the script does is destructive to the installed
system. Know how to reach your BIOS before starting. The enrolled keys survive
turning Secure Boot off, so a retry does not mean redoing Setup Mode.

### Full sequence

Adapted from [omarchy#2296 — Secure Boot with dual-boot Windows][sb-guide],
which is the reference for this whole section. Its prerequisites are assumed
here: a UEFI system with Secure Boot support, access to the BIOS setup, Omarchy
installed with the Limine bootloader, and admin rights on **both** operating
systems.

The BIOS steps cannot be scripted. Wording is for a Gigabyte/AMI board.

1. `sudo systemctl reboot --firmware-setup` — confirm CSM is **disabled**, set
   Secure Boot Mode to **Custom**, then Key Management → **Clear Secure Boot
   Keys**. Leave Secure Boot itself **off**. Save.
2. `sudo sbctl status` — must read `Setup Mode: Enabled`.
3. `./secureboot` — installs sbctl, patches HOOKS, rebuilds boot images,
   creates and enrolls keys, signs everything. `sbctl verify` must end with **no
   `✗` lines**; stop and fix before continuing if any appear.
4. `sudo systemctl reboot` — then `sudo sbctl status` must read
   `Setup Mode: Disabled`. Some firmware (this board included) does not clear
   the Setup Mode variable until a reboot, so it can still read `Enabled`
   immediately after enrolling even though the keys took. This split reboot
   separates "the firmware accepted the keys" from "it boots with enforcement
   on".
5. `sudo systemctl reboot --firmware-setup` — set Secure Boot **Enabled**, leave
   the mode on Custom. Do **not** touch "Restore Factory Keys"; that wipes the
   enrolled keys.
6. Verify `sbctl status` shows `Secure Boot: ✓ Enabled`, then boot Windows once.

**Windows is never signed by this process.** It lives on its own ESP that is not
mounted here, so `sbctl verify` only covers Limine and the Omarchy UKI under
`/boot`. Windows keeps booting purely because `-m` put Microsoft's keys in `db`.

[sb-guide]: https://github.com/omacom/omarchy/discussions/2296

**Status on this machine:** completed. `bootctl` reports
`Secure Boot: enabled (user)` — "user" meaning custom enrolled keys rather than
vendor defaults — with `SecureBoot=1`, `SetupMode=0`, and the Windows entry
intact.

## Shell plugins and the bar

The bar, notifications and overlays all run inside one Quickshell process
(`omarchy-shell`). `~/.config/omarchy/shell.json` hot-reloads on save, so
layout changes need no restart.

`after/07-plugins` installs these third-party widgets and places them in the
bar's right section:

| Plugin | Source |
|---|---|
| `network-devices.plugin` | [intrepid-developer/omarchy-network-devices](https://github.com/intrepid-developer/omarchy-network-devices) |
| `techywilbur.pomodoro` | [techywilbur/omarchy-pomodoro](https://github.com/techywilbur/omarchy-pomodoro) |
| `io.github.thisisgm.omapods` | [thisisgm/omarchy-pods](https://github.com/thisisgm/omarchy-pods) |
| `izeesoft.omarchy-phone` | [AdamMusa/omarchy-phone](https://github.com/AdamMusa/omarchy-phone) |
| `cristianocorsi.countdown` | [CristianoCorsi/omarchy-countdown](https://github.com/CristianoCorsi/omarchy-countdown) |
| `io.github.kvm404.laser-pointer` | [kvm404/omarchy-laser-pointer](https://github.com/kvm404/omarchy-laser-pointer) |

**shell.json is not copied wholesale.** Doing so would freeze Omarchy's
defaults for every other part of the bar — the same trap as the ghostty config,
but worse, since Omarchy adds bar widgets between releases. Instead
`files/omarchy/bar-layout.jq` splices the personal widgets in after
`omarchy.tray` and moves `omarchy.monitor` to the end, leaving the rest of the
file exactly as Omarchy ships it. It strips any existing copies first, so
re-running is a no-op — verified both ways: applied to the stock default it
reproduces this layout exactly, and applied to an already-configured file it
changes nothing.

Plugins are installed with `omarchy plugin add <url> --yes`, deliberately
without `--enable`, because placement is the jq step's job.

## AirPods playback

LibrePods can override WirePlumber’s saved codec on reconnect. The
`airpods-aac.service` user service checks playback at startup and whenever
LibrePods logs `A2DP profile activated`. It uses `pactl` and `jq` to select AAC
when available, leaving microphone mode and other devices alone.

Run `./run --filter airpods-aac` to install or update the service. For a
different pair, find the card with `pactl list short cards` and update
`card` in [files/bin/airpods-aac](files/bin/airpods-aac) before installing.

Check it with `systemctl --user status airpods-aac.service`. To stop it and
disable it at login, run `systemctl --user disable --now airpods-aac.service`.

## VPN from the terminal

`after/08-ovpn` installs `ovpn`, which drives the same NetworkManager profiles
as the `dimitar.openvpn` bar widget, so a VPN can be switched over SSH:

```sh
ovpn              # list profiles, * = connected
ovpn up <name>    # connect, replacing any active VPN; part of a name is enough
ovpn down         # disconnect
ssh -t <host> ovpn up <name>
```

Profiles and credentials stay in NetworkManager; none belong in this repo.
NetworkManager makes SSH sessions authenticate, so `ovpn` uses `sudo` there,
and `ssh` needs `-t` for the password prompt.

## TODO

- Nothing outstanding.
