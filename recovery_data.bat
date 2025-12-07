@echo off
setlocal enabledelayedexpansion

:: ===============================
:: KONFIGURASI
:: ===============================
set SOURCE=D:\SimulasiDrive_D
set DEST=C:\SimulasiDrive_C\DataRecovery_%date:~-4%%date:~4,2%%date:~7,2%_%time:~0,2%%time:~3,2%%time:~6,2%
set LOG=%DEST%\log_recovery_v2.txt

mkdir "%DEST%" >nul 2>&1

echo ============= Recovery V2 ============= > "%LOG%"
echo Timestamp : %date% %time% >> "%LOG%"
echo. >> "%LOG%"
echo [Filter: hanya .pdf dan .docx] >> "%LOG%"

set /a countCopy=0
set /a countSkip=0
set /a total=0

:: ===============================
:: MULAI SCANNING FILE
:: ===============================
for /r "%SOURCE%" %%f in (*) do (
    set file=%%f
    set ext=%%~xf
    set /a total+=1

    if /i "!ext!"==".pdf" (
        echo ✔ %%~nxf → dicopy >> "%LOG%"
        xcopy "%%f" "%DEST%\" /Y >nul
        set /a countCopy+=1
    ) else if /i "!ext!"==".docx" (
        echo ✔ %%~nxf → dicopy >> "%LOG%"
        xcopy "%%f" "%DEST%\" /Y >nul
        set /a countCopy+=1
    ) else (
        echo ✖ %%~nxf → dilewati (format tidak diizinkan) >> "%LOG%"
        set /a countSkip+=1
    )
)

echo. >> "%LOG%"
echo [Progress] >> "%LOG%"
echo File berhasil disalin : !countCopy! >> "%LOG%"
echo File dilewati        : !countSkip! >> "%LOG%"
echo Total file diproses  : !total! >> "%LOG%"

echo. >> "%LOG%"
echo [Checksum Verification] >> "%LOG%"

:: ===============================
:: CHECKSUM
:: ===============================
for %%f in ("%DEST%\*.pdf" "%DEST%\*.docx") do (
    certutil -hashfile "%%f" SHA256 >> "%LOG%"
    echo -------------------------------------- >> "%LOG%"
)

echo. >> "%LOG%"
echo [Compression] >> "%LOG%"

:: ===============================
:: ZIP HASIL BACKUP
:: ===============================
powershell -command "Compress-Archive -Path '%DEST%\*' -DestinationPath '%DEST%.zip'" >nul

echo Backup telah dikompresi menjadi ZIP >> "%LOG%"
echo Selesai! >> "%LOG%"

echo.
echo Backup selesai!
echo Log tersimpan di:
echo %LOG%
pause
