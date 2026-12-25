#!/bin/sh
# Installs ash on Linux and macOS:
#   curl -fsSL https://raw.githubusercontent.com/DaM1eN02/ash/main/install.sh | sh
#
# ASH_VERSION=0.1.0   install this version instead of the newest
# ASH_HOME=~/.ash     where to install
# ASH_DOWNLOAD=<url>  folder to download from (for tests)
# ASH_UPDATE=0.1.0    set by `ash update`: the version that is installed now
#
# Everything is in functions, so that nothing runs if the download of this
# script breaks off in the middle.
set -eu

REPOSITORY="DaM1eN02/ash"

fail() {
    echo "error: $1" >&2
    exit 1
}

add_to_path() {
    # The files that a new terminal reads.
    line="export PATH=\"$1:\$PATH\""
    case "${SHELL:-}" in
        */zsh) files="${ZDOTDIR:-$HOME}/.zshrc" ;;
        */bash)
            files="$HOME/.bashrc"
            # Terminals on macOS start a login shell, which skips .bashrc.
            if [ "$(uname -s)" = Darwin ]; then files="$HOME/.bash_profile"; fi
            ;;
        */fish)
            files="${XDG_CONFIG_HOME:-$HOME/.config}/fish/conf.d/ash.fish"
            mkdir -p "$(dirname "$files")"
            line="set -gx PATH \"$1\" \$PATH"
            ;;
        *) files="$HOME/.profile" ;;
    esac
    if ! grep -qsF "$line" "$files"; then
        printf '\n# ash\n%s\n' "$line" >>"$files"
    fi
}

main() {
    case "$(uname -s)-$(uname -m)" in
        Linux-x86_64 | Linux-amd64) name="ash-linux-x64" ;;
        Linux-aarch64 | Linux-arm64) name="ash-linux-arm64" ;;
        Darwin-arm64) name="ash-macos-arm64" ;;
        Darwin-x86_64)
            # A terminal under Rosetta says x86_64 on an Apple processor.
            if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = 1 ]; then
                name="ash-macos-arm64"
            else
                name="ash-macos-x64"
            fi
            ;;
        *) fail "ash is not available for $(uname -s) on $(uname -m) yet" ;;
    esac

    if [ -n "${ASH_DOWNLOAD:-}" ]; then
        url="$ASH_DOWNLOAD"
    elif [ -n "${ASH_VERSION:-}" ]; then
        url="https://github.com/$REPOSITORY/releases/download/v${ASH_VERSION#v}"
    else
        url="https://github.com/$REPOSITORY/releases/latest/download"
    fi

    if command -v curl >/dev/null; then
        download() { curl -fL --retry 3 "$3" "$1" -o "$2"; }
        quiet="-sS"
        loud="--progress-bar"
    elif command -v wget >/dev/null; then
        download() { wget "$3" "$1" -O "$2"; }
        quiet="-nv"
        loud="-nv"
    else
        fail "curl or wget is needed to download ash"
    fi

    folder="${ASH_HOME:-$HOME/.ash}"
    temp="$(mktemp -d)"
    trap 'rm -rf "$temp"' EXIT
    trap 'exit 1' INT TERM

    if [ -n "${ASH_UPDATE:-}" ] && [ -z "${ASH_VERSION:-}" ]; then
        download "$url/VERSION" "$temp/VERSION" "$quiet" || fail "could not find out the newest version of ash"
        if [ "$(cat "$temp/VERSION")" = "$ASH_UPDATE" ]; then
            echo "ash $ASH_UPDATE is already the newest version"
            exit 0
        fi
    fi

    echo "Downloading ash …"
    if ! download "$url/$name.tar.gz" "$temp/$name.tar.gz" "$loud"; then
        if [ -n "${ASH_VERSION:-}" ]; then
            fail "could not download ash ${ASH_VERSION#v}; all versions: https://github.com/$REPOSITORY/releases"
        fi
        fail "could not download $url/$name.tar.gz"
    fi
    download "$url/SHA256SUMS" "$temp/SHA256SUMS" "$quiet" || fail "could not download $url/SHA256SUMS"

    expected="$(awk -v file="$name.tar.gz" '$2 == file || $2 == "*" file { print $1 }' "$temp/SHA256SUMS")"
    if command -v sha256sum >/dev/null; then
        actual="$(sha256sum "$temp/$name.tar.gz" | cut -d ' ' -f 1)"
    else
        actual="$(shasum -a 256 "$temp/$name.tar.gz" | cut -d ' ' -f 1)"
    fi
    if [ -z "$expected" ] || [ "$expected" != "$actual" ]; then
        fail "the download is damaged (its checksum is wrong); please try again"
    fi

    tar -xzf "$temp/$name.tar.gz" -C "$temp"
    # Try it before an older version is replaced.
    if ! version="$("$temp/$name/ash" --version 2>"$temp/message")"; then
        cat "$temp/message" >&2
        fail "ash does not run on this system (on Linux it needs glibc 2.35 or newer, such as Ubuntu 22.04 or Debian 12)"
    fi
    mkdir -p "$folder/bin"
    cp "$temp/$name/LICENSE" "$temp/$name/THIRD-PARTY-LICENSES.txt" "$folder/"
    # Renaming also works while an older ash is running.
    cp "$temp/$name/ash" "$folder/bin/ash.new"
    mv -f "$folder/bin/ash.new" "$folder/bin/ash"

    if [ -n "${ASH_UPDATE:-}" ]; then
        echo "Installed $version (before: ash $ASH_UPDATE)"
        exit 0
    fi
    echo "Installed $version in $folder/bin"
    case ":$PATH:" in
        *":$folder/bin:"*) ;;
        *)
            add_to_path "$folder/bin"
            echo "Open a new terminal, then try:"
            ;;
    esac
    echo "  ash new hello && cd hello && ash run"
}

main
