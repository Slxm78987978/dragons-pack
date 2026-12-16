# Dragons Pack updater. Runs before Minecraft starts (Prism pre-launch command), or with -Install from the installer.
# Adds or updates only the mods the server needs. Never touches settings, configs, worlds or mods you added yourself.
# Optional client-side mods you removed are only listed, never re-added.
param([string]$McDir, [switch]$Install, [switch]$Manage)
$ErrorActionPreference = 'Stop'
$Base = 'https://raw.githubusercontent.com/Slxm78987978/dragons-pack/main'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# ---------------------------------------------------------------- window
$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Dragons Pack" Width="880" Height="640" WindowStartupLocation="CenterScreen" ResizeMode="NoResize"
        WindowStyle="None" AllowsTransparency="False" Background="#1B1B1B" Topmost="True" FontFamily="Segoe UI">
  <Window.Resources>
    <Style x:Key="Btn" TargetType="Button">
      <Setter Property="Foreground" Value="White"/><Setter Property="FontSize" Value="15"/><Setter Property="FontWeight" Value="Bold"/>
      <Setter Property="Cursor" Value="Hand"/><Setter Property="Height" Value="40"/><Setter Property="MinWidth" Value="150"/>
      <Setter Property="Template"><Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="o" Background="#000000" Padding="2">
            <Border x:Name="f" Background="#6B6B6B" BorderThickness="2,2,2,3" BorderBrush="#A8A8A8">
              <Border BorderThickness="0,0,0,3" BorderBrush="#4A4A4A">
                <TextBlock Text="{TemplateBinding Content}" HorizontalAlignment="Center" VerticalAlignment="Center" Margin="18,0">
                  <TextBlock.Effect><DropShadowEffect ShadowDepth="2" Direction="-45" BlurRadius="0" Color="#3A3A3A" Opacity="1"/></TextBlock.Effect>
                </TextBlock>
              </Border>
            </Border>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="f" Property="Background" Value="#7E8FC9"/><Setter TargetName="f" Property="BorderBrush" Value="#C4CEF0"/></Trigger>
            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="f" Property="Background" Value="#3A3A3A"/><Setter TargetName="f" Property="BorderBrush" Value="#505050"/><Setter Property="Foreground" Value="#8A8A8A"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value></Setter>
    </Style>
  </Window.Resources>
  <Border BorderBrush="#000000" BorderThickness="3">
   <Border BorderBrush="#3C3C3C" BorderThickness="2">
    <Grid>
      <Grid.RowDefinitions><RowDefinition Height="86"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="70"/></Grid.RowDefinitions>
      <!-- header: dirt-and-grass style band, drawn as plain blocks -->
      <Grid x:Name="Head" Grid.Row="0">
        <Grid.Background>
          <DrawingBrush TileMode="Tile" Viewport="0,0,32,32" ViewportUnits="Absolute">
            <DrawingBrush.Drawing><DrawingGroup>
              <GeometryDrawing Brush="#5B3F2A" Geometry="M0,0 H32 V32 H0Z"/>
              <GeometryDrawing Brush="#6E4E35" Geometry="M0,0 H8 V8 H0Z M16,8 H24 V16 H16Z M8,20 H16 V28 H8Z M24,24 H32 V32 H24Z"/>
              <GeometryDrawing Brush="#4A3221" Geometry="M24,0 H32 V8 H24Z M8,8 H16 V16 H8Z M0,24 H8 V32 H0Z M20,16 H28 V20 H20Z"/>
            </DrawingGroup></DrawingBrush.Drawing>
          </DrawingBrush>
        </Grid.Background>
        <Rectangle Height="14" VerticalAlignment="Top" Fill="#4E8A2E"/>
        <Rectangle Height="4" VerticalAlignment="Top" Margin="0,14,0,0" Fill="#3B6B22"/>
        <Rectangle Fill="#000000" Opacity="0.35"/>
        <StackPanel VerticalAlignment="Center" Margin="22,10,0,0">
          <TextBlock x:Name="Title" Text="DRAGONS PACK" Foreground="White" FontSize="30" FontWeight="Black" FontFamily="Segoe UI Black">
            <TextBlock.Effect><DropShadowEffect ShadowDepth="3" Direction="-45" BlurRadius="0" Color="#000000" Opacity="0.9"/></TextBlock.Effect>
          </TextBlock>
          <TextBlock x:Name="Sub" Text="Checking for updates" Foreground="#FFE066" FontSize="14" FontWeight="Bold">
            <TextBlock.Effect><DropShadowEffect ShadowDepth="2" Direction="-45" BlurRadius="0" Color="#000000" Opacity="0.9"/></TextBlock.Effect>
          </TextBlock>
        </StackPanel>
        <Button x:Name="X" Content="X" Width="34" Height="30" HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,8,8,0"
                Background="Transparent" Foreground="White" BorderThickness="0" FontWeight="Bold" Cursor="Hand"/>
      </Grid>
      <!-- what this does -->
      <Border Grid.Row="1" Background="#242424" BorderBrush="#000000" BorderThickness="0,0,0,2" Padding="22,10">
        <TextBlock x:Name="Intro" Foreground="#CFCFCF" FontSize="13" TextWrapping="Wrap"
          Text="This updater runs every time you press Play. It downloads only the mods the server needs that you are missing or have an old version of, and removes old pack versions. It never changes your settings, worlds or mods you added yourself. On the right you can turn client-side mods on or off: they only change your own game, so you can still join without them."/>
      </Border>
      <!-- body -->
      <Grid Grid.Row="2" Margin="22,14,22,0">
        <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="16"/><ColumnDefinition Width="370"/></Grid.ColumnDefinitions>
        <Grid Grid.Column="0">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
        <TextBlock x:Name="Status" Grid.Row="0" Text="Connecting..." Foreground="#E0E0E0" FontSize="14" TextTrimming="CharacterEllipsis"/>
        <Border Grid.Row="1" Margin="0,8,0,10" Height="22" Background="#000000" Padding="2">
          <Grid x:Name="Track" Background="#2A2A2A">
            <Border x:Name="Fill" HorizontalAlignment="Left" Width="0" Background="#3C8527" BorderThickness="0,3,0,3" BorderBrush="#5DBB3B"/>
            <TextBlock x:Name="Pct" Text="" Foreground="White" FontSize="12" FontWeight="Bold" HorizontalAlignment="Center" VerticalAlignment="Center">
              <TextBlock.Effect><DropShadowEffect ShadowDepth="1" BlurRadius="0" Color="#000000"/></TextBlock.Effect>
            </TextBlock>
          </Grid>
        </Border>
        <Border Grid.Row="2" Background="#111111" BorderBrush="#000000" BorderThickness="2">
          <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="10,6">
            <TextBlock x:Name="Log" Foreground="#BDBDBD" FontSize="13" FontFamily="Consolas" TextWrapping="Wrap"/>
          </ScrollViewer>
        </Border>
        </Grid>
        <Grid Grid.Column="2">
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
          <TextBlock Grid.Row="0" Text="CLIENT-SIDE MODS" Foreground="White" FontSize="15" FontWeight="Black">
            <TextBlock.Effect><DropShadowEffect ShadowDepth="2" Direction="-45" BlurRadius="0" Color="#000000"/></TextBlock.Effect>
          </TextBlock>
          <TextBlock Grid.Row="1" Margin="0,2,0,8" Foreground="#9A9A9A" FontSize="12" TextWrapping="Wrap"
            Text="Green arrow = on (click to turn off). Red X = off (click to turn on). Changes apply next time the game starts."/>
          <Border Grid.Row="2" Background="#111111" BorderBrush="#000000" BorderThickness="2">
            <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel x:Name="ModList" Margin="4"/></ScrollViewer>
          </Border>
        </Grid>
      </Grid>
      <!-- footer -->
      <StackPanel Grid.Row="3" Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,22,0">
        <TextBlock x:Name="Auto" Foreground="#8A8A8A" FontSize="12" VerticalAlignment="Center" Margin="0,0,14,0"/>
        <Button x:Name="Go" Style="{StaticResource Btn}" Content="PLEASE WAIT" IsEnabled="False"/>
      </StackPanel>
    </Grid>
   </Border>
  </Border>
