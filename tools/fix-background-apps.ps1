# Keeps Windhawk (and Claude's Remote Control) running while you're away. Run as administrator.
# 1. The "Run Windhawk" task used Task Scheduler's defaults, which stop Windhawk when the laptop switches to battery
#    (a power cut or unplugging), skip starting it at sign-in on battery, and stop it after 3 days.
# 2. Windows Update restarted the PC by itself at night (Dec 9, 2:20 AM), closing everything. With this policy,
#    updates still install but the restart waits until you do it, as long as you're signed in.

$ErrorActionPreference = 'Stop'
$log = Join-Path $PSScriptRoot 'fix-background-apps.log'
try {
    $t = Get-ScheduledTask -TaskName 'Run Windhawk'
    $s = $t.Settings
    $s.ExecutionTimeLimit = 'PT0S'
    $s.DisallowStartIfOnBatteries = $false
    $s.StopIfGoingOnBatteries = $false
    $s.IdleSettings.StopOnIdleEnd = $false
    $s.RestartCount = 3
    $s.RestartInterval = 'PT1M'
    Set-ScheduledTask -TaskName 'Run Windhawk' -Settings $s | Out-Null

    $au = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'
    if (-not (Test-Path $au)) { New-Item -Path $au -Force | Out-Null }
    Set-ItemProperty -Path $au -Name NoAutoRebootWithLoggedOnUsers -Value 1 -Type DWord

    $t = Get-ScheduledTask -TaskName 'Run Windhawk'
    "OK $(Get-Date): limit=$($t.Settings.ExecutionTimeLimit) noStartOnBattery=$($t.Settings.DisallowStartIfOnBatteries) stopOnBattery=$($t.Settings.StopIfGoingOnBatteries) restarts=$($t.Settings.RestartCount) noAutoReboot=$((Get-ItemProperty $au).NoAutoRebootWithLoggedOnUsers)" | Set-Content $log
}
catch { "FAILED $(Get-Date): $_" | Set-Content $log }
