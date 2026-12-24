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

**Aktualisieren:**

```sh
ash update          # neueste Version
ash update 0.2.0    # genau diese Version, auch eine ältere
```

ash 0.1.0 kennt `ash update` noch nicht: dort den Installationsbefehl von oben
noch einmal ausführen.

`ash run` braucht keine weiteren Programme. Für `ash build` muss ein Linker
installiert sein; fehlt er, nennt ash den passenden Befehl.

**Entfernen:** unter Windows den Ordner `%LOCALAPPDATA%\Programs\ash` löschen,
sonst `~/.ash` und die Zeile unter `# ash` in `~/.bashrc` oder `~/.zshrc`.
