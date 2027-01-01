# What the first window of a Liquid Glass app waits for on Windows: each kind of start three times, by turns.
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
function Look($exe, $name, $proof, $first, $load, $at) {
  $env:PROOF = $proof; $env:PROOF_NAME = $name; $env:PROOF_FIRST = $first; $env:PROOF_LOAD = $load; $env:PROOF_AT = $at
  if (!$first) { Remove-Item Env:PROOF_FIRST -ErrorAction SilentlyContinue }
  $w = [Diagnostics.Stopwatch]::StartNew(); $from = [DateTimeOffset]::Now.ToUnixTimeMilliseconds(); $p = Start-Process $exe -PassThru -RedirectStandardError "$out\stderr.txt"; $null = $p.Handle; $seen = $false
  Say "$from $($name): START"
  while ($w.Elapsed.TotalSeconds -lt 12 -and !$p.HasExited) {
    $p.Refresh(); if (!$seen -and $p.MainWindowHandle -ne 0) { $seen = $true; Say "$([DateTimeOffset]::Now.ToUnixTimeMilliseconds()) $($name): WINDOW" }
    Start-Sleep -Milliseconds 20
  }
  if ($p.HasExited) { Say "0 $($name): ENDED $('0x{0:X8}' -f $p.ExitCode)" } else { Say "0 $($name): CPU $([int]$p.TotalProcessorTime.TotalMilliseconds) ms"; Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue }
  Start-Sleep 1
}
$skia = "$env:RUNNER_TEMP\skia"; Copy-Item (Split-Path $gallery) $skia -Recurse; $skia = "$skia\$(Split-Path $gallery -Leaf)"
# Once without counting: Windows reads the files for the first time.
Look $gallery 'warm' 'empty,light,desktop' '' '' '2500'
foreach ($i in 1..3) {
  Look $gallery 'empty' 'empty,light,desktop' '' '' '2500'
  Look $gallery 'words, all first' 'words,light,desktop' '' '' '2500'
  Look $gallery 'page, all first' 'buttons,light,desktop' '' '' '2500'
  Look $gallery 'page, all first, no loadGlass' 'buttons,light,desktop' '' 'no' '2500'
  Look $gallery 'page, as on a Mac' 'buttons,light,desktop' 'blur' '' '2500'
  Look $gallery 'words, as on a Mac' 'words,light,desktop' 'blur' '' '2500'
  Look $gallery 'menu at once, as on a Mac' 'menu,light,desktop' 'blur' '' '200'
  Look $gallery 'menu at 5 s, as on a Mac' 'menu,light,desktop' 'blur' '' '5000'
  Look $gallery 'menu at once, all first' 'menu,light,desktop' '' '' '200'
  Look $skia 'empty, skia' 'empty,light,desktop' '' '' '2500'
  Look $skia 'page, skia' 'buttons,light,desktop' '' '' '2500'
}
Photograph 'end'
exit 0