</Window>
'@
$win = [Windows.Markup.XamlReader]::Parse($xaml)
$ui = @{}; foreach ($n in 'Head','Title','Sub','X','Status','Track','Fill','Pct','Log','Auto','Go','ModList','Intro') { $ui[$n] = $win.FindName($n) }
$script:closed = $false; $script:cancel = $false; $script:touched = $false
$win.Add_Closed({ $script:closed = $true })
$ui.Head.Add_MouseLeftButtonDown({ try { $win.DragMove() } catch { } })
$ui.X.Add_Click({ $script:cancel = $true; $win.Close() })
$ui.Go.Add_Click({ $win.Close() })
$shown = $false
function Pump { $f = New-Object Windows.Threading.DispatcherFrame
    [Windows.Threading.Dispatcher]::CurrentDispatcher.BeginInvoke([Windows.Threading.DispatcherPriority]::Background, [Windows.Threading.DispatcherOperationCallback]{ param($x) $x.Continue = $false; $null }, $f) | Out-Null
    [Windows.Threading.Dispatcher]::PushFrame($f) }
function Show-Win { if (-not $script:shown) { $win.Show(); $script:shown = $true }; Pump }
function Say($s) { $ui.Status.Text = $s; if ($script:shown) { Pump } }
function Add-Line($s, $color) {
    $r = New-Object Windows.Documents.Run ($s + "`n")
    if ($color) { $r.Foreground = (New-Object Windows.Media.BrushConverter).ConvertFromString($color) }
    $ui.Log.Inlines.Add($r); if ($script:shown) { Pump } }
