# Read-only. Reports what is using space. Never deletes or moves anything.
param([string]$Drive = $env:SystemDrive, [int]$Top = 12)
$ErrorActionPreference = 'SilentlyContinue'
$Drive = $Drive.Substring(0,1).ToUpper() + ':'

# Adds up a folder without following links, so moved games are not counted twice.
function Get-FolderBytes([string]$Path) {
    $total = [long]0
    if (-not (Test-Path -LiteralPath $Path)) { return $total }
    $root = New-Object IO.DirectoryInfo $Path
    if ($root.Attributes -band [IO.FileAttributes]::ReparsePoint) { return $total }
    $stack = New-Object 'System.Collections.Generic.Stack[IO.DirectoryInfo]'
    $stack.Push($root)
    while ($stack.Count -gt 0) {
        $dir = $stack.Pop()
        try {
            foreach ($item in $dir.EnumerateFileSystemInfos()) {
                if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
                if ($item -is [IO.DirectoryInfo]) { $stack.Push($item) } else { $total += $item.Length }
            }
        } catch { }
    }
    return $total
}
function Format-GB([long]$b) { '{0,8:N2} GB' -f ($b / 1GB) }

$disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$Drive'"
'DRIVE {0}  free {1:N1} GB of {2:N1} GB' -f $Drive, ($disk.FreeSpace/1GB), ($disk.Size/1GB)
''
'OTHER DRIVES'
Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Where-Object { $_.DeviceID -ne $Drive } |
    ForEach-Object { '{0}  free {1:N1} GB of {2:N1} GB' -f $_.DeviceID, ($_.FreeSpace/1GB), ($_.Size/1GB) }
''
'TEMP AND CACHE FOLDERS'
$spots = [ordered]@{
    'User temp'              = $env:TEMP
    'Windows temp'           = "$env:WINDIR\Temp"
    'Windows Update cache'   = "$env:WINDIR\SoftwareDistribution\Download"
    'Chrome cache'           = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache"
    'Edge cache'             = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache"
    'Discord cache'          = "$env:APPDATA\discord\Cache"
    'NVIDIA shader cache'    = "$env:LOCALAPPDATA\NVIDIA\DXCache"
    'Crash dumps'            = "$env:LOCALAPPDATA\CrashDumps"
    'npm cache'              = "$env:LOCALAPPDATA\npm-cache"
    'pip cache'              = "$env:LOCALAPPDATA\pip\Cache"
}
foreach ($k in $spots.Keys) {
    $p = $spots[$k]
    if ($p -and $p.StartsWith($Drive, 'OrdinalIgnoreCase') -and (Test-Path -LiteralPath $p)) {
        '{0}  {1}  {2}' -f (Format-GB (Get-FolderBytes $p)), $k, $p
    }
}
''
"BIGGEST FOLDERS (top $Top)"
$parents = @($env:USERPROFILE, $env:LOCALAPPDATA, $env:APPDATA, $env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:ProgramData) |
    Where-Object { $_ -and $_.StartsWith($Drive, 'OrdinalIgnoreCase') }
$parents | ForEach-Object { Get-ChildItem -LiteralPath $_ -Directory -Force } |
    Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) -and $_.FullName -ne "$env:USERPROFILE\AppData" } |
    ForEach-Object { [pscustomobject]@{ Bytes = (Get-FolderBytes $_.FullName); Path = $_.FullName } } |
    Sort-Object Bytes -Descending | Select-Object -First $Top |
    ForEach-Object { '{0}  {1}' -f (Format-GB $_.Bytes), $_.Path }
''
'Scan only. Nothing was changed. Folders Windows would not let this script read are not counted.'
