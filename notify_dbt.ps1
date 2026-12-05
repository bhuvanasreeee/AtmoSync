
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("SUCCESS", "FAILED")]
    [string]$Status,

    [string]$LogPath = ".\logs\dbt_automation.log"
)

# Get execution details
$ProjectPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$NotificationLog = Join-Path $ProjectPath "logs\notification.log"
$Time = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

# Prepare notification
if ($Status -eq "SUCCESS") {
    $Subject = "AtmoSync dbt Pipeline - SUCCESS"
    $Message = "AtmoSync dbt pipeline completed successfully."
}
else {
    $Subject = "AtmoSync dbt Pipeline - FAILED"
    $Message = "AtmoSync dbt pipeline failed. Please check the execution log."
}

$Details = @"

Time: $Time
Status: $Status
Message: $Message
Execution Log: $LogPath
----------------------------------------
"@

# Record notification
Add-Content -Path $NotificationLog -Value $Details

Write-Host $Message -ForegroundColor Green
Write-Host "Notification record saved to logs\notification.log"

# Send email only when SMTP settings are configured
if (
    $env:SMTP_SERVER -and
    $env:SMTP_USER -and
    $env:SMTP_PASSWORD -and
    $env:ALERT_TO
) {
    try {
        $SecurePassword = ConvertTo-SecureString $env:SMTP_PASSWORD -AsPlainText -Force
        $Credential = New-Object System.Management.Automation.PSCredential(
            $env:SMTP_USER, $SecurePassword
        )

        Send-MailMessage `
            -SmtpServer $env:SMTP_SERVER `
            -Port 587 `
            -UseSsl `
            -Credential $Credential `
            -From $env:SMTP_USER `
            -To $env:ALERT_TO `
            -Subject $Subject `
            -Body $Message

        Write-Host "Email notification sent successfully." -ForegroundColor Green
    }
    catch {
        Write-Host "Email delivery failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}
else {
    Write-Host "Email not configured. Notification was recorded locally."
}
