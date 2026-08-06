#!/usr/bin/env bash

set -Eeuo pipefail

readonly REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
readonly MIN_NVIM_VERSION="0.11.0"

INSTALL_PACKAGES=true
INSTALL_PLUGINS=true
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Install the dotfiles on a supported Linux distribution.

Options:
  --skip-packages  Do not install operating-system packages
  --skip-plugins   Do not bootstrap tmux or Neovim plugins
  --dry-run        Print filesystem changes without applying them
  -h, --help       Show this help

Supported package-manager families:
  Debian/Ubuntu (apt), Fedora (dnf), RHEL/Rocky/AlmaLinux (dnf or yum)
EOF
}

log() {
  printf '[config] %s\n' "$*"
}

die() {
  printf '[config] error: %s\n' "$*" >&2
  exit 1
}

run() {
  if "$DRY_RUN"; then
    printf '[dry-run]'
    printf ' %q' "$@"
    printf '\n'
    return 0
  fi
  "$@"
}

run_as_root() {
  if (( EUID == 0 )); then
    run "$@"
  elif command -v sudo >/dev/null 2>&1; then
    run sudo "$@"
  else
    die "installing packages requires root privileges or sudo"
  fi
}

version_at_least() {
  local current="$1"
  local required="$2"
  [[ "$(printf '%s\n%s\n' "$required" "$current" | sort -V | head -n 1)" == "$required" ]]
}

install_packages() {
  local -a packages

  if command -v apt-get >/dev/null 2>&1; then
    packages=(
      git curl ca-certificates tmux neovim btop ripgrep fd-find
      build-essential unzip nodejs npm imagemagick pandoc
      python3 python3-venv golang-go
    )
    log "installing Debian/Ubuntu packages"
    run_as_root apt-get update
    run_as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y "${packages[@]}"
    return
  fi

  local rpm_manager=""
  if command -v dnf >/dev/null 2>&1; then
    rpm_manager="dnf"
  elif command -v yum >/dev/null 2>&1; then
    rpm_manager="yum"
  fi

  if [[ -n "$rpm_manager" ]]; then
    # Modern CLI packages are supplied by EPEL on most RHEL-compatible hosts.
    # Installing epel-release is harmless on systems where it is already enabled.
    if [[ -r /etc/os-release ]]; then
      # shellcheck disable=SC1091
      . /etc/os-release
      if [[ " ${ID:-} ${ID_LIKE:-} " == *" rhel "* ]] && ! "$rpm_manager" repolist 2>/dev/null | grep -qi epel; then
        log "enabling EPEL for RHEL-family packages"
        run_as_root "$rpm_manager" install -y epel-release || die \
          "EPEL is required; enable it for this RHEL release, then rerun the installer"
      fi
    fi

    packages=(
      git curl ca-certificates tmux neovim btop ripgrep fd-find
      gcc gcc-c++ make unzip nodejs npm ImageMagick pandoc
      python3 golang
    )
    log "installing Fedora/RHEL-family packages"
    run_as_root "$rpm_manager" install -y "${packages[@]}"
    return
  fi

  die "unsupported package manager; install the prerequisites listed in README.md and rerun with --skip-packages"
}

backup_path() {
  local path="$1"
  local backup="${path}.pre-config.$(date +%Y%m%d%H%M%S)"
  log "preserving $path as $backup"
  run mv -- "$path" "$backup"
}

link_config() {
  local source="$1"
  local target="$2"

  run mkdir -p -- "$(dirname -- "$target")"

  if [[ -L "$target" ]] && [[ "$(readlink -- "$target")" == "$source" ]]; then
    log "$target is already linked"
    return
  fi

  if [[ -e "$target" || -L "$target" ]]; then
    backup_path "$target"
  fi

  log "linking $target -> $source"
  run ln -s -- "$source" "$target"
}

ensure_local_bin_on_path() {
  local profile="$HOME/.profile"
  local marker='# Added by config/install.sh'

  export PATH="$HOME/.local/bin:$PATH"

  if [[ -f "$profile" ]] && grep -Fq "$marker" "$profile"; then
    return
  fi

  log "adding ~/.local/bin to PATH in $profile"
  if "$DRY_RUN"; then
    printf '[dry-run] append managed PATH block to %q\n' "$profile"
    return
  fi

  {
    printf '\n%s\n' "$marker"
    printf 'if [ -d "$HOME/.local/bin" ]; then\n'
    printf '  PATH="$HOME/.local/bin:$PATH"\n'
    printf 'fi\n'
  } >> "$profile"
}