function Bar($frac, $text) { $w = [Math]::Max(0, [Math]::Min(1, $frac)) * ($ui.Track.ActualWidth); if ($w -lt 0) { $w = 0 }; $ui.Fill.Width = $w; $ui.Pct.Text = $text; if ($script:shown) { Pump } }
function Finish($button, $autoSec) {
    $ui.Go.Content = $button; $ui.Go.IsEnabled = $true
    $end = if ($autoSec) { (Get-Date).AddSeconds($autoSec) } else { $null }
    while (-not $script:closed) {
        if ($end -and $script:touched) { $end = $null; $ui.Auto.Text = '' }
        if ($end) { $left = [int][Math]::Ceiling(($end - (Get-Date)).TotalSeconds); if ($left -le 0) { $win.Close(); break }; $ui.Auto.Text = "Continuing in $left s" }
        Pump; Start-Sleep -Milliseconds 40 }
}
function Fail-Win($title, $msg) { $ui.Sub.Text = $title; $ui.Status.Text = $msg; $ui.Fill.Background = '#A83232'; Show-Win; Bar 1 ''; Finish 'CLOSE' 0 }

# ---------------------------------------------------------------- download with progress
function Get-File($url, $dest, $name, $size, [ref]$doneBytes, $totalBytes) {
    $req = [Net.WebRequest]::Create($url); if ($req -is [Net.HttpWebRequest]) { $req.UserAgent = 'dragons-pack-updater'; $req.AllowAutoRedirect = $true }; $req.Timeout = 30000
    $resp = $req.GetResponse(); $in = $resp.GetResponseStream(); $out = [IO.File]::Create($dest)
    try {
        $buf = New-Object byte[] 65536; $last = [DateTime]::MinValue
        while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) {
            if ($script:cancel) { throw 'cancelled' }
            $out.Write($buf, 0, $n); $doneBytes.Value += $n
            if (((Get-Date) - $last).TotalMilliseconds -gt 80) {
                $last = Get-Date
                Bar ($doneBytes.Value / [Math]::Max(1, $totalBytes)) ('{0:N1} / {1:N1} MB' -f ($doneBytes.Value / 1MB), ($totalBytes / 1MB))
            }
        }
    } finally { $out.Close(); $in.Close(); $resp.Close() }
}
function Sha1($p) { (Get-FileHash $p -Algorithm SHA1).Hash.ToLower() }


