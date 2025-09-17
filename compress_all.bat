@echo off
setlocal EnableExtensions

:: Check if 7-Zip is available in PATH
where 7z >nul 2>&1
if errorlevel 1 (
  echo [ERROR] 7-Zip ^(7z.exe^) not found in PATH.
  echo Add the installation folder to PATH, e.g.: C:\Program Files\7-Zip
  echo Or replace "7z" in this script with the full path, e.g.: "C:\Program Files\7-Zip\7z.exe"
  echo.
  pause
  exit /b 1
)

:: Ask for archive format and password
set /p format=Choose archive format (zip/7z): 
set /p password=Enter password: 

:: Normalize format and set type/extension
if /I "%format%"=="zip" (
  set "type=-tzip"
  set "out_ext=.zip"
) else (
  if /I "%format%"=="7z" (
    set "type=-t7z"
    set "out_ext=.7z"
  ) else (
    echo [ERROR] Unknown format: %format%
    pause
    exit /b 1
  )
)

echo.
echo [INFO] Format: %format%
echo [INFO] Working directory: %cd%
echo.

:: Loop through files only (not directories)
for /f "delims=" %%F in ('dir /b /a-d') do (
  :: Skip this batch file itself
  if /I "%%~nxF"=="%~nx0" (
    echo [SKIP] Skipping batch file: %%~nxF
  ) else (
    :: Skip if it's already an output archive (avoid recompress)
    if /I "%%~xF"=="%out_ext%" (
      echo [SKIP] Already an output archive: %%~nxF
    ) else (
      echo [DO]  %%~nxF ^> %%~nF%out_ext%
      if /I "%format%"=="zip" (
        7z a %type% -p"%password%" "%%~nF%out_ext%" "%%~nxF"
      ) else (
        7z a %type% -p"%password%" -mhe=on "%%~nF%out_ext%" "%%~nxF"
      )
      :: Delete the original file after compression
      echo [DELETE] Deleting original file: %%~nxF
      del "%%~nxF"
    )
  )
)

echo.
echo [DONE] Finished creating %format% archives and deleted original files.
pause
