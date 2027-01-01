# How long each shader takes as it was and as it is written now, the page with the new ones, and where the old one crashes.
$ErrorActionPreference = 'Continue'
$out = "$env:GITHUB_WORKSPACE\pictures"; New-Item -ItemType Directory -Force $out | Out-Null
$log = "$out\log.txt"; $env:PROOF_LOG = $log
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @'
using System; using System.Runtime.InteropServices;
public class Proof {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern int MapVirtualKey(int k, int t);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(int f, int x, int y, int d, int e);
  [DllImport("user32.dll")] public static extern void keybd_event(byte key, byte scan, int f, int e);
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct HC { public int cbSize; public int dwFlags; public IntPtr scheme; }
  [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)] public static extern bool SystemParametersInfoW(int a, int p, ref HC h, int w);
  public static bool Contrast(bool on) {
    var h = new HC(); h.cbSize = Marshal.SizeOf(typeof(HC)); SystemParametersInfoW(0x42, h.cbSize, ref h, 0);
    h.dwFlags = on ? (h.dwFlags | 1) : (h.dwFlags & ~1); return SystemParametersInfoW(0x43, h.cbSize, ref h, 3);
  }
  public static int ContrastFlags() { var h = new HC(); h.cbSize = Marshal.SizeOf(typeof(HC)); SystemParametersInfoW(0x42, h.cbSize, ref h, 0); return h.dwFlags; }
}
'@
[Proof]::SetProcessDPIAware() | Out-Null
function Say($t) { Add-Content $log $t; Write-Host $t }
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
function Setting($what) {
  $v = (Get-ItemProperty $key -Name EnableTransparency -ErrorAction SilentlyContinue).EnableTransparency
  $w = powershell -NoProfile -Command "[void][Windows.UI.ViewManagement.UISettings,Windows.UI.ViewManagement,ContentType=WindowsRuntime]; (New-Object Windows.UI.ViewManagement.UISettings).AdvancedEffectsEnabled"
  Say "== $what : registry EnableTransparency '$v', UISettings.AdvancedEffectsEnabled '$w', contrast flags $([Proof]::ContrastFlags())"
}
function Effects($on) { if (!(Test-Path $key)) { New-Item -Force $key | Out-Null }; Set-ItemProperty $key -Name EnableTransparency -Type DWord -Value $on }
function Ready($n) { $until = (Get-Date).AddSeconds(90); while ((Get-Date) -lt $until) { if ((Select-String -Path $log -CaseSensitive -Pattern 'READY' -ErrorAction SilentlyContinue | Measure-Object).Count -ge $n) { return }; Start-Sleep -Milliseconds 500 }; Say "== not ready after 90 s" }
function Photograph($name) { $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $m = New-Object System.Drawing.Bitmap $b.Width, $b.Height; $g = [System.Drawing.Graphics]::FromImage($m); $g.CopyFromScreen(0, 0, 0, 0, $m.Size); $m.Save("$out\$name.png"); $g.Dispose(); $m.Dispose() }
function Start-App($exe, $proof) { $env:PROOF = $proof; $n = (Select-String -Path $log -CaseSensitive -Pattern 'READY' -ErrorAction SilentlyContinue | Measure-Object).Count; $p = Start-Process $exe -PassThru -RedirectStandardError "$out\stderr.txt"; Ready ($n + 1); if ($p.HasExited) { Say "== it ended with $($p.ExitCode)" }; Get-Content "$out\stderr.txt" -ErrorAction SilentlyContinue | Select-Object -First 12 | ForEach-Object { Say "stderr $_" }; return $p }
function Shot($exe, $proof, $name) { $p = Start-App $exe $proof; Photograph $name; Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue; Start-Sleep 1 }
function Click($x, $y) { [Proof]::SetCursorPos($x, $y) | Out-Null; [Proof]::mouse_event(2, 0, 0, 0, 0); [Proof]::mouse_event(4, 0, 0, 0, 0) }

function Key($k) { [Proof]::keybd_event($k, [byte][Proof]::MapVirtualKey($k, 0), 0, 0); Start-Sleep -Milliseconds 60; [Proof]::keybd_event($k, [byte][Proof]::MapVirtualKey($k, 0), 2, 0); Start-Sleep -Milliseconds 700 }
(New-Object -ComObject Shell.Application).MinimizeAll(); Start-Sleep 2

Say "== $((Get-CimInstance Win32_OperatingSystem).Caption) $((Get-CimInstance Win32_OperatingSystem).Version)"
Get-CimInstance Win32_VideoController | ForEach-Object { Say "== graphics: $($_.Name) $($_.DriverVersion) $($_.CurrentHorizontalResolution)x$($_.CurrentVerticalResolution)" }
$gallery = "$env:GITHUB_WORKSPACE\packages\liquid_glass_design_ui\example\build\windows\x64\runner\Release\liquid_glass_design_ui_example.exe"
$empty = "$env:RUNNER_TEMP\empty\build\windows\x64\runner\Release\empty.exe"
# Windows keeps what is left of an app that crashes.
$dumps = "$env:RUNNER_TEMP\dumps"; New-Item -ItemType Directory -Force $dumps | Out-Null
$wer = 'HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting\LocalDumps'; New-Item -Force $wer | Out-Null
Set-ItemProperty $wer -Name DumpFolder -Type ExpandString -Value $dumps; Set-ItemProperty $wer -Name DumpType -Type DWord -Value 1

# Starts [exe], tells when its window is there, and photographs it at the seconds of [at].
function Watch($exe, $proof, $name, $at, $limit) {
  $env:PROOF = $proof; $w = [Diagnostics.Stopwatch]::StartNew(); $p = Start-Process $exe -PassThru -RedirectStandardError "$out\stderr.txt"; $null = $p.Handle; $seen = $false
  Say "== ${name}: started"
  while ($w.Elapsed.TotalSeconds -lt $limit -and !$p.HasExited) {
    $p.Refresh()
    if (!$seen -and $p.MainWindowHandle -ne 0) { $seen = $true; Say "== ${name}: window after $([int]$w.ElapsedMilliseconds) ms" }
    if ($at.Count -gt 0 -and $w.Elapsed.TotalSeconds -ge $at[0]) { Photograph ("${name}_{0:00}" -f $at[0]); $at = @($at | Select-Object -Skip 1) }
    if ($seen -and $at.Count -eq 0) { break }
    Start-Sleep -Milliseconds 50
  }
  if (!$seen) { Say "== ${name}: no window in $([int]$w.Elapsed.TotalSeconds) s" }
  if ($p.HasExited) { Say "== ${name}: ended after $([int]$w.ElapsedMilliseconds) ms with $('0x{0:X8}' -f $p.ExitCode)" } else { Say "== ${name}: processor time $([int]$p.TotalProcessorTime.TotalSeconds) s"; Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue }
  Get-Content "$out\stderr.txt" -ErrorAction SilentlyContinue | Select-Object -First 8 | ForEach-Object { Say "stderr $_" }
  Start-Sleep 2
}
Say "== Direct3D's compiler: $((Get-Item C:\Windows\System32\d3dcompiler_47.dll).VersionInfo.FileVersion); beside the app: $(Get-ChildItem (Split-Path $gallery) -Filter *.dll | ForEach-Object Name)"
$env:PROOF_SHADERS = 'packages/liquid_glass_design_ui/shaders/blur.frag;packages/liquid_glass_design_ui/shaders/words.frag;packages/liquid_glass_design_ui/shaders/ramp.frag;packages/liquid_glass_design_ui/shaders/still.frag;packages/liquid_glass_design_ui/shaders/bar.frag;packages/liquid_glass_design_ui/shaders/glass.frag;packages/liquid_glass_design_ui/shaders/tail.frag;packages/liquid_glass_design_ui/shaders/group.frag;packages/liquid_glass_design_ui/shaders/lens.frag;proof_new/blur.frag;proof_new/words.frag;proof_new/ramp.frag;proof_new/still.frag;proof_new/bar.frag;proof_new/glass.frag;proof_new/tail.frag;proof_new/group.frag;proof_new/lens.frag;proof_returns/group.frag;proof_loops/group.frag;proof_other/northern_lights.frag;proof_other/hologram.frag;proof_other/streamline.frag;proof_other/polariscope.frag;proof_other/gradient.frag;proof_other/bend.frag;proof_other/ink_sparkle.frag'
$from = 0
foreach ($try in 1..12) {
  $env:PROOF = "shaders,light,desktop,$from"; $ready = (Select-String -Path $log -CaseSensitive -Pattern 'READY' | Measure-Object).Count
  Say "== shaders from $from"; $p = Start-Process $gallery -PassThru -RedirectStandardError "$out\stderr.txt"; $null = $p.Handle
  $lines = 0; $since = Get-Date; $done = $false
  while (!$p.HasExited) {
    Start-Sleep -Milliseconds 200
    $now = (Get-Content $log | Measure-Object).Count; if ($now -ne $lines) { $lines = $now; $since = Get-Date }
    if ((Select-String -Path $log -CaseSensitive -Pattern 'READY' | Measure-Object).Count -gt $ready) { $done = $true; break }
    if (((Get-Date) - $since).TotalSeconds -gt 90) { Say '== nothing for 90 s'; break }
  }
  if ($p.HasExited) { Say "== ended with $('0x{0:X8}' -f $p.ExitCode)" } else { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue }
  Start-Sleep 1
  if ($done) { break }
  $last = Select-String -Path $log -CaseSensitive -Pattern ' DRAW (\d+) ' | Select-Object -Last 1
  if (!$last) { break }
  $next = [int]$last.Matches[0].Groups[1].Value + 1; if ($next -le $from) { break }; $from = $next
}