# ---------------------------------------------------------------- client-side mod switches
# What each optional mod does, and which other optional mods it needs.
$Info = [ordered]@{
    'DistantHorizons'                  = @('Distant Horizons', 'Shows terrain far past your render distance.', @())
    'Essential'                        = @('Essential', 'Friends list, screenshots and cosmetics menu.', @())
    'ImmediatelyFast'                  = @('ImmediatelyFast', 'Faster drawing of the HUD and text (more FPS).', @())
    'InventoryProfilesNext'            = @('Inventory Profiles Next', 'Sort buttons and auto-refill for your inventory.', @('libIPN'))
    'libIPN'                           = @('libIPN', 'Library that Inventory Profiles Next needs.', @())
    'ShoulderSurfing'                  = @('Shoulder Surfing', 'Over-the-shoulder third-person camera.', @())
    'embeddium'                        = @('Embeddium', 'Big FPS boost. Shaders (Oculus) need it.', @())
    'oculus'                           = @('Oculus', 'Shader support.', @('embeddium'))
    'entity_texture_features'          = @('Entity Texture Features', 'Better mob textures (glowing eyes, variants).', @())
    'entity_model_features'            = @('Entity Model Features', 'Custom mob models from resource packs.', @('entity_texture_features'))
    'emf_compat_core'                  = @('EMF Compat Core', 'Lets the model mods work together.', @('entity_model_features'))
    'emf_compat_not_enough_animations' = @('EMF + Animations Compat', 'Lets the model and animation mods work together.', @('emf_compat_core', 'notenoughanimations'))
    'entityculling'                    = @('Entity Culling', 'Skips drawing mobs you cannot see (more FPS).', @())
    'keyhints'                         = @('Key Hints', 'On-screen hints for the pack''s keys.', @())
    'notenoughanimations'              = @('Not Enough Animations', 'Extra first and third-person animations.', @())
    'spatial-gui'                      = @('Spatial GUI', '3D look for inventory screens.', @())
    'waveycapes'                       = @('Wavey Capes', 'Capes that move in the wind.', @())
}
function Key-Of($m) { foreach ($k in $Info.Keys) { if ($m.file -like "$k*") { return $k } }; return $null }
function Find-Local($m) {
    $on = Join-Path $script:modsDir $m.file; $off = "$on.disabled"
    if (Test-Path $on) { return @{ state = 'on'; path = $on } }
    if (Test-Path $off) { return @{ state = 'off'; path = $off } }
    $h = $script:localByHash[$m.sha1]
    if ($h -and (Test-Path $h.FullName)) { return @{ state = $(if ($h.Name -like '*.disabled') { 'off' } else { 'on' }); path = $h.FullName } }
    return @{ state = 'missing'; path = $null }
}
function Set-Mod($m, [bool]$on) {
    $l = Find-Local $m
    if ($on -and $l.state -eq 'off') { Rename-Item $l.path ([IO.Path]::GetFileName($l.path) -replace '\.disabled$', '') }
    elseif ($on -and $l.state -eq 'missing') {
        $dest = Join-Path $script:modsDir $m.file; $tmp = "$dest.download"; $d = [long]0
        Say "Downloading $($m.name)..."
        Get-File $m.url $tmp $m.name $m.size ([ref]$d) ([long]$m.size)
        if ((Sha1 $tmp) -ne $m.sha1) { Remove-Item $tmp -Force; throw 'file check failed' }
        Move-Item $tmp $dest; Say "Downloaded $($m.name)."
    }
    elseif (-not $on -and $l.state -eq 'on') { Rename-Item $l.path ([IO.Path]::GetFileName($l.path) + '.disabled') }
}
$IconOn  = 'M9,1 L17,10 H12 V17 H6 V10 H1 Z'
$IconOff = 'M3,1 L9,7 L15,1 L17,3 L11,9 L17,15 L15,17 L9,11 L3,17 L1,15 L7,9 L1,3 Z'
function Build-ModList {
    $ui.ModList.Children.Clear()
    $opt = @($script:man.mods | Where-Object { -not $_.required })
    foreach ($m in $opt) {
        $k = Key-Of $m; $title = $m.name; $desc = ''
        if ($k) { $title = $Info[$k][0]; $desc = $Info[$k][1] }
        $l = Find-Local $m
        $row = New-Object Windows.Controls.Border; $row.Background = '#1E1E1E'; $row.BorderBrush = '#000000'; $row.BorderThickness = '0,0,0,1'; $row.Padding = '8,6'
        $g = New-Object Windows.Controls.Grid
        $c1 = New-Object Windows.Controls.ColumnDefinition; $c2 = New-Object Windows.Controls.ColumnDefinition; $c2.Width = 'Auto'
        $g.ColumnDefinitions.Add($c1); $g.ColumnDefinitions.Add($c2)
        $sp = New-Object Windows.Controls.StackPanel
        $t = New-Object Windows.Controls.TextBlock; $t.Text = $title; $t.Foreground = $(if ($l.state -eq 'on') { '#FFFFFF' } else { '#8A8A8A' }); $t.FontWeight = 'Bold'; $t.FontSize = 13
        $d = New-Object Windows.Controls.TextBlock; $d.Text = $(if ($l.state -eq 'missing') { "$desc (not installed - turning it on downloads it)" } else { $desc }); $d.Foreground = '#9A9A9A'; $d.FontSize = 11; $d.TextWrapping = 'Wrap'
        $sp.Children.Add($t) | Out-Null; $sp.Children.Add($d) | Out-Null
        $b = New-Object Windows.Controls.Button; $b.Width = 40; $b.Height = 34; $b.Cursor = 'Hand'; $b.Margin = '8,0,0,0'
        $b.Background = $(if ($l.state -eq 'on') { '#1F3A14' } else { '#3A1414' }); $b.BorderBrush = '#000000'; $b.BorderThickness = 2
        $b.ToolTip = $(if ($l.state -eq 'on') { 'On - click to turn off' } else { 'Off - click to turn on' })
        $path = New-Object Windows.Shapes.Path
        $path.Data = [Windows.Media.Geometry]::Parse($(if ($l.state -eq 'on') { $IconOn } else { $IconOff }))
        $path.Fill = $(if ($l.state -eq 'on') { '#5DD039' } else { '#E04040' }); $path.Stroke = '#000000'; $path.StrokeThickness = 1
        $b.Content = $path; $b.Tag = $m
        $b.Add_Click({
            param($sender, $e)
            $script:touched = $true
            $mm = $sender.Tag; $k2 = Key-Of $mm; $turnOn = (Find-Local $mm).state -ne 'on'
            try {
                $todo = @($mm)
                if ($turnOn -and $k2) { foreach ($dep in $Info[$k2][2]) { $todo += @($script:man.mods | Where-Object { -not $_.required -and (Key-Of $_) -eq $dep }) } }
                if (-not $turnOn -and $k2) { foreach ($o in $script:man.mods) { $ko = Key-Of $o; if ($ko -and ($Info[$ko][2] -contains $k2) -and -not $o.required) { $todo += $o } } }
                foreach ($x in $todo) { Set-Mod $x $turnOn }
                $names = ($todo | ForEach-Object { $kk = Key-Of $_; if ($kk) { $Info[$kk][0] } else { $_.name } }) -join ', '
                Say $(if ($turnOn) { "Turned on: $names" } else { "Turned off: $names" })
            } catch { Say "Could not change $($mm.name): $($_.Exception.Message). Close Minecraft first." }
            Build-ModList
        })
        [Windows.Controls.Grid]::SetColumn($b, 1)
        $g.Children.Add($sp) | Out-Null; $g.Children.Add($b) | Out-Null
        $row.Child = $g
        $ui.ModList.Children.Add($row) | Out-Null
    }
}

