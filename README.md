# mpv Update on Exit

Keep [shinchiro's Windows x64 builds of mpv](https://github.com/shinchiro/mpv-winbuild-cmake/releases)
and FFmpeg up to date. When mpv closes, the plugin checks whether an update
check is due. The default interval is one week. The plugin makes no network
requests during playback.

**[Download ZIP](https://github.com/vyragosa/mpv-update-on-exit/releases/latest/download/mpv-update-on-exit.zip)** · [Settings](windows/settings.xml) · [Update script](windows/update-mpv.ps1)

## Install

Use a standalone x86_64 build of mpv in a folder you can write to. You need
Windows PowerShell, the system `curl.exe` and a `tar.exe` that can extract 7z
archives. For a package-managed installation, let the package manager handle
updates. The [mpv profile for Windows](https://github.com/vyragosa/mpv-config)
already installs this plugin when you specify `-PlayerDir`.

1. Close mpv and extract the ZIP into a separate folder. Review
   [install.ps1](install.ps1) and open PowerShell in that folder.
2. Replace `D:\mpv` with the folder containing `mpv.exe`. Preview the changes
   with the first command, then install with the second.

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\install.ps1 -PlayerDir 'D:\mpv' -WhatIf
   powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\install.ps1 -PlayerDir 'D:\mpv'
   ```

3. If you already have a different `updater.bat` or a modified script, compare
   the files. Add `-Replace` to back up and replace conflicting files. The
   installer preserves your existing `settings.xml`.
4. Open PowerShell in the **player folder** and check for updates without
   replacing any files.

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\update-mpv.ps1 -CheckOnly
   ```

The installer puts [player-update.lua](scripts/player-update.lua) in
`portable_config\scripts` if a portable configuration exists, or in
`%APPDATA%\mpv\scripts` otherwise. It copies the three files in `windows`
next to `mpv.exe`. When using `--config-dir`, mpv may leave `~~exe_dir/`
empty. In that case the plugin skips the automatic check. Run `updater.bat`
from the player folder to check manually.

## Settings

| Key in `settings.xml` | Default | Effect |
|---|---|---|
| `channel` | `weekly` | Check every seven days. Use `daily` for daily checks. |
| `arch` | `x86_64` | Supported build architecture. |
| `getffmpeg` | `true` | Update `tools\ffmpeg.exe` in the mpv profile. Set to `false` to skip FFmpeg. |
| `autodelete` | `true` | Delete downloaded archives. Set to `false` to keep them next to mpv. |

To request an extra check when mpv exits, add this binding to `input.conf`.

```text
F10 script-binding player_update/check
```

Press **F10** again before closing mpv to cancel the extra check. The regular
schedule stays in effect. When running `update-mpv.ps1` manually from a portable
player folder, pass `-ToolsDir '.\portable_config\tools'`. The default FFmpeg
location is `%APPDATA%\mpv\tools`.

## What changes

The updater compares each file's UTC build date with the latest release tag.
It checks the archive's SHA-256 against the published checksum before extraction.
It replaces only the build files, their documentation and the optional FFmpeg
binary. If the player or tools are in use, the update waits for a later check.
If copying fails, the updater attempts to restore the previous files.

See `.mpv-update-status` next to the player for the last result and the next
scheduled check. Failed updates are retried after one day.

To disable the plugin, remove `scripts\player-update.lua` and any F10 binding
you added. If you replaced another updater, restore it from its backup.
Removing the plugin leaves the installed version of mpv in place.

[MIT](LICENSE) · vyragosa
