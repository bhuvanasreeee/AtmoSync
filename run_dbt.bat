
@echo off
cd /d "C:\Users\Bhuvana\Desktop\AtmoSync"

echo ========================================
echo AtmoSync Automated dbt Execution
echo Started: %date% %time%
echo ========================================

call ".\dbt_venv\Scripts\dbt.exe" run --project-dir ".\atmosync" --select staging intermediate >> ".\logs\dbt_automation.log" 2>&1

if %ERRORLEVEL% EQU 0 (
    echo dbt execution completed successfully.
    powershell -NoProfile -ExecutionPolicy Bypass -File ".\notify_dbt.ps1" -Status SUCCESS
) else (
    echo dbt execution failed. Check logs\dbt_automation.log
    powershell -NoProfile -ExecutionPolicy Bypass -File ".\notify_dbt.ps1" -Status FAILED
)

echo Finished: %date% %time%
