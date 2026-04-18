$ErrorActionPreference = 'Stop'

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$exePath = Join-Path $projectRoot 'build\windows\x64\runner\Release\task_tracking.exe'

Push-Location $projectRoot
try {
    flutter build windows --release
} finally {
    Pop-Location
}

if (-not (Test-Path -LiteralPath $exePath)) {
    throw "Release executable was not found at $exePath"
}

$desktop = [Environment]::GetFolderPath('Desktop')
$shortcutPath = Join-Path $desktop 'Task Tracker.lnk'
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = $exePath
$shortcut.WorkingDirectory = Split-Path -Parent $exePath
$shortcut.Description = 'Task Tracker'
$shortcut.Save()

$runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$startupApprovedKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
$startupValueName = 'task_tracking'
$startupValue = '"' + $exePath + '"'

New-Item -Path $runKey -Force | Out-Null
New-ItemProperty -Path $runKey -Name $startupValueName -Value $startupValue -PropertyType String -Force | Out-Null

New-Item -Path $startupApprovedKey -Force | Out-Null
[byte[]]$startupApprovedBytes = 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
New-ItemProperty -Path $startupApprovedKey -Name $startupValueName -Value $startupApprovedBytes -PropertyType Binary -Force | Out-Null

Start-Process -FilePath $exePath -WorkingDirectory (Split-Path -Parent $exePath)

Write-Host "Task Tracker was built and launched."
Write-Host "A desktop shortcut was created at: $shortcutPath"
Write-Host "Windows startup registration was enabled for: $exePath"
