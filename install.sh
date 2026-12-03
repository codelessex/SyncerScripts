#!/bin/sh
# SyncerScripts installer for Linux and Termux.
#
#   curl -fsSL https://raw.githubusercontent.com/codelessex/SyncerScripts/main/install.sh | sh
#
# Downloads the ssx binary from the GitHub release and adds it to your PATH.
# Environment variables (optional):
#   SSX_VERSION       release tag to install (default 0.0.1)
#   SSX_RELEASE_BASE  download folder, instead of the GitHub release (for testing)
#   SSX_BIN_DIR       where to put ssx (default ~/.local/bin, or $PREFIX/bin on Termux)

set -eu

REPO="codelessex/SyncerScripts"
VERSION="${SSX_VERSION:-0.0.1}"
BASE="${SSX_RELEASE_BASE:-https://github.com/$REPO/releases/download/$VERSION}"

say() { printf '%s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

if command -v curl >/dev/null 2>&1; then
    fetch() { curl -fsSL -o "$2" "$1"; }
elif command -v wget >/dev/null 2>&1; then
    fetch() { wget -q -O "$2" "$1"; }
else
    die "curl or wget is needed to download ssx (Termux: pkg install curl)"
fi

os=$(uname -s)
arch=$(uname -m)
case "$arch" in
    x86_64|amd64)  arch=x86_64 ;;
    aarch64|arm64) arch=aarch64 ;;
    *) die "this CPU is not supported yet: $arch" ;;
esac

case "${PREFIX:-}" in
    *com.termux*) termux=1 ;;
    *)            termux=0 ;;
esac

case "$os" in
    Linux)
        if [ "$termux" = 1 ]; then
            asset="ssx_android_$arch"
            bindir="${PREFIX}/bin"
        else
            asset="ssx_linux_$arch"
            bindir="$HOME/.local/bin"
        fi
        ;;
    Darwin) die "there is no macOS build of ssx yet" ;;
    *)      die "this system is not supported: $os" ;;
esac
bindir="${SSX_BIN_DIR:-$bindir}"

say "Installing ssx $VERSION ($asset) into $bindir"
mkdir -p "$bindir"

tmp=$(mktemp "${TMPDIR:-/tmp}/ssx.XXXXXX")
trap 'rm -f "$tmp" "$tmp.sums"' EXIT

fetch "$BASE/$asset" "$tmp" \
    || die "download failed: $BASE/$asset (does release $VERSION have this file?)"

if fetch "$BASE/SHA256SUMS" "$tmp.sums" 2>/dev/null; then
    expected=$(awk -v a="$asset" '$2 == a || $2 == "*" a { print $1; exit }' "$tmp.sums")
    if [ -n "$expected" ]; then
        if command -v sha256sum >/dev/null 2>&1; then
            actual=$(sha256sum "$tmp" | awk '{ print $1 }')
        elif command -v shasum >/dev/null 2>&1; then
            actual=$(shasum -a 256 "$tmp" | awk '{ print $1 }')
        else
            actual=""
            say "warning: no sha256sum or shasum found, skipping checksum"
        fi
        if [ -n "$actual" ]; then
            [ "$actual" = "$expected" ] || die "checksum mismatch for $asset, the download may be damaged"
            say "checksum ok"
        fi
    fi
else
    say "note: this release has no SHA256SUMS file, skipping checksum"
fi

cp "$tmp" "$bindir/ssx.new"
chmod 755 "$bindir/ssx.new"
mv "$bindir/ssx.new" "$bindir/ssx"
case ":$PATH:" in
    *":$bindir:"*) ;;
    *)
        marker="# added by SyncerScripts install.sh"
        line='export PATH="$HOME/.local/bin:$PATH"'
        changed=0
        for rc in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile"; do
            if [ "$rc" = "$HOME/.bashrc" ] || [ -f "$rc" ]; then
                if ! grep -qF "$marker" "$rc" 2>/dev/null; then
                    printf '\n%s\n%s\n' "$marker" "$line" >> "$rc"
                    say "added ~/.local/bin to PATH in $rc"
                    changed=1
                fi
            fi
        done
        [ "$changed" = 1 ] && say "open a new terminal, or run: . ~/.bashrc"
        ;;
esac

say ""
"$bindir/ssx" --version
say "Done. Try: ssx run hello.ss"