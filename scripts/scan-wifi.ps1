# Read-only. Shows the connection, then compares pings to the router and to the internet.
param([int]$Count = 15)
$ErrorActionPreference = 'SilentlyContinue'
function Test-Ping([string]$Target, [int]$N) {
    $p = New-Object Net.NetworkInformation.Ping
    $times = @()
    for ($i = 0; $i -lt $N; $i++) {
        try { $r = $p.Send($Target, 1500); if ($r.Status -eq 'Success') { $times += $r.RoundtripTime } } catch { }
        Start-Sleep -Milliseconds 200
    }
    if ($times.Count) {
        $m = $times | Measure-Object -Average -Maximum
        '{0}/{1} answered, average {2:N0} ms, worst {3:N0} ms' -f $times.Count, $N, $m.Average, $m.Maximum
    } else { "0/$N answered" }
}
$cfg = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1
if (-not $cfg) { 'No active internet connection found.'; return }
$ad = Get-NetAdapter -InterfaceIndex $cfg.InterfaceIndex
'CONNECTION  {0}  ({1})  link speed {2}' -f $ad.Name, $ad.InterfaceDescription, $ad.LinkSpeed
if ($ad.PhysicalMediaType -match '802.11') {
    # Leaves out network names and hardware addresses so the output is safe to share.
    netsh wlan show interfaces | Where-Object { $_ -notmatch 'SSID|GUID|Physical address|Profile' -and $_.Trim() }
} else { 'This PC is not using Wi-Fi for its main connection.' }
''
'ROUTER      ' + (Test-Ping $cfg.IPv4DefaultGateway[0].NextHop $Count)
'INTERNET    ' + (Test-Ping '1.1.1.1' $Count)
$sw = [Diagnostics.Stopwatch]::StartNew()
$dns = Resolve-DnsName 'example.com' -Type A -DnsOnly
if ($dns) { 'DNS LOOKUP  {0} ms' -f $sw.ElapsedMilliseconds } else { 'DNS LOOKUP  failed' }
''
'Scan only. Nothing was changed. Some routers ignore pings, so 0 answers from the router alone is not proof of a fault.'
