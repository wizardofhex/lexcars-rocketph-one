<#
.SYNOPSIS
    Registers a Windows scheduled task to deploy lexcars at 7:05 AM daily.

.DESCRIPTION
    Run this once, with admin PowerShell, after deploy.ps1 is in place.
    Creates a Windows Task Scheduler entry that runs deploy.ps1 daily at 7:05 AM.

.EXAMPLE
    # In an admin PowerShell:
    .\register-task.ps1
#>

$scriptPath = Join-Path $PSScriptRoot "deploy.ps1"
if (-not (Test-Path $scriptPath)) {
    Write-Error "deploy.ps1 not found in $PSScriptRoot"
    exit 1
}

$taskName = "Lexcars Daily Deploy"
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`""
$trigger = New-ScheduledTaskTrigger -Daily -At "7:05 AM"
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -DontStopOnIdleEnd -ExecutionTimeLimit (New-TimeSpan -Minutes 10)
$principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Principal $principal -Force

Write-Host ""
Write-Host "Task '$taskName' registered." -ForegroundColor Green
Write-Host "It will run daily at 7:05 AM, calling: $scriptPath"
Write-Host ""
Write-Host "To run it now (smoke test):"
Write-Host "    Start-ScheduledTask -TaskName '$taskName'"
Write-Host ""
Write-Host "To unregister:"
Write-Host "    Unregister-ScheduledTask -TaskName '$taskName' -Confirm:`$false"
