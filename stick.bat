@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"

set "ps=powershell -NoProfile -NonInteractive -Command"
set "dry="
set "dest="
set "drv="
set "sticks="
set "count=0"
:args
if "%~1"=="" goto argsdone
set "a=%~1"
if "%~1"=="--dry-run" (
  set "dry=--dry-run"
) else if exist "sticks\%~1.json" (
  set "sticks=!sticks! %~1"
  set /a count+=1
) else if defined dest (
  echo stick: two destinations
  exit /b 1
) else if defined drv (
  echo stick: two destinations
  exit /b 1
) else if "!a:~1!"==":" (
  set "drv=!a!"
) else if "!a:~1!"==":\" (
  set "drv=!a:~0,2!"
) else (
  pushd "%~1" 2>nul || (
    echo stick: '%~1' is neither a stick ^(sticks\*.json^), a drive ^(E:^) nor a folder
    exit /b 1
  )
  set "dest=!cd!"
  popd
)
shift
goto args
:argsdone
if defined dest if "!dest:~-1!"=="\" set "dest=!dest:~0,-1!"
if not defined sticks (
  if defined dest (
    echo stick: name the stick to put on !dest!
    exit /b 1
  )
  if defined drv (
    echo stick: name the stick to put on !drv!
    exit /b 1
  )
  for %%f in (sticks\*.json) do (
    set "sticks=!sticks! %%~nf"
    set /a count+=1
  )
)
if not "%count%"=="1" if defined dest (
  echo stick: one stick at a time
  exit /b 1
)
if not "%count%"=="1" if defined drv (
  echo stick: one stick at a time
  exit /b 1
)

if defined drv (
  set "disk="
  for /f "delims=" %%d in ('%ps% "(Get-Partition -DriveLetter !drv:~0,1!).DiskNumber" 2^>nul') do set "disk=%%d"
  if not defined disk (
    echo stick: there is no drive !drv!
    exit /b 1
  )
  %ps% "$d = Get-Disk -Number !disk!; if ($d.IsBoot -or $d.IsSystem) { exit 1 }" || (
    echo stick: !drv! is on the disk this system runs from
    exit /b 1
  )
  call :ventoydrive
)

where aria2c >nul 2>nul || (
  echo stick: aria2c not found. Install it with: winget install aria2.aria2
  echo        then open a new terminal.
  exit /b 1
)
set "lists=metalink\ventoy-windows.meta4 metalink\common.meta4"
for %%s in (%sticks%) do set "lists=!lists! metalink\%%s.meta4"
aria2c --conf-path=aria2.conf %dry% %lists%
if errorlevel 1 (
  echo stick: aria2c failed, see the table above
  exit /b 1
)
if defined dry exit /b 0

set "sevenzip=7z"
if exist "%ProgramFiles%\7-Zip\7z.exe" set "sevenzip=%ProgramFiles%\7-Zip\7z.exe"

for /f tokens^=2^ delims^=^" %%n in ('findstr /c:"<file name=" metalink\ventoy-windows.meta4') do (
  tar -xf "downloads\%%n" -C downloads || (
    echo stick: cannot unpack %%n
    exit /b 1
  )
  set "ventoy=%%n"
)
set "ventoy=downloads\%ventoy:-windows.zip=%"

for %%s in (common %sticks%) do (
  for /f tokens^=2^ delims^=^" %%n in ('findstr /c:"<file name=" metalink\%%s.meta4') do (
    call :unpack "%%n" || exit /b 1
  )
)

if not defined dest if not defined drv (
  echo.
  echo Make a stick:  stick.bat ^<stick^> E:
  exit /b 0
)