# ---------------------------------------------------------------- update one instance
function Update-Instance($McDir, [bool]$alwaysShow) {
    $mods = Join-Path $McDir 'mods'
    $stateFile = Join-Path $McDir 'dragons-updater-state.json'
    $logFile = Join-Path $McDir 'dragons-updater.log'
    if ($alwaysShow) { Show-Win }
    Say 'Checking for updates...'
    $wc = New-Object Net.WebClient; $wc.Headers.Add('User-Agent', 'dragons-pack-updater')
    try { $man = $wc.DownloadString("$Base/manifest.json") | ConvertFrom-Json }
    catch { "$(Get-Date -f s) no manifest: $($_.Exception.Message)" | Add-Content $logFile; if ($alwaysShow) { Add-Line "Could not reach the update server. Check your internet." '#FF6B6B' }; return }
    if (-not (Test-Path $mods)) { New-Item -ItemType Directory $mods | Out-Null }
    Say 'Checking your mods...'
    $local = @{}
    Get-ChildItem $mods -File | Where-Object { $_.Name -match '\.jar(\.disabled)?$' } | ForEach-Object { $local[(Sha1 $_.FullName)] = $_ }
    $script:man = $man; $script:modsDir = $mods; $script:localByHash = $local
    $want = @{}; foreach ($m in $man.mods) { $want[$m.sha1] = $m }
    $old = @($local.Keys | Where-Object { $man.old -contains $_ -and -not $want.ContainsKey($_) })
    $get = @($man.mods | Where-Object { $_.required -and -not $local.ContainsKey($_.sha1) })
    $disabled = @($man.mods | Where-Object { $_.required -and $local.ContainsKey($_.sha1) -and $local[$_.sha1].Name -like '*.disabled' } | ForEach-Object { $_.name })
    $optMissing = @($man.mods | Where-Object { -not $_.required -and -not $local.ContainsKey($_.sha1) } | ForEach-Object { $_.name })
    $state = $null; if (Test-Path $stateFile) { try { $state = Get-Content $stateFile -Raw | ConvertFrom-Json } catch { } }
    $optKey = ($optMissing | Sort-Object) -join ';'
    $newOpt = (-not $state) -or ($optKey -ne $state.optional)
    $needWin = $alwaysShow -or $old.Count -or $get.Count -or $disabled.Count -or ($newOpt -and $optMissing.Count)
    if (-not $needWin) { "$(Get-Date -f s) up to date" | Add-Content $logFile; return }
    Show-Win
    $ui.Sub.Text = "Pack version $($man.version)"
    $added = @(); $failed = @()
    foreach ($h in $old) {
        try { Remove-Item $local[$h].FullName -Force; Add-Line "-  removed old $($local[$h].Name)" '#9E9E9E' } catch { $failed += $local[$h].Name; Add-Line "!  could not remove $($local[$h].Name)" '#FF6B6B' }
    }
    $total = [long](($get | Measure-Object size -Sum).Sum); $done = [long]0; $i = 0
    foreach ($m in $get) {
        $i++; Say "Downloading $i of $($get.Count): $($m.name)"
        $dest = Join-Path $mods $m.file; $tmp = "$dest.download"
        try {
            Get-File $m.url $tmp $m.name $m.size ([ref]$done) $total
            if ((Sha1 $tmp) -ne $m.sha1) { throw 'file check failed' }
            if (Test-Path $dest) { Remove-Item $dest -Force }
            Move-Item $tmp $dest; $added += $m.name; Add-Line "+  $($m.name)" '#7CD65A'
        } catch {
            if (Test-Path $tmp) { Remove-Item $tmp -Force }
            if ($script:cancel) { return }
            $failed += $m.name; Add-Line "!  $($m.name): $($_.Exception.Message)" '#FF6B6B'
        }
    }
    Bar 1 $(if ($get.Count) { 'Done' } else { 'Up to date' })
    foreach ($d in $disabled) { Add-Line "*  $d is needed but turned off in Prism. Turn it back on to join." '#FFB347' }
    if ($optMissing.Count -and $newOpt) { Add-Line "o  $($optMissing.Count) optional mod(s) are off or not installed. See the list on the right." '#8FB8FF' }
    Build-ModList
    @{ optional = $optKey } | ConvertTo-Json | Set-Content $stateFile
    "$(Get-Date -f s) added: $($added -join ', ') | failed: $($failed -join ', ') | optional missing: $($optMissing -join ', ')" | Add-Content $logFile
    if ($failed.Count) { Say "Some files could not be downloaded. You may not be able to join." ; $ui.Fill.Background = '#A83232' }
    elseif ($get.Count -or $old.Count) { Say "Updated $($get.Count) mod(s). You're ready to play." }
    else { Say "Everything is up to date." }
}

