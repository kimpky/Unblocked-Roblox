# Roblox-Unblocked

A batch file that sets up Roblox on a Windows PC **without needing administrator rights**.
**if the launcher is fucked, and says that critical failure or something, roblox dns is blocked, try a vpn (if you need one, https://github.com/kimpky/Unblocked-VPN)** 

## What does it do?

Roblox's own installer already installs per-user with no admin needed, so this doesn't unlock anything Roblox couldn't already do. What it does is let you set it up with **one click**: download the repo, run one script, done, instead of running the installer and waiting for it to download everything itself.

The script:

1. Joins the zip parts (if the files were split) into one zip, or uses `roblox.zip` directly if it wasn't split.
2. Extracts it into `%LOCALAPPDATA%\Roblox` using `tar`, which is built into Windows 10/11.
3. Finds `RobloxPlayerLauncher.exe` in the extracted files.
4. Creates a **Roblox** shortcut on your desktop.

It makes no registry changes, writes nothing outside your user folder, and runs no installer.

## Instructions

1. Click **Code > Download ZIP** on this repo and extract it.
2. Open the extracted folder and double-click `setup.bat`.
3. Launch Roblox from the new desktop shortcut.

Keep every `roblox.zip*` file in the same folder as `setup.bat` — don't move or delete any of them.

## Known issues and limitations

- **This doesn't bypass network/web filters.** If the school's network blocks Roblox's domains or game servers, the client will install but won't be able to log in or join games. This only solves the "can't run an installer as admin" problem, not network filtering.
- **No auto-updates from the script.** Roblox's own launcher does try to self-update when it runs, which needs network access to its update servers; if that's blocked, it may fail to launch. To manually refresh, rebuild the zip from a fresh local install.
- **Won't appear in Installed apps or the Start menu.** Use the desktop shortcut.
- **Windows 10/11 only**, since the script relies on the built-in `tar` command.

## Building the zip yourself

1. Run `RobloxPlayerLauncherInstaller.exe` from roblox.com normally on a PC you control, and open Roblox once so it finishes setting up.
2. Go to `%LOCALAPPDATA%\Roblox`. Inside `Versions\`, delete every folder except the newest one, and delete the `logs` folder — these pile up and aren't needed.
3. Zip the trimmed `Roblox` folder with 7-Zip: format **zip**, method **Deflate**. If it's under ~95MB, leave it as a single `roblox.zip`. If larger, set **Split to volumes** to `90M` (or smaller if uploading through the GitHub website instead of git).
4. Push the zip (or parts) to the repo alongside `setup.bat`.

## Legal stuff

No Roblox files have been modified. They come from the official Roblox installer. Roblox is a trademark of Roblox Corporation, and this project is not affiliated with or endorsed by Roblox Corporation. Provided as is, with no warranty.

## Credits

Thanks to [Unblocked-Steam](https://github.com/prestonGarvey1/Unblocked-Steam) for the idea. The batch file and most of this repo were made with AI. Fuck ai but for unblocked roblox its ok..
![](https://komarev.com/ghpvc/?username=kimpky&label=views)
