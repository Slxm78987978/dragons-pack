# Dragons Pack updater. Runs before Minecraft starts (Prism pre-launch command).
# Adds or updates only the mods the server needs. Never touches settings, configs, worlds or mods you added yourself.
# Optional client-side mods you removed are only listed, never re-added.
param([string]$McDir)
$ErrorActionPreference = 'Stop'
$UpdaterVersion = 1
$Base = 'https://raw.githubusercontent.com/Slxm78987978/dragons-pack/main'
if (-not $McDir) { $McDir = Join-Path $PSScriptRoot 'minecraft' }
$mods = Join-Path $McDir 'mods'
$stateFile = Join-Path $McDir 'dragons-updater-state.json'
$logFile = Join-Path $McDir 'dragons-updater.log'
function Log($m) { "$(Get-Date -f 'yyyy-MM-dd HH:mm:ss') $m" | Add-Content $logFile }
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$wc = New-Object Net.WebClient
$wc.Headers.Add('User-Agent', 'dragons-pack-updater')

try { $man = $wc.DownloadString("$Base/manifest.json") | ConvertFrom-Json }
catch { Log "no manifest ($($_.Exception.Message)); starting the game as is"; exit 0 }

function Sha1($p) { (Get-FileHash $p -Algorithm SHA1).Hash.ToLower() }
$local = @{}
if (Test-Path $mods) {
    Get-ChildItem $mods -File | Where-Object { $_.Name -match '\.jar(\.disabled)?$' } | ForEach-Object { $local[(Sha1 $_.FullName)] = $_ }
} else { New-Item -ItemType Directory $mods | Out-Null }

$added = @(); $removed = @(); $failed = @(); $disabled = @(); $optMissing = @()
$want = @{}; foreach ($m in $man.mods) { $want[$m.sha1] = $m }

# 1. Old versions of pack mods (files this pack shipped before) are removed.
foreach ($h in @($local.Keys)) {
    if ($man.old -contains $h -and -not $want.ContainsKey($h)) {
        try { Remove-Item $local[$h].FullName -Force; $removed += $local[$h].Name; $local.Remove($h) } catch { $failed += "remove $($local[$h].Name)" }
    }
}
# 2. Needed mods are downloaded if missing; optional ones are only listed.
foreach ($m in $man.mods) {
    if ($local.ContainsKey($m.sha1)) {
        if ($local[$m.sha1].Name -like '*.disabled' -and $m.required) { $disabled += $m.name }
        continue
    }
    if (-not $m.required) { $optMissing += $m.name; continue }
    $dest = Join-Path $mods $m.file
    $tmp = "$dest.download"
    try {
        $wc.DownloadFile($m.url, $tmp)
        if ((Sha1 $tmp) -ne $m.sha1) { Remove-Item $tmp -Force; throw 'file check failed' }
        if (Test-Path $dest) { Remove-Item $dest -Force }
        Move-Item $tmp $dest
        $added += $m.name
    } catch { $failed += "$($m.name) ($($_.Exception.Message))"; if (Test-Path $tmp) { Remove-Item $tmp -Force } }
}
# 3. A newer updater is fetched for next time.
if ($man.updater_version -gt $UpdaterVersion) {
    try { $wc.DownloadFile("$Base/dragons-updater.ps1", "$PSCommandPath.new"); Move-Item "$PSCommandPath.new" $PSCommandPath -Force } catch { }
}

Log "added: $($added -join ', ') | removed: $($removed -join ', ') | failed: $($failed -join ', ') | optional missing: $($optMissing -join ', ')"

# Show a window only when something changed or the optional list is new.
$state = @{ optional = '' }
if (Test-Path $stateFile) { try { $state = Get-Content $stateFile -Raw | ConvertFrom-Json } catch { } }
$optKey = ($optMissing | Sort-Object) -join ';'
$newOpt = $optKey -ne $state.optional
@{ optional = $optKey } | ConvertTo-Json | Set-Content $stateFile
if ($added.Count -or $removed.Count -or $failed.Count -or $disabled.Count -or ($newOpt -and $optMissing.Count)) {
    $t = @("Dragons Pack update ($($man.version))", '')
    if ($added.Count) { $t += 'Downloaded:'; $t += $added | ForEach-Object { "  + $_" }; $t += '' }
    if ($removed.Count) { $t += 'Removed old versions:'; $t += $removed | ForEach-Object { "  - $_" }; $t += '' }
    if ($failed.Count) { $t += 'COULD NOT GET (you may not be able to join):'; $t += $failed | ForEach-Object { "  ! $_" }; $t += '' }
    if ($disabled.Count) { $t += 'Needed but turned off in Prism (turn them back on to join):'; $t += $disabled | ForEach-Object { "  * $_" }; $t += '' }
    if ($optMissing.Count) { $t += 'Optional mods you do not have (not needed to join, not re-added):'; $t += $optMissing | ForEach-Object { "  o $_" } }
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show(($t -join "`r`n"), 'Dragons Pack updater') | Out-Null
}
exit 0
