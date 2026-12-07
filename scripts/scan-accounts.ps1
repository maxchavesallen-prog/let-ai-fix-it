# Read-only. Lists the user accounts on this PC. Passwords are not read.
$ErrorActionPreference = 'SilentlyContinue'
if (-not (Get-Command Get-LocalUser)) { 'This PC does not have the command this scan needs. Run "net user" instead.'; return }
$admins = @(Get-LocalGroupMember -SID 'S-1-5-32-544' | ForEach-Object { $_.SID.Value })
$me = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
# Windows creates these itself. The last part of the ID is always the same.
$builtIn = @{ '500' = 'built-in Administrator'; '501' = 'built-in Guest'; '503' = 'built-in DefaultAccount'; '504' = 'built-in WDAGUtilityAccount (Defender)' }
$users = @(Get-LocalUser)
'USER ACCOUNTS ON THIS PC'
foreach ($u in ($users | Sort-Object @{e='Enabled';Descending=$true}, Name)) {
    $sid = $u.SID.Value
    $notes = @()
    if ($sid -eq $me) { $notes += 'signed in now' }
    $kind = $builtIn[$sid.Split('-')[-1]]
    if ($kind) { $notes += $kind }
    if ($admins -contains $sid) { $notes += 'administrator' }
    if ($u.Description -and -not $kind) { $notes += "description: $($u.Description)" }
    $notes += if ($u.LastLogon) { 'last sign-in {0:N0} days ago' -f ((Get-Date) - $u.LastLogon).TotalDays } else { 'no sign-in recorded' }
    '{0,-4} {1}  ({2})' -f $(if ($u.Enabled) {'ON'} else {'off'}), $u.Name, ($notes -join ', ')
}
''
$b = @($users | Where-Object { $builtIn.ContainsKey($_.SID.Value.Split('-')[-1]) }).Count
'{0} accounts: {1} come with Windows, {2} were added. {3} on, {4} off.' -f $users.Count, $b, ($users.Count - $b), @($users | Where-Object Enabled).Count, @($users | Where-Object { -not $_.Enabled }).Count
''
'Scan only. Nothing was changed. "No sign-in recorded" is common and does not prove an account is unused. Work or school accounts may not be listed.'
