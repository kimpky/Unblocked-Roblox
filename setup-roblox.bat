@echo off
setlocal

:: One-click Roblox setup: unpacks a pre-installed Roblox folder into your own
:: user folder and registers the roblox-player:// link so roblox.com's Play
:: button can launch it. Roblox has no standalone launcher anymore, it only
:: runs when invoked through this link with a game ticket, so there is no
:: desktop shortcut step, Play has to be clicked from the website.

set "SCRIPT_DIR=%~dp0"
set "PACK=%SCRIPT_DIR%RobloxPack"
if not exist "%PACK%\roblox.zip.001" if exist "%SCRIPT_DIR%roblox.zip.001" set "PACK=%SCRIPT_DIR:~0,-1%"
set "ZIP_PATH=%PACK%\roblox.zip"
set "TEMP_ZIP="
set "DEST=%LOCALAPPDATA%\Roblox"

where tar >nul 2>&1
if errorlevel 1 goto :notar

if exist "%ZIP_PATH%" goto :havezip
if not exist "%PACK%\roblox.zip.001" goto :nozip

echo Joining zip parts...
set "TEMP_ZIP=%TEMP%\roblox_joined.zip"
copy /b "%PACK%\roblox.zip.*" "%TEMP_ZIP%" >nul
if errorlevel 1 goto :joinfail
set "ZIP_PATH=%TEMP_ZIP%"

:havezip
echo Extracting to: "%DEST%"
if not exist "%DEST%" mkdir "%DEST%"

tar -xf "%ZIP_PATH%" -C "%DEST%"
if errorlevel 1 goto :extractfail
if defined TEMP_ZIP del "%TEMP_ZIP%" 2>nul

:: The real player exe lives inside Versions\version-xxxxx\RobloxPlayerBeta.exe
:: Pick the newest version folder in case more than one exists
set "RBX_EXE="
for /f "delims=" %%F in ('dir /s /b /o-d "%DEST%\RobloxPlayerBeta.exe" 2^>nul') do if not defined RBX_EXE set "RBX_EXE=%%F"
if not defined RBX_EXE goto :noexe

echo Found Roblox: "%RBX_EXE%"

:: Register the roblox-player:// protocol in HKEY_CURRENT_USER (no admin needed)
:: so clicking Play on roblox.com launches this copy
reg add "HKCU\Software\Classes\roblox-player" /ve /d "URL:Roblox Protocol" /f >nul
reg add "HKCU\Software\Classes\roblox-player" /v "URL Protocol" /d "" /f >nul
reg add "HKCU\Software\Classes\roblox-player\DefaultIcon" /ve /d "\"%RBX_EXE%\",0" /f >nul
reg add "HKCU\Software\Classes\roblox-player\shell\open\command" /ve /d "\"%RBX_EXE%\" %%%%1" /f >nul
if errorlevel 1 goto :regfail

for %%I in ("%RBX_EXE%") do set "RBX_DIR=%%~dpI"

powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\Roblox.lnk'); $s.TargetPath=$env:RBX_EXE; $s.WorkingDirectory=$env:RBX_DIR; $s.Save()"
if errorlevel 1 goto :shortcutfail

echo Desktop shortcut created.
echo Done. Launch Roblox from the shortcut, or click Play on roblox.com.
goto :end

:nozip
echo ERROR: No Roblox files found next to setup-roblox.bat or in RobloxPack.
goto :end

:notar
echo ERROR: 'tar' was not found. This needs Windows 10 or 11.
goto :end

:joinfail
echo ERROR: Could not join the zip parts.
goto :end

:extractfail
echo ERROR: Extraction failed. A part may be missing or incomplete.
if defined TEMP_ZIP del "%TEMP_ZIP%" 2>nul
goto :end

:noexe
echo ERROR: RobloxPlayerBeta.exe was not found after extraction.
echo Make sure the zip was made from the whole %%LOCALAPPDATA%%\Roblox folder,
echo including the Versions subfolder.
echo.
echo Here is what was actually extracted, for troubleshooting:
dir /s /b "%DEST%\*.exe"
goto :end

:regfail
echo ERROR: Could not register the roblox-player link.
goto :end

:shortcutfail
echo WARNING: Could not create the desktop shortcut.
echo You can still run Roblox directly from "%RBX_EXE%".

:end
endlocal
pause
