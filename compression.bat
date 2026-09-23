@echo off
setlocal EnableDelayedExpansion
set "BACKUP_ROOT=E:\backup06.29-06.12101-130"
set "OUTPUT_ROOT=C:\Users\Nothospan Vision\Desktop\compressedvideo06.29-07.12"

echo BACKUP_ROOT is: "%BACKUP_ROOT%"
if not exist "%BACKUP_ROOT%" (
    echo ERROR: BACKUP_ROOT path does not exist. Check spelling/drive letter.
    pause
    exit /b 1
)

if not exist "%OUTPUT_ROOT%" mkdir "%OUTPUT_ROOT%"

for /L %%C in (101,1,160) do (
    set "CAMDIR=%BACKUP_ROOT%\%%C"
    if not exist "!CAMDIR!" (
        echo Skipping %%C - folder does not exist: "!CAMDIR!"
    ) else (
        echo.
        echo ========================================
        echo Processing camera: %%C
        echo ========================================
        set "OUTDIR=!OUTPUT_ROOT!\%%C"
        if not exist "!OUTDIR!" mkdir "!OUTDIR!"
        for %%F in ("!CAMDIR!\*.avi") do (
            set "OUTFILE=!OUTDIR!\%%~nF.mp4"
            set "SKIP=0"
            if exist "!OUTFILE!" (
                for %%S in ("!OUTFILE!") do (
                    if %%~zS LSS 10000 (
                        echo Found tiny/broken file, will re-compress: %%~nxF
                    ) else (
                        set "SKIP=1"
                    )
                )
            )
            if "!SKIP!"=="1" (
                echo   Skipping %%~nF.mp4 - already exists and looks valid.
            ) else (
                echo   Compressing: %%~nxF
                ffmpeg -y -i "%%F" -c:v libx264 -preset slow -crf 30 -fps_mode passthrough -c:a aac -b:a 64k "!OUTFILE!"
            )
        )
        echo Camera %%C done.
    )
)
echo.
echo ========================================
echo All cameras compressed!
echo ========================================
pause