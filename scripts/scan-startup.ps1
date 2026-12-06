# Read-only. Lists what starts with Windows and the last boot time.
$ErrorActionPreference = 'SilentlyContinue'
$os = Get-CimInstance Win32_OperatingSystem
'LAST RESTART  {0}  ({1:N1} days ago)' -f $os.LastBootUpTime, ((Get-Date) - $os.LastBootUpTime).TotalDays
'MEMORY        {0:N1} GB in use of {1:N1} GB' -f (($os.TotalVisibleMemorySize - $os.FreePhysicalMemory)/1MB), ($os.TotalVisibleMemorySize/1MB)
''
'STARTS WITH WINDOWS'
# Task Manager stores on/off here: an even first byte means enabled, odd means disabled.
$state = @{}
foreach ($hive in 'HKCU:','HKLM:') {
    foreach ($sub in 'Run','Run32','StartupFolder') {
        $key = Get-Item "$hive\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\$sub"
        if ($key) { foreach ($n in $key.GetValueNames()) { $v = $key.GetValue($n); if ($v -is [byte[]] -and $v.Length) { $state["$hive|$sub|$n"] = ($v[0] % 2 -eq 0) } } }
    }
}
$rows = @()
$runKeys = @(
    @('HKCU:','Run','HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'),
    @('HKLM:','Run','HKLM:\Software\Microsoft\Windows\CurrentVersion\Run'),
    @('HKLM:','Run32','HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run')
)
foreach ($r in $runKeys) {
    $key = Get-Item $r[2]
    if ($key) { foreach ($n in $key.GetValueNames()) { if ($n) {
        $id = "$($r[0])|$($r[1])|$n"
        $on = if ($state.ContainsKey($id)) { $state[$id] } else { $true }
        $rows += [pscustomobject]@{ On = $on; Name = $n; Command = $key.GetValue($n) }
    } } }
}
$folders = @(@('HKCU:', [Environment]::GetFolderPath('Startup')), @('HKLM:', [Environment]::GetFolderPath('CommonStartup')))
foreach ($f in $folders) {
    Get-ChildItem -LiteralPath $f[1] -File | Where-Object { $_.Name -ne 'desktop.ini' } | ForEach-Object {
        $id = "$($f[0])|StartupFolder|$($_.Name)"
        $on = if ($state.ContainsKey($id)) { $state[$id] } else { $true }
        $rows += [pscustomobject]@{ On = $on; Name = $_.Name; Command = $_.FullName }
    }
}
$rows | Sort-Object @{e='On';Descending=$true}, Name | ForEach-Object { '{0,-4} {1}  ->  {2}' -f $(if ($_.On) {'ON'} else {'off'}), $_.Name, $_.Command }
''
'{0} on, {1} off' -f @($rows | Where-Object On).Count, @($rows | Where-Object { -not $_.On }).Count
''
'USING THE MOST MEMORY NOW'
Get-Process | Group-Object ProcessName | ForEach-Object { [pscustomobject]@{ Name = $_.Name; MB = ($_.Group | Measure-Object WorkingSet64 -Sum).Sum/1MB } } |
    Sort-Object MB -Descending | Select-Object -First 10 | ForEach-Object { '{0,7:N0} MB  {1}' -f $_.MB, $_.Name }
''
'Scan only. Nothing was changed. Store apps and scheduled tasks are not listed; Task Manager > Startup apps shows Store apps.'
