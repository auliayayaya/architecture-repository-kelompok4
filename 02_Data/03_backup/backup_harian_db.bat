
@echo off
set DB=pustaka_nusa
set "BACKUP_DIR=D:\pustaka_nusa\backup"
set "MYSQL=D:\xampp\mysql\bin"

if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"

for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set TGL=%%i

"%MYSQL%\mysqldump.exe" -u root --routines --triggers --events --single-transaction --databases %DB% -r "%BACKUP_DIR%\backup_%DB%_%TGL%.sql"

exit /b %ERRORLEVEL%
