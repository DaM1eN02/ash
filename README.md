# ash

A readable programming language that becomes fast native programs, apps and websites. Here are the finished programs of ash, ready to install.

**[Read the documentation](https://dam1en02.github.io/ash)**, in English, German, French, Spanish and Dutch.

```ts
name = "Max"
age = 30

if age >= 18 and name is not "Tom" {
    log("Hello " + name)
}
```

## Install

**Windows** (PowerShell)

```powershell
irm https://raw.githubusercontent.com/DaM1eN02/ash/main/install.ps1 | iex
```

**macOS** (11 or later) and **Linux** (Ubuntu 22.04, Debian 12 or later)

```sh
curl -fsSL https://raw.githubusercontent.com/DaM1eN02/ash/main/install.sh | sh
```

**Homebrew** (macOS and Linux)

```sh
brew tap DaM1eN02/ash https://github.com/DaM1eN02/ash
brew install DaM1eN02/ash/ash
```

On macOS and Linux, ash runs on x64 and ARM processors. Windows on ARM runs the version for x64. ash needs no other programs, not even for `ash build`.

## Start

```sh
ash new hello
cd hello
ash run
```

In VS Code, the extension **Ash Language Extension** shows mistakes while you type.

## Update

```sh
ash update          # the newest version
ash update 0.2.0    # exactly this one, also an older one
```

With Homebrew: `brew upgrade ash`. ash 0.1.0 does not know `ash update` yet; run the command from above again.

## Remove

On Windows, delete the folder `%LOCALAPPDATA%\Programs\ash`. On macOS and Linux, delete `~/.ash` and the line below `# ash` in `~/.bashrc` or `~/.zshrc`. With Homebrew: `brew uninstall ash`.