install_portable_nvim_if_needed() {
  local current="0.0.0"
  if command -v nvim >/dev/null 2>&1; then
    current="$(nvim --version | sed -nE '1s/^NVIM v([0-9]+\.[0-9]+\.[0-9]+).*/\1/p')"
  fi

  if version_at_least "$current" "$MIN_NVIM_VERSION"; then
    log "Neovim $current satisfies the $MIN_NVIM_VERSION minimum"
    return
  fi

  local machine archive_arch
  machine="$(uname -m)"
  case "$machine" in
    x86_64|amd64) archive_arch="x86_64" ;;
    aarch64|arm64) archive_arch="arm64" ;;
    *) die "Neovim $MIN_NVIM_VERSION+ is required; no portable build is configured for $machine" ;;
  esac

  local archive="nvim-linux-${archive_arch}.tar.gz"
  local extracted="nvim-linux-${archive_arch}"
  local destination="$HOME/.local/opt/$extracted"

  log "installing the official stable Neovim build for $archive_arch"
  if "$DRY_RUN"; then
    printf '[dry-run] download and extract %s into %q\n' \
      "https://github.com/neovim/neovim/releases/latest/download/$archive" "$destination"
    return
  fi

  local temp_dir
  temp_dir="$(mktemp -d "${TMPDIR:-/tmp}/config-nvim.XXXXXX")"
  curl -fL --retry 3 -o "$temp_dir/$archive" \
    "https://github.com/neovim/neovim/releases/latest/download/$archive"
  tar -xzf "$temp_dir/$archive" -C "$temp_dir"
  mkdir -p -- "$HOME/.local/opt" "$HOME/.local/bin"
  if [[ -e "$destination" ]]; then
    backup_path "$destination"
  fi
  mv -- "$temp_dir/$extracted" "$destination"
  link_config "$destination/bin/nvim" "$HOME/.local/bin/nvim"
  rm -rf -- "$temp_dir"
}

install_fd_alias() {
  if command -v fd >/dev/null 2>&1; then
    return
  fi
  if command -v fdfind >/dev/null 2>&1; then
    link_config "$(command -v fdfind)" "$HOME/.local/bin/fd"
  fi
}

install_tpm() {
  local tpm_dir="$HOME/.tmux/plugins/tpm"
  if [[ -d "$tpm_dir/.git" ]]; then
    log "TPM is already installed"
    return
  fi
  if [[ -e "$tpm_dir" ]]; then
    backup_path "$tpm_dir"
  fi
  run mkdir -p -- "$(dirname -- "$tpm_dir")"
  run git clone --depth 1 https://github.com/tmux-plugins/tpm "$tpm_dir"
}

bootstrap_plugins() {
  command -v git >/dev/null 2>&1 || die "git is required to install plugins"
  command -v tmux >/dev/null 2>&1 || die "tmux is required to install plugins"
  command -v nvim >/dev/null 2>&1 || die "Neovim is required to install plugins"

  install_tpm

  if "$DRY_RUN"; then
    log "would install tmux and Neovim plugins"
    return
  fi

  local socket="config-install-$$"
  tmux -L "$socket" -f "$HOME/.tmux.conf" new-session -d -s config-install
  tmux -L "$socket" run-shell "$HOME/.tmux/plugins/tpm/bin/install_plugins"
  tmux -L "$socket" kill-server

  nvim --headless "+Lazy! restore" +qa
  nvim --headless "+TSUpdateSync lua vim vimdoc markdown markdown_inline" +qa

  local mason_root="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/mason/packages"
  local -a mason_packages=(
    lua-language-server pyright gopls typescript-language-server
  )
  local -a missing_packages=()
  local package
  for package in "${mason_packages[@]}"; do
    if [[ ! -d "$mason_root/$package" ]]; then
      missing_packages+=("$package")
    fi
  done

  if (( ${#missing_packages[@]} > 0 )); then
    nvim --headless "+MasonInstall ${missing_packages[*]}" +qa
  else
    log "Mason language servers are already installed"
  fi
}

for arg in "$@"; do
  case "$arg" in
    --skip-packages) INSTALL_PACKAGES=false ;;
    --skip-plugins) INSTALL_PLUGINS=false ;;
    --dry-run) DRY_RUN=true ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown option: $arg" ;;
  esac
done

if [[ "$(uname -s)" != "Linux" ]]; then
  die "this installer currently supports Linux hosts"
fi

if "$INSTALL_PACKAGES"; then
  install_packages
fi

run mkdir -p -- "$HOME/.local/bin"
ensure_local_bin_on_path
install_portable_nvim_if_needed
install_fd_alias

link_config "$REPO_DIR/.tmux.conf" "$HOME/.tmux.conf"
link_config "$REPO_DIR/nvim" "$HOME/.config/nvim"
link_config "$REPO_DIR/btop/btop" "$HOME/.config/btop"
link_config "$REPO_DIR/alacritty/alacritty" "$HOME/.config/alacritty"

if "$INSTALL_PLUGINS"; then
  bootstrap_plugins
fi

log "installation complete; start a new login shell to refresh PATH"
