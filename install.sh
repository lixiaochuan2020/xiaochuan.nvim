#!/usr/bin/env bash
#
# install.sh - reproducible Neovim environment, no root required.
#
#   git clone <this repo> ~/xiaochuan.nvim && cd ~/xiaochuan.nvim && ./install.sh
#
# What it does (each step is idempotent, re-run any time):
#   1. Downloads a pinned Neovim release into $PREFIX (default ~/.local) and links
#      $PREFIX/bin/nvim. Picks the "old glibc" build automatically on older Linux.
#   2. Downloads ripgrep and fd (static binaries) if they are not on PATH.
#   3. Symlinks this repo to ~/.config/<appname> (default: nvim).
#   4. Installs every plugin at the exact commit recorded in lazy-lock.json.
#   5. Installs language servers / formatters (Mason), tree-sitter parsers and the
#      completion engine's binary, so the editor also works offline afterwards.
#
# Nothing outside $PREFIX, ~/.config/<appname>, ~/.local/share/<appname>,
# ~/.local/state/<appname> and ~/.cache/<appname> is touched.

set -euo pipefail

# ---------------------------------------------------------------- versions ---
NVIM_VERSION="${NVIM_VERSION:-v0.12.5}" # LazyVim 16 needs >= 0.11.2
RG_VERSION="${RG_VERSION:-14.1.1}"
FD_VERSION="${FD_VERSION:-10.2.0}"
MIN_NVIM="0.11.2"

# ---------------------------------------------------------------- defaults ---
PREFIX="${PREFIX:-$HOME/.local}"
APPNAME="${NVIM_APPNAME:-nvim}"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
SYSTEM_NVIM=0
DO_TOOLS=1
DO_PLUGINS=1
DO_LSP=1
DOCTOR=0

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

usage() {
  cat <<USAGE
Usage: ./install.sh [options]

  --prefix DIR      Install binaries under DIR (default: \$PREFIX or ~/.local)
  --appname NAME    Install as a separate Neovim profile (NVIM_APPNAME), default "nvim".
                    Use this if you already have a ~/.config/nvim you want to keep.
  --system-nvim     Do not download Neovim; use the "nvim" already on PATH (>= $MIN_NVIM)
  --no-tools        Do not download ripgrep / fd
  --no-plugins      Only install Neovim and link the config (no network for plugins)
  --no-lsp          Skip language servers / tree-sitter parsers (Mason step)
  --doctor          Print an environment report and exit
  -h, --help        This help

Environment overrides: NVIM_VERSION (default $NVIM_VERSION), PREFIX, NVIM_APPNAME.
USAGE
}

while [ $# -gt 0 ]; do
  case "$1" in
    --prefix) PREFIX="$2"; shift 2 ;;
    --appname) APPNAME="$2"; shift 2 ;;
    --system-nvim) SYSTEM_NVIM=1; shift ;;
    --no-tools) DO_TOOLS=0; shift ;;
    --no-plugins) DO_PLUGINS=0; DO_LSP=0; shift ;;
    --no-lsp) DO_LSP=0; shift ;;
    --doctor) DOCTOR=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

BIN_DIR="$PREFIX/bin"
CONFIG_DIR="$XDG_CONFIG_HOME/$APPNAME"
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/xc-nvim-install.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

# ------------------------------------------------------------------ helpers --
bold() { printf '\033[1m%s\033[0m\n' "$*"; }
info() { printf '  %s\n' "$*"; }
warn() { printf '\033[33m  warning: %s\033[0m\n' "$*" >&2; }
die() { printf '\033[31merror: %s\033[0m\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

# version_ge A B : true if A >= B (dotted numbers)
version_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" = "$2" ]; }

nvim_version_of() { "$1" --version 2>/dev/null | sed -n '1s/^NVIM v\([0-9][0-9.]*\).*/\1/p'; }

download() { # url dest
  if [ -t 1 ]; then
    curl -fL --retry 3 --retry-delay 2 --progress-bar -o "$2" "$1"
  else
    curl -fsSL --retry 3 --retry-delay 2 -o "$2" "$1"
  fi
}

glibc_version() {
  if have ldd; then ldd --version 2>&1 | sed -n '1s/.* \([0-9]\+\.[0-9]\+\)$/\1/p'; fi
}

OS="$(uname -s)"
ARCH="$(uname -m)"
export PATH="$BIN_DIR:$PATH"

# ------------------------------------------------------------------ doctor ---
if [ "$DOCTOR" = 1 ]; then
  bold "Environment report"
  info "os/arch:     $OS $ARCH  glibc $(glibc_version || echo n/a)"
  info "repo:        $REPO_DIR"
  info "config link: $CONFIG_DIR -> $(readlink "$CONFIG_DIR" 2>/dev/null || echo '(not linked)')"
  for t in nvim git curl tar cc gcc rg fd fdfind node python3 tree-sitter lazygit; do
    if have "$t"; then info "$(printf '%-12s %s' "$t" "$(command -v "$t")")"; else info "$(printf '%-12s %s' "$t" 'missing')"; fi
  done
  if have nvim; then
    echo
    # -u NONE: only read the filesystem. Loading the full config here would make
    # lazy.nvim install plugins (and rewrite lazy-lock.json) with whatever nvim is on PATH.
    NVIM_APPNAME="$APPNAME" nvim --headless -u NONE --cmd "set rtp^=$REPO_DIR" \
      -c 'lua require("xc.headless").doctor()' -c 'cquit 1' 2>&1 || true
  fi
  exit 0
fi

# ------------------------------------------------------------- prerequisites -
bold "[1/5] Checking prerequisites"
for t in git curl tar; do have "$t" || die "'$t' is required but not found"; done
if ! have cc && ! have gcc; then
  warn "no C compiler found: tree-sitter parsers cannot be built (try 'module load gcc')"
fi
if ! have python3; then
  warn "python3 not found: the Python language server (basedpyright) cannot be installed"
fi
if ! have node; then
  info "node not found: JSON/YAML language servers and prettier will be disabled (that is fine)"
fi
info "ok: git, curl, tar"

# ----------------------------------------------------------------- neovim ----
bold "[2/5] Neovim $NVIM_VERSION"
mkdir -p "$BIN_DIR"
if [ "$SYSTEM_NVIM" = 1 ]; then
  have nvim || die "--system-nvim given but no nvim on PATH"
  v="$(nvim_version_of "$(command -v nvim)")"
  version_ge "$v" "$MIN_NVIM" || die "system nvim is $v, need >= $MIN_NVIM (drop --system-nvim to download one)"
  info "using $(command -v nvim) ($v)"
else
  want="${NVIM_VERSION#v}"
  current="$(nvim_version_of "$BIN_DIR/nvim" 2>/dev/null || true)"
  if [ "$current" = "$want" ]; then
    info "already installed at $BIN_DIR/nvim"
  else
    case "$OS/$ARCH" in
      Linux/x86_64)
        glibc="$(glibc_version || echo 0)"
        if version_ge "$glibc" "2.34"; then
          url="https://github.com/neovim/neovim/releases/download/$NVIM_VERSION/nvim-linux-x86_64.tar.gz"
        else
          info "glibc $glibc < 2.34: using the neovim-releases build (needs only glibc 2.17)"
          url="https://github.com/neovim/neovim-releases/releases/download/$NVIM_VERSION/nvim-linux-x86_64.tar.gz"
        fi ;;
      Linux/aarch64|Linux/arm64)
        url="https://github.com/neovim/neovim/releases/download/$NVIM_VERSION/nvim-linux-arm64.tar.gz" ;;
      Darwin/arm64)
        url="https://github.com/neovim/neovim/releases/download/$NVIM_VERSION/nvim-macos-arm64.tar.gz" ;;
      Darwin/x86_64)
        url="https://github.com/neovim/neovim/releases/download/$NVIM_VERSION/nvim-macos-x86_64.tar.gz" ;;
      *) die "no prebuilt Neovim for $OS/$ARCH. Install nvim >= $MIN_NVIM yourself (conda: 'conda install -c conda-forge nvim') and re-run with --system-nvim" ;;
    esac
    info "downloading $url"
    if ! download "$url" "$TMP_DIR/nvim.tar.gz"; then
      die "download failed. Alternatives: 'conda install -c conda-forge nvim', a 'module load neovim', or build from source; then re-run with --system-nvim"
    fi
    dest="$PREFIX/nvim-$NVIM_VERSION"
    rm -rf "$dest" && mkdir -p "$dest"
    tar -xzf "$TMP_DIR/nvim.tar.gz" -C "$dest" --strip-components=1
    [ "$OS" = Darwin ] && xattr -rc "$dest" 2>/dev/null || true
    ln -sfn "$dest/bin/nvim" "$BIN_DIR/nvim"
    v="$(nvim_version_of "$BIN_DIR/nvim" || true)"
    [ "$v" = "$want" ] || die "installed nvim does not run (got '$v'). On very old systems try NVIM_VERSION=v0.11.4 or conda."
    info "installed $BIN_DIR/nvim ($v)"
  fi
fi

# ------------------------------------------------------------------ tools ----
bold "[3/5] Command-line tools (ripgrep, fd)"
if [ "$DO_TOOLS" = 1 ]; then
  case "$OS/$ARCH" in
    Linux/x86_64) rg_triple=x86_64-unknown-linux-musl; fd_triple=x86_64-unknown-linux-musl ;;
    Linux/aarch64|Linux/arm64) rg_triple=aarch64-unknown-linux-gnu; fd_triple=aarch64-unknown-linux-musl ;;
    Darwin/arm64) rg_triple=aarch64-apple-darwin; fd_triple=aarch64-apple-darwin ;;
    Darwin/x86_64) rg_triple=x86_64-apple-darwin; fd_triple=x86_64-apple-darwin ;;
    *) rg_triple=""; fd_triple="" ;;
  esac
  if have rg; then
    info "rg: $(command -v rg)"
  elif [ -n "$rg_triple" ]; then
    url="https://github.com/BurntSushi/ripgrep/releases/download/$RG_VERSION/ripgrep-$RG_VERSION-$rg_triple.tar.gz"
    if download "$url" "$TMP_DIR/rg.tar.gz"; then
      tar -xzf "$TMP_DIR/rg.tar.gz" -C "$TMP_DIR" && install -m 755 "$TMP_DIR"/ripgrep-*/rg "$BIN_DIR/rg" && info "installed $BIN_DIR/rg"
    else warn "could not download ripgrep (search will fall back to grep)"; fi
  fi
  if have fd || have fdfind; then
    info "fd: $(command -v fd || command -v fdfind)"
  elif [ -n "$fd_triple" ]; then
    url="https://github.com/sharkdp/fd/releases/download/v$FD_VERSION/fd-v$FD_VERSION-$fd_triple.tar.gz"
    if download "$url" "$TMP_DIR/fd.tar.gz"; then
      tar -xzf "$TMP_DIR/fd.tar.gz" -C "$TMP_DIR" && install -m 755 "$TMP_DIR"/fd-*/fd "$BIN_DIR/fd" && info "installed $BIN_DIR/fd"
    else warn "could not download fd (file finder falls back to find)"; fi
  fi
else
  info "skipped (--no-tools)"
fi

# ----------------------------------------------------------------- config ----
bold "[4/5] Linking config: $CONFIG_DIR -> $REPO_DIR"
mkdir -p "$XDG_CONFIG_HOME"
if [ -L "$CONFIG_DIR" ]; then
  if [ "$(readlink "$CONFIG_DIR")" = "$REPO_DIR" ]; then
    info "already linked"
  else
    info "replacing old link -> $(readlink "$CONFIG_DIR")"
    rm "$CONFIG_DIR" && ln -s "$REPO_DIR" "$CONFIG_DIR"
  fi
elif [ -e "$CONFIG_DIR" ]; then
  if [ "$CONFIG_DIR" -ef "$REPO_DIR" ]; then
    info "repo is already the config directory"
  else
    backup="$CONFIG_DIR.bak.$(date +%Y%m%d%H%M%S)"
    warn "existing $CONFIG_DIR moved to $backup"
    mv "$CONFIG_DIR" "$backup" && ln -s "$REPO_DIR" "$CONFIG_DIR"
  fi
else
  ln -s "$REPO_DIR" "$CONFIG_DIR" && info "linked"
fi

# ---------------------------------------------------------------- plugins ----
bold "[5/5] Plugins and language tools"
status=0
if [ "$DO_PLUGINS" = 1 ]; then
  info "installing plugins pinned in lazy-lock.json ..."
  # 'Lazy! restore' installs missing plugins and checks out the locked commits.
  # On a fresh install, plugins cloned while the specs load can land on a newer
  # commit and get written back to the lockfile, so keep a copy and run twice.
  cp "$REPO_DIR/lazy-lock.json" "$TMP_DIR/lazy-lock.json"
  lazy_ok=1
  for _ in 1 2; do
    cp "$TMP_DIR/lazy-lock.json" "$REPO_DIR/lazy-lock.json"
    NVIM_APPNAME="$APPNAME" nvim --headless "+Lazy! restore" +qa >"$TMP_DIR/lazy.log" 2>&1 || lazy_ok=0
  done
  if ! cmp -s "$TMP_DIR/lazy-lock.json" "$REPO_DIR/lazy-lock.json"; then
    lazy_ok=0; warn "lazy-lock.json changed during restore; the original is kept"
    cp "$TMP_DIR/lazy-lock.json" "$REPO_DIR/lazy-lock.json"
  fi
  if [ "$lazy_ok" = 0 ]; then
    status=1; warn "plugin install reported errors:"; tail -n 20 "$TMP_DIR/lazy.log" >&2
  else
    info "plugins ok"
  fi
  if [ "$DO_LSP" = 1 ]; then
    info "installing language servers, tree-sitter parsers, completion binary ..."
    if ! NVIM_APPNAME="$APPNAME" nvim --headless -c 'lua require("xc.headless").install()' -c 'cquit 1' 2>&1 | sed 's/^/    /'; then
      status=1
    fi
  else
    info "skipped language tools (--no-lsp); run './install.sh' again later or use :Mason"
  fi
else
  info "skipped (--no-plugins); start nvim once with network access to install plugins"
fi

# ---------------------------------------------------------------- summary ----
echo
bold "Done."
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "Add this to your ~/.bashrc (or ~/.zshrc):"; echo "    export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac
if [ "$APPNAME" != nvim ]; then
  echo "Start the editor with:      NVIM_APPNAME=$APPNAME nvim"
  echo "or add an alias:            alias vim='NVIM_APPNAME=$APPNAME nvim'"
else
  echo "Start the editor with:      nvim        (tip: alias vim=nvim)"
fi
echo "Key manual:                 docs/keymaps.md  (or press <Space>sk inside nvim)"
echo "Health check:               ./install.sh --doctor   /  :checkhealth inside nvim"
exit $status