# The page with the new ones.
$env:PROOF_FOLDER = 'proof_new'
Watch $gallery 'buttons,light,desktop' 'new_buttons_light' @(5, 20, 60) 90
foreach ($s in 'menu,light', 'menu,dark', 'sheet,light', 'sheet,dark', 'context,dark', 'bar,light', 'buttons,dark', 'scroll,dark') { Watch $gallery "$s,desktop" "new_$($s.Replace(',', '_'))" @(12) 40 }
Watch $gallery 'buttons,light,mobile' 'new_mobile_light' @(9) 40
Effects 0; Setting 'off'; Watch $gallery 'buttons,light,desktop' 'new_off_light' @(9) 40; Watch $gallery 'menu,dark,desktop' 'new_off_menu_dark' @(9) 40; Effects 1; Setting 'on'

Say '== off while the app is open'
$env:PROOF = 'buttons,light,desktop'; $p = Start-Process $gallery -PassThru; Start-Sleep 12; Photograph 'new_live_0'; Effects 0; Start-Sleep 2
$n = Start-Process notepad -PassThru; Start-Sleep 3; Say '== another app in front'
Stop-Process -Id $n.Id -Force -ErrorAction SilentlyContinue; Get-Process notepad -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
Click 300 25; Start-Sleep 3; Say '== clicked again'; Photograph 'new_live_1'; Effects 1; Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue

Say '== Alt'
$env:PROOF = 'keys,light,desktop'; $p = Start-Process $gallery -PassThru; Start-Sleep 12; Click 900 500; Start-Sleep 1
Key 0x12; Photograph 'new_alt_1_bar'; Key 0x27; Key 0x28; Photograph 'new_alt_2_menu'; Key 0x1B; Key 0x12; Photograph 'new_alt_3_back'; Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue

Say "== contrast on: $([Proof]::Contrast($true))"; Start-Sleep 6; Watch $gallery 'buttons,light,desktop' 'new_contrast' @(9) 40
Say "== contrast off: $([Proof]::Contrast($false))"; Start-Sleep 3
Remove-Item Env:PROOF_FOLDER

# The old one under a debugger, which tells where it crashes.
$cdb = Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\Debuggers\x64\cdb.exe', 'C:\Program Files\Windows Kits\10\Debuggers\x64\cdb.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
Say "== debugger: $cdb"
if ($cdb) {
  $env:PROOF = 'shaders,light,desktop,0'; $env:PROOF_SHADERS = 'packages/liquid_glass_design_ui/shaders/group.frag'
  $d = Start-Process $cdb.FullName -PassThru -WindowStyle Hidden -ArgumentList '-G', '-logo', "`"$out\crash.txt`"", '-y', "`"srv*$env:RUNNER_TEMP\sym*https://msdl.microsoft.com/download/symbols`"", '-c', '"g; .exr -1; .ecxr; kn 60; lm; q"', "`"$gallery`""
  if (!$d.WaitForExit(150000)) { Say '== the debugger took too long'; Stop-Process -Id $d.Id -Force; Get-Process liquid_glass_design_ui_example -ErrorAction SilentlyContinue | Stop-Process -Force }
}

# What somebody can try by a double click.
$give = "$env:GITHUB_WORKSPACE\try"; $from = Split-Path $gallery
foreach ($name in '1 mended', '2 as released', '3 as released, skia') {
  New-Item -ItemType Directory -Force "$give\$name" | Out-Null; Copy-Item "$from\*" "$give\$name" -Recurse
  foreach ($l in 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll') { Copy-Item "C:\Windows\System32\$l" "$give\$name" -ErrorAction SilentlyContinue }
}
Remove-Item Env:PROOF, Env:PROOF_LOG, Env:PROOF_SHADERS -ErrorAction SilentlyContinue
foreach ($name in '1 mended', '3 as released, skia') {
  $p = Start-Process "$give\$name\liquid_glass_design_ui_example.exe" -PassThru; Start-Sleep 25; Photograph "try_$($name.Substring(0, 1))"; Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
  Get-Content "$give\$name\log.txt" -ErrorAction SilentlyContinue | ForEach-Object { Say "try $name | $_" }; Remove-Item "$give\$name\log.txt" -ErrorAction SilentlyContinue
}
exit 0
