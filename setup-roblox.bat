@echo off
setlocal

:: One-click Roblox setup: unpacks a pre-installed Roblox folder into your
:: own user folder and makes a desktop shortcut. No installer is run.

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

:: Find whichever Roblox exe actually exists, wherever it landed
set "RBX_EXE="
for /f "delims=" %%F in ('dir /s /b /o-d "%DEST%\RobloxPlayerLauncher.exe" 2^>nul') do if not defined RBX_EXE set "RBX_EXE=%%F"
if not defined RBX_EXE for /f "delims=" %%F in ('dir /s /b /o-d "%DEST%\RobloxPlayerBeta.exe" 2^>nul') do if not defined RBX_EXE set "RBX_EXE=%%F"
if not defined RBX_EXE goto :noexe

for %%I in ("%RBX_EXE%") do set "RBX_DIR=%%~dpI"
echo Found Roblox: "%RBX_EXE%"

powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\Roblox.lnk'); $s.TargetPath=$env:RBX_EXE; $s.WorkingDirectory=$env:RBX_DIR; $s.Save()"
if errorlevel 1 goto :shortcutfail

echo Desktop shortcut created.
echo Done. Launch Roblox from the shortcut.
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
echo ERROR: Could not find RobloxPlayerLauncher.exe or RobloxPlayerBeta.exe.
echo Here is what was actually extracted, for troubleshooting:
dir /s /b "%DEST%\*.exe"
goto :end

:shortcutfail
echo WARNING: Could not create the desktop shortcut.
echo You can still run Roblox directly from "%RBX_EXE%".

:end
endlocal
pause