# ---------------------------------------------------------------- install mode
if ($Install) {
    $ui.Sub.Text = 'Installing the updater'
    if (Get-Process prismlauncher -ErrorAction SilentlyContinue) { Fail-Win 'Prism Launcher is open' 'Close Prism Launcher, then run the installer again.'; exit 0 }
    $roots = @("$env:APPDATA\PrismLauncher\instances", "$env:LOCALAPPDATA\PrismLauncher\instances", "$env:USERPROFILE\scoop\persist\prismlauncher\instances") | Where-Object { Test-Path $_ }
    $inst = @(foreach ($r in $roots) { Get-ChildItem $r -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'minecraft\mods\sethfixes-*.jar') } })
    if (-not $inst.Count) { Fail-Win 'Dragons Pack not found' 'Import the Dragons Pack zip into Prism first, then run this again.'; exit 0 }
    Show-Win
    $cmd = 'PreLaunchCommand="powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File \"$INST_DIR/dragons-updater.ps1\" \"$INST_MC_DIR\""'
    $me = (Resolve-Path $PSCommandPath).Path
    foreach ($i in $inst) {
        $dst = Join-Path $i.FullName 'dragons-updater.ps1'
        if (-not ((Test-Path $dst) -and ((Resolve-Path $dst).Path -eq $me))) { Copy-Item $me $dst -Force }
        $cfg = Join-Path $i.FullName 'instance.cfg'
        $lines = @(Get-Content $cfg | Where-Object { $_ -notmatch '^(PreLaunchCommand|OverrideCommands)=' })
        $at = [Array]::IndexOf($lines, '[General]')
        $new = @('OverrideCommands=true', $cmd)
        if ($at -ge 0) { $lines = $lines[0..$at] + $new + $(if ($at + 1 -lt $lines.Count) { $lines[($at + 1)..($lines.Count - 1)] } else { @() }) } else { $lines = @('[General]') + $new + $lines }
        Set-Content $cfg $lines -Encoding UTF8
        try {
            $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Dragons Pack Mods.lnk'
            $sh = New-Object -ComObject WScript.Shell; $sc = $sh.CreateShortcut($lnk)
            $sc.TargetPath = 'powershell.exe'
            $sc.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$dst`" -Manage `"$(Join-Path $i.FullName 'minecraft')`""
            $sc.Description = 'Turn Dragons Pack client-side mods on or off'; $sc.Save()
        } catch { }
        Add-Line "Installed in Prism instance: $($i.Name)" '#FFE066'
        Update-Instance (Join-Path $i.FullName 'minecraft') $true
        if ($script:closed) { exit 0 }
    }
    Add-Line ''
    Add-Line 'From now on this checks for pack updates every time you press Play.' '#E0E0E0'
    Add-Line 'To turn client-side mods on or off later, open "Dragons Pack Mods" on your desktop.' '#E0E0E0'
    Finish 'DONE' 0
    exit 0
}

# ---------------------------------------------------------------- manage mode (desktop shortcut)
if ($Manage) {
    if (-not $McDir) { $McDir = Join-Path $PSScriptRoot 'minecraft' }
    $ui.Sub.Text = 'Client-side mods'
    try { Update-Instance $McDir $true } catch { Say "Error: $($_.Exception.Message)" }
    if (-not $script:closed) { Finish 'DONE' 0 }
    exit 0
}

# ---------------------------------------------------------------- pre-launch mode
if (-not $McDir) { $McDir = Join-Path $PSScriptRoot 'minecraft' }
try { Update-Instance $McDir $false } catch { "$(Get-Date -f s) error: $($_.Exception.Message)" | Add-Content (Join-Path $McDir 'dragons-updater.log') }
if ($script:shown -and -not $script:closed) { Finish 'PLAY' 8 }
exit 0
