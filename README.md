# Portable Linux configuration

This repository contains the tmux, Neovim, btop, and Alacritty configuration.
`install.sh` installs their dependencies, creates recoverable backups of existing
configuration, links the files from this checkout, and bootstraps plugins.

## Supported systems

The installer recognizes these package-manager families:

- Debian and Ubuntu through `apt-get`
- Fedora through `dnf`
- RHEL, Rocky Linux, and AlmaLinux through `dnf` or `yum`

RHEL-family releases generally obtain Neovim, btop, ripgrep, and fd from EPEL.
The installer enables `epel-release` when necessary and stops with an actionable
message if the host requires EPEL to be enabled manually.

The Neovim configuration requires Neovim 0.11 or newer. If the distro package is
older, the installer places the official stable Linux build under
`~/.local/opt` and links it from `~/.local/bin`. Both x86-64 and ARM64 are
supported.

## Install

```sh
git clone git@github.com:knoahlr/config.git ~/config
cd ~/config
./install.sh
```

The script is idempotent. Existing files that are not already the correct links
are moved beside the original with a `.pre-config.<timestamp>` suffix.

Useful options:

```sh
./install.sh --dry-run
./install.sh --skip-packages
./install.sh --skip-plugins
```

The package installation includes Git, tmux, Neovim, btop, ripgrep, fd, a C/C++
toolchain, Node.js/npm, Go, Python, ImageMagick, and Pandoc. These support the
configured Telescope native extension, Mason language servers, Markdown tools,
and terminal image rendering. PDF export additionally requires `xelatex`, which
is intentionally left optional because TeX distributions are large.

## Linked paths

| Configuration | Destination |
| --- | --- |
| tmux | `~/.tmux.conf` |
| Neovim | `~/.config/nvim` |
| btop | `~/.config/btop` |
| Alacritty | `~/.config/alacritty` |

Ubuntu packages fd as the `fdfind` executable. The installer creates a local
`fd` compatibility link when needed; Fedora and RHEL-family systems use their
native `fd` executable unchanged.
