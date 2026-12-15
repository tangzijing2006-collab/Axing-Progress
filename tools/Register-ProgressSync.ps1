#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateSet('codex', 'claude', 'chatgpt-work')]
    [string]$Agent
)

$ErrorActionPreference = 'Stop'
if ((Get-TimeZone).BaseUtcOffset -ne [TimeSpan]::FromHours(8) -or (Get-TimeZone).SupportsDaylightSavingTime) {
    throw 'This installer requires a fixed UTC+8 Windows timezone.'
}

$git = Get-Command git.exe -ErrorAction Stop
$source = Join-Path $PSScriptRoot 'Sync-Progress.ps1'
$repository = Split-Path -Parent $PSScriptRoot
$origin = & $git.Source -C $repository remote get-url origin
if ($LASTEXITCODE -ne 0 -or $origin -cne 'https://github.com/tangzijing2006-collab/Axing-Progress.git') {
    throw 'Configure the approved GitHub origin in this dedicated clone first.'
}
$gitDir = & $git.Source -C $repository rev-parse --absolute-git-dir
if ($LASTEXITCODE -ne 0) { throw 'Could not resolve the local Git metadata directory.' }
$script = Join-Path $gitDir 'axing-progress-scheduled-sync.ps1'
if (-not (Test-Path -LiteralPath $script)) {
    [IO.File]::Copy($source, $script)
}
if ((Get-FileHash -LiteralPath $script).Hash -ne (Get-FileHash -LiteralPath $source).Hash) {
    throw 'The installed script differs from the source. Review the change before updating the task.'
}

$user = [Security.Principal.WindowsIdentity]::GetCurrent().Name
$name = "Axing-Progress-Sync-$Agent"
$principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Limited
$arguments = '-NoProfile -NonInteractive -WindowStyle Hidden -File "{0}" -Agent {1} -Repository "{2}"' -f $script, $Agent, $repository
$action = New-ScheduledTaskAction -Execute (Join-Path $PSHOME 'pwsh.exe') -Argument $arguments -WorkingDirectory $repository
$triggers = @(New-ScheduledTaskTrigger -Daily -At '18:00')
$triggers += New-ScheduledTaskTrigger -AtLogOn -User $user
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -MultipleInstances IgnoreNew `
    -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 15) -ExecutionTimeLimit (New-TimeSpan -Minutes 5) `
    -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries

Register-ScheduledTask -TaskName $name -Action $action -Trigger $triggers -Principal $principal -Settings $settings
Get-ScheduledTaskInfo -TaskName $name
