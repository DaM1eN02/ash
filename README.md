# ash

Fertige Programme der Programmiersprache ash.

**Windows** (PowerShell)

```powershell
irm https://raw.githubusercontent.com/DaM1eN02/ash/main/install.ps1 | iex
```

**macOS** (Apple-Prozessor) und **Linux** (x64, ab Ubuntu 22.04 oder Debian 12)

```sh
curl -fsSL https://raw.githubusercontent.com/DaM1eN02/ash/main/install.sh | sh
```

Danach:

```sh
ash new hello
cd hello
ash run
```

Derselbe Befehl aktualisiert ash auf die neueste Version.

`ash run` braucht keine weiteren Programme. Für `ash build` muss ein Linker
installiert sein; fehlt er, nennt ash den passenden Befehl.

**Entfernen:** unter Windows den Ordner `%LOCALAPPDATA%\Programs\ash` löschen,
sonst `~/.ash` und die Zeile unter `# ash` in `~/.bashrc` oder `~/.zshrc`.
