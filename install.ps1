# Installs ash on Windows:
#   irm https://raw.githubusercontent.com/DaM1eN02/ash/main/install.ps1 | iex
#
# $env:ASH_VERSION = "0.1.0"   install this version instead of the newest
# $env:ASH_HOME = "C:\ash"     where to install
# $env:ASH_DOWNLOAD = "<url>"  folder to download from (for tests)
# $env:ASH_UPDATE = "0.1.0"    set by `ash update`: the version installed now
#
# In a function, so that nothing here changes the terminal it runs in.
# Only ASCII characters: Windows PowerShell 5 reads other ones wrongly.

function Install-Ash {
    $ErrorActionPreference = "Stop"
    # The progress bar of Windows PowerShell 5 makes downloads very slow.
    $ProgressPreference = "SilentlyContinue"
    [Net.ServicePointManager]::SecurityProtocol =
        [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    if (-not [Environment]::Is64BitOperatingSystem) {
        throw "ash needs a 64-bit Windows"
    }

    $repository = "DaM1eN02/ash"
    # Windows on ARM runs it, too.
    $name = "ash-windows-x64"
    if ($env:ASH_DOWNLOAD) {
        $url = $env:ASH_DOWNLOAD
    } elseif ($env:ASH_VERSION) {
        $url = "https://github.com/$repository/releases/download/v$($env:ASH_VERSION -replace '^v', '')"
    } else {
        $url = "https://github.com/$repository/releases/latest/download"
    }
    $folder = if ($env:ASH_HOME) { $env:ASH_HOME } else { Join-Path $env:LOCALAPPDATA "Programs\ash" }
    $bin = Join-Path $folder "bin"
    $temp = Join-Path ([IO.Path]::GetTempPath()) "ash-install-$([Guid]::NewGuid())"
    New-Item -ItemType Directory -Path $temp | Out-Null

    try {
        if ($env:ASH_UPDATE -and -not $env:ASH_VERSION) {
            $newest = Join-Path $temp "VERSION"
            try {
                Invoke-WebRequest "$url/VERSION" -OutFile $newest -UseBasicParsing
            } catch {
                throw "could not find out the newest version of ash: $($_.Exception.Message)"
            }
            if ((Get-Content -Raw $newest).Trim() -eq $env:ASH_UPDATE) {
                Write-Host "ash $env:ASH_UPDATE is already the newest version"
                return
            }
        }

        Write-Host "Downloading ash ..."
        $archive = Join-Path $temp "$name.zip"
        $sums = Join-Path $temp "SHA256SUMS"
        try {
            Invoke-WebRequest "$url/$name.zip" -OutFile $archive -UseBasicParsing
        } catch {
            if ($env:ASH_VERSION) {
                throw "could not download ash $($env:ASH_VERSION -replace '^v', ''); all versions: https://github.com/$repository/releases"
            }
            throw "could not download $url/$name.zip: $($_.Exception.Message)"
        }
        Invoke-WebRequest "$url/SHA256SUMS" -OutFile $sums -UseBasicParsing

        $expected = Get-Content $sums |
            Where-Object { ($_ -split "\s+\*?")[1] -eq "$name.zip" } |
            ForEach-Object { ($_ -split "\s+")[0] }
        $actual = (Get-FileHash $archive -Algorithm SHA256).Hash
        if (-not $expected -or $expected -ne $actual) {
            throw "the download is damaged (its checksum is wrong); please try again"
        }

        Expand-Archive $archive -DestinationPath $temp
        $new = Join-Path $temp $name
        # Try it before an older version is replaced.
        $version = & (Join-Path $new "bin\ash.exe") --version
        if ($LASTEXITCODE -ne 0 -or -not $version) {
            throw "ash does not run on this computer"
        }

        New-Item -ItemType Directory -Force -Path $bin | Out-Null
        # Windows does not overwrite a running program, but renames it.
        Get-ChildItem $bin -Filter "*.old" | Remove-Item -Force -ErrorAction SilentlyContinue
        foreach ($file in Get-ChildItem (Join-Path $new "bin")) {
            $target = Join-Path $bin $file.Name
            if (Test-Path $target) {
                Move-Item $target "$target.$([Guid]::NewGuid().ToString('N')).old" -Force
            }
            Copy-Item $file.FullName $target
        }
        Get-ChildItem $bin -Filter "*.old" | Remove-Item -Force -ErrorAction SilentlyContinue
        Copy-Item (Join-Path $new "LICENSE"), (Join-Path $new "THIRD-PARTY-LICENSES.txt") $folder -Force
    } finally {
        Remove-Item $temp -Recurse -Force -ErrorAction SilentlyContinue
    }

    if ($env:ASH_UPDATE) {
        Write-Host "Installed $version (before: ash $env:ASH_UPDATE)"
        return
    }

    # For new terminals, and for this one.
    $path = [Environment]::GetEnvironmentVariable("Path", "User")
    if (($path -split ";") -notcontains $bin) {
        $entries = @($path -split ";" | Where-Object { $_ }) + $bin
        [Environment]::SetEnvironmentVariable("Path", ($entries -join ";"), "User")
    }
    if (($env:Path -split ";") -notcontains $bin) {
        $env:Path = "$env:Path;$bin"
    }

    Write-Host "Installed $version in $bin"
    Write-Host "Try it:"
    Write-Host "  ash new hello; cd hello; ash run"
}

Install-Ash