if not defined dest (
  echo.
  %ps% "$d = Get-Disk -Number !disk!; '{0}, {1:N1} GB, {2}' -f $d.FriendlyName, ($d.Size / 1GB), $d.BusType"
  echo Ventoy will be installed on the disk of !drv!. Everything on it is erased.
  set "ok="
  set /p "ok=Type YES to continue: "
  if not "!ok!"=="YES" (
    echo stick: nothing was changed
    exit /b 1
  )
  if exist "%ventoy%\cli_done.txt" del "%ventoy%\cli_done.txt"
  start "" /wait /d "%cd%\%ventoy%" "%cd%\%ventoy%\Ventoy2Disk.exe" VTOYCLI /I /Drive:!drv! || (
    echo stick: Ventoy2Disk did not start
    exit /b 1
  )
  set "rc="
  if exist "%ventoy%\cli_done.txt" set /p "rc=" < "%ventoy%\cli_done.txt"
  if defined rc if not "!rc!"=="0" (
    echo stick: Ventoy was not installed, see %ventoy%\log.txt
    exit /b 1
  )
  for /l %%i in (1,1,30) do if not defined dest (
    call :ventoydrive
    if not defined dest timeout /t 2 /nobreak >nul
  )
  if not defined dest (
    echo stick: Ventoy is not on the disk of !drv!, see %ventoy%\log.txt
    exit /b 1
  )
)

set "s=%sticks: =%"
echo copy %s% to !dest!
if not exist "!dest!\ventoy\theme" mkdir "!dest!\ventoy\theme"
copy /y "sticks\%s%.json" "!dest!\ventoy\ventoy.json" >nul || goto copyfail
if exist "!dest!\ventoy\theme\fonts" rmdir /s /q "!dest!\ventoy\theme\fonts"
if exist "!dest!\ventoy\theme\%s%" rmdir /s /q "!dest!\ventoy\theme\%s%"
xcopy /e /i /q /y "ventoy\theme\fonts" "!dest!\ventoy\theme\fonts" >nul || goto copyfail
xcopy /e /i /q /y "ventoy\theme\%s%" "!dest!\ventoy\theme\%s%" >nul || goto copyfail
for %%x in (common %s%) do (
  for /f tokens^=2^ delims^=^" %%n in ('findstr /c:"<file name=" metalink\%%x.meta4') do (
    call :copyiso "%%n" || goto copyfail
  )
)
echo done
exit /b 0

:ventoydrive
for /f "delims=" %%l in ('%ps% "(Get-Partition -DiskNumber !disk! ^| Get-Volume ^| Where-Object FileSystemLabel -eq Ventoy).DriveLetter" 2^>nul') do set "dest=%%l:"
exit /b 0

:copyfail
echo stick: copying to !dest! failed
exit /b 1

:unpack
set "file=downloads\%~1"
set "file=%file:/=\%"
for %%f in ("%file%") do (
  set "ext=%%~xf"
  set "inner=%%~nf"
  set "dir=%%~dpf"
)
if /i not "%ext%"==".zip" if /i not "%ext%"==".7z" exit /b 0
set "dir=%dir:~0,-1%"
echo unpack %inner%
tar -xf "%file%" -C "%dir%" "%inner%" 2>nul && exit /b 0
"%sevenzip%" e -y -o"%dir%" "%file%" "%inner%" >nul 2>nul && exit /b 0
echo stick: cannot unpack %file%. Install 7-Zip: winget install 7zip.7zip
exit /b 1

:copyiso
set "file=downloads\%~1"
set "file=%file:/=\%"
for %%f in ("%file%") do (
  set "ext=%%~xf"
  set "iso=%%~dpnf"
  set "nx=%%~nf"
)
if /i "%ext%"==".iso" (
  set "iso=%file%"
  for %%f in ("%file%") do set "nx=%%~nxf"
)
for %%f in ("%iso%") do set "size=%%~zf"
if exist "!dest!\%nx%" for %%f in ("!dest!\%nx%") do if "%%~zf"=="!size!" (
  echo   %nx% ^(already there^)
  exit /b 0
)
echo   %nx%
copy /y "%iso%" "!dest!\%nx%" >nul
exit /b
