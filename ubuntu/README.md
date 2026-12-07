# Ubuntu 24.04 setup (migrated from Fedora 44, Dec 2026)

Lists of what was deliberately installed on the old laptop (from `dnf history`, flatpak and $HOME tools).

## 1. apt + flatpak
Preferred: metapac, with group files in the dotfiles at `~/.config/metapac/` (apt + flatpak backends only, snap not managed).
First run `metapac unmanaged` and review it before ever running `metapac clean`, then `metapac sync`.
metapac itself: build it in a container (`cargo install metapac`) and copy the binary to `~/.local/bin`.
Keep snapd installed: the PSI/CKAD proctoring setup may need it. apt.txt / flatpak.txt below are the fallback.

```sh
sudo add-apt-repository -y multiverse && sudo apt update
grep -v '^#' apt.txt | xargs sudo apt install -y
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
xargs flatpak install -y flathub < flatpak.txt
sudo apt install -y linux-generic-hwe-24.04   # newer kernel for Ryzen 7840U / 780M
```

## 2. Host tools outside apt (vendor repos, install scripts, release binaries)
| Tool | How |
|---|---|
| kubectl | pkgs.k8s.io apt repo, latest stable |
| tailscale | `curl -fsSL https://tailscale.com/install.sh \| sh` |
| keyd | build github.com/rvaiya/keyd, then `sudo ln -s ~/.config/keyd /etc/keyd && sudo systemctl enable --now keyd` |
| starship | `curl -sS https://starship.rs/install.sh \| sh` |
| atuin | `curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh \| sh` |
| helix | PPA `maveonair/helix-editor` (apt version is old) |
| yazi, dust | GitHub release binaries |
| crush, gum | Charm apt repo (repo.charm.sh/apt) |
| librewolf | `sudo apt install extrepo && sudo extrepo enable librewolf && sudo apt install librewolf` |
| google-chrome | .deb from google.com/chrome |
| rustdesk | .deb from GitHub releases |
| ROCm | AMD repo, only if needed |

## 2b. Keep the host clean: dev toolchains and agents in containers
Do **not** install language toolchains or agents on the host. Run them in containers (podman,
e.g. distrobox or per-project dev containers) and mount only the folders each one needs
(a single project dir, never all of $HOME, no ~/.ssh unless required).

Goes into containers, not onto the host:
- mise and what it manages: node 24, dotnet sdk (+ `dotnet-ef`), python/uv, rust/cargo
- go toolchain + `gopls`, `delve`, `air`, `tea`, `templ`
- tokei (line counter)
- npm -g tools: `opencode-ai prettier ralph-tui vscode-langservers-extracted workbench-arch-mcp`,
  `@earendil-works/*`, `@olrtg/*`, `@openai/*` (check which are still wanted)
- AI agents (Claude Code, opencode, codex, ...): run inside a container with only the target
  project mounted

## 3. Restore
- `git clone git@github.com:CatalinPlesu/dotfiles.git ~/.config` (after restoring ~/.ssh)
- `git clone git@github.com:CatalinPlesu/scripts.git ~/scripts`
- copy back (from omv catalin/secrets, see its README.txt): `~/.ssh`, `~/.kube/config`, `~/.tea/tea.yml`, `~/.config/systemd/user/*`, `~/.config/alloy/env`, `~/scripts/mcp/.env`
- system: `keyd`, `tailscaled` (`tailscale up`), `podman.socket`
- user: `alloy`, `tailscale-systray`, `podman.socket`, `git-sync.timer`, `manwa-crawl.timer`, `ssh-tunnel`
- `chsh -s /usr/bin/fish`; re-pair Syncthing (phone dcim/pictures, sync2)

## Tried and dropped on Fedora (do not reinstall)
qtile, rofi, pywlroots, xset/xev/xinput, Xephyr, XFCE and GNOME groups, Thunar, sxiv, vapoursynth, video-downloader, Handy, rpm-ostree, uhubctl, cherrytree, zen browser, czkawka, heroic, speedofsound.
