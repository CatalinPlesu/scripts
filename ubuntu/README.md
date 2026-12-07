# Ubuntu 24.04 setup (migrated from Fedora 44, Dec 2026)

Lists of what was deliberately installed on the old laptop (from `dnf history`, flatpak and $HOME tools).

## 1. apt + flatpak
```sh
sudo add-apt-repository -y multiverse && sudo apt update
grep -v '^#' apt.txt | xargs sudo apt install -y
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
xargs flatpak install -y flathub < flatpak.txt
sudo apt install -y linux-generic-hwe-24.04   # newer kernel for Ryzen 7840U / 780M
```

## 2. Vendor repos / install scripts (not in Ubuntu apt, or too old there)
| Tool | How |
|---|---|
| kubectl | pkgs.k8s.io apt repo, pin to the CKAD exam version |
| tailscale | `curl -fsSL https://tailscale.com/install.sh \| sh` |
| keyd | build github.com/rvaiya/keyd, then `sudo ln -s ~/.config/keyd /etc/keyd && sudo systemctl enable --now keyd` |
| starship | `curl -sS https://starship.rs/install.sh \| sh` |
| atuin | `curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh \| sh` |
| helix | PPA `maveonair/helix-editor` (apt version is old) |
| yazi | GitHub release binary |
| dust | `cargo install du-dust` |
| rustup / cargo | `curl https://sh.rustup.rs -sSf \| sh` |
| uv | `curl -LsSf https://astral.sh/uv/install.sh \| sh` |
| mise | `curl https://mise.run \| sh`, then `mise install` (config in dotfiles) |
| node 24 | `mise use -g node@24` |
| dotnet sdk | `mise use -g dotnet@10` (or Microsoft apt repo) |
| gopls, delve | `go install golang.org/x/tools/gopls@latest github.com/go-delve/delve/cmd/dlv@latest` |
| air, tea, templ | `go install github.com/air-verse/air@latest code.gitea.io/tea@latest github.com/a-h/templ/cmd/templ@latest` |
| crush, gum | Charm apt repo (repo.charm.sh/apt) |
| librewolf | `sudo apt install extrepo && sudo extrepo enable librewolf && sudo apt install librewolf` |
| google-chrome | .deb from google.com/chrome |
| chromium | snap |
| rustdesk | .deb from GitHub releases |
| Claude Code | native installer |
| dotnet-ef | `dotnet tool install -g dotnet-ef` |
| ROCm | AMD repo, only if needed |

npm -g (check which are still wanted): `opencode-ai prettier ralph-tui vscode-langservers-extracted workbench-arch-mcp`, plus `@earendil-works/*`, `@olrtg/*`, `@openai/*`.

## 3. Restore
- `git clone git@github.com:CatalinPlesu/dotfiles.git ~/.config` (after restoring ~/.ssh)
- `git clone git@github.com:CatalinPlesu/scripts.git ~/scripts`
- copy back: `~/.ssh`, `~/.kube/config`, `~/.tea/tea.yml`, `~/.config/systemd/user/*`, `~/.config/alloy/env`, `~/scripts/mcp/.env`
- system: `keyd`, `tailscaled` (`tailscale up`), `podman.socket`
- user: `alloy`, `tailscale-systray`, `podman.socket`, `git-sync.timer`, `manwa-crawl.timer`, `ssh-tunnel`
- `chsh -s /usr/bin/fish`; re-pair Syncthing (phone dcim/pictures, sync2)

## Tried and dropped on Fedora (do not reinstall)
qtile, rofi, pywlroots, xset/xev/xinput, Xephyr, XFCE and GNOME groups, Thunar, sxiv, vapoursynth, video-downloader, Handy, rpm-ostree, cherrytree.
