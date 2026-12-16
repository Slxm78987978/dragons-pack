$Base = 'https://raw.githubusercontent.com/Slxm78987978/dragons-pack/main'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.Windows.Forms
if (Get-Process prismlauncher -ErrorAction SilentlyContinue) {
    [System.Windows.Forms.MessageBox]::Show('Close Prism Launcher first, then run this again.', 'Dragons Pack updater') | Out-Null; return
}
$roots = @("$env:APPDATA\PrismLauncher\instances", "$env:LOCALAPPDATA\PrismLauncher\instances", "$env:USERPROFILE\scoop\persist\prismlauncher\instances") | Where-Object { Test-Path $_ }
$inst = foreach ($r in $roots) { Get-ChildItem $r -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'minecraft\mods\sethfixes-*.jar') } }
if (-not $inst) { [System.Windows.Forms.MessageBox]::Show('Could not find the Dragons Pack in Prism. Import the pack zip first.', 'Dragons Pack updater') | Out-Null; return }
$cmd = 'PreLaunchCommand="powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File \"$INST_DIR/dragons-updater.ps1\" \"$INST_MC_DIR\""'
$done = @()
foreach ($i in $inst) {
    $src = (Resolve-Path (Join-Path $PSScriptRoot 'dragons-updater.ps1')).Path
    $dst = Join-Path $i.FullName 'dragons-updater.ps1'
    if ((Test-Path $dst) -and ((Resolve-Path $dst).Path -eq $src)) { } else { Copy-Item $src $dst -Force }
    $cfg = Join-Path $i.FullName 'instance.cfg'
    $lines = @(Get-Content $cfg)
    $lines = $lines | Where-Object { $_ -notmatch '^(PreLaunchCommand|OverrideCommands)=' }
    $at = [Array]::IndexOf($lines, '[General]')
    $new = @('OverrideCommands=true', $cmd)
    if ($at -ge 0) { $lines = $lines[0..$at] + $new + $lines[($at + 1)..($lines.Count - 1)] } else { $lines = @('[General]') + $new + $lines }
    Set-Content $cfg $lines -Encoding UTF8
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $i.FullName 'dragons-updater.ps1') (Join-Path $i.FullName 'minecraft')
    $done += $i.Name
}
[System.Windows.Forms.MessageBox]::Show("Updater installed for: $($done -join ', ')`r`nFrom now on it checks for pack updates every time you press Play.", 'Dragons Pack updater') | Out-Null
