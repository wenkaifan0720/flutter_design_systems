# A Liquid Glass app's first window on Windows, and what somebody sees who opens something at once.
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

# Starts the page, and with [film] photographs its window from the first moment on, each picture that differs from the last.
function Look($scene, $name, $first, $at, $film) {
  $env:PROOF = $scene; $env:PROOF_NAME = $name; $env:PROOF_FIRST = $first; $env:PROOF_AT = $at
  if (!$first) { Remove-Item Env:PROOF_FIRST -ErrorAction SilentlyContinue }
  $w = [Diagnostics.Stopwatch]::StartNew(); $from = [DateTimeOffset]::Now.ToUnixTimeMilliseconds(); $p = Start-Process $gallery -PassThru -RedirectStandardError "$out\stderr.txt"; $null = $p.Handle; $seen = $false
  Say "$from $($name): START"; $shots = New-Object System.Collections.ArrayList
  while ($w.Elapsed.TotalSeconds -lt $(if ($film) { 7 } else { 9 }) -and !$p.HasExited) {
    if (!$seen) { $p.Refresh(); if ($p.MainWindowHandle -ne 0) { $seen = $true; Say "$([DateTimeOffset]::Now.ToUnixTimeMilliseconds()) $($name): WINDOW" } }
    elseif ($film) { $m = New-Object System.Drawing.Bitmap 900, 740; $g = [System.Drawing.Graphics]::FromImage($m); $t = $w.ElapsedMilliseconds; $g.CopyFromScreen(0, 0, 0, 0, $m.Size); $g.Dispose(); [void]$shots.Add(@($t, $m)) }
    Start-Sleep -Milliseconds 20
  }
  if ($p.HasExited) { Say "0 $($name): ENDED $('0x{0:X8}' -f $p.ExitCode)" } else { Say "0 $($name): CPU $([int]$p.TotalProcessorTime.TotalMilliseconds) ms"; Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue }
  $last = ''; foreach ($s in $shots) {
    $b = New-Object System.IO.MemoryStream; $s[1].Save($b, [System.Drawing.Imaging.ImageFormat]::Jpeg); $s[1].Dispose(); $bytes = $b.ToArray(); $hash = [Convert]::ToBase64String([Security.Cryptography.SHA256]::HashData($bytes))
    if ($hash -ne $last) { [IO.File]::WriteAllBytes(("{0}\{1}_{2:00000}.jpg" -f $out, $film, $s[0]), $bytes) }; $last = $hash
  }
  Start-Sleep 1
}
$all = 'lens+glass+group+tail+words+still+bar+blur'
Look 'empty,light,desktop' 'warm' '' '2500' ''
foreach ($i in 1..3) {
  Look 'empty,light,desktop' 'empty' '' '2500' ''
  Look 'buttons,light,desktop' 'page, before' $all '2500' ''
  Look 'buttons,light,desktop' 'page, now' '' '2500' ''
  Look 'words,light,desktop' 'words, now' '' '2500' ''
}
foreach ($scene in 'menu', 'context', 'popover', 'sheet', 'switch') { Look "$scene,light,desktop" "$scene at once" '' '100' "$($scene)_light" }
foreach ($scene in 'menu', 'popover') { Look "$scene,dark,desktop" "$scene at once, dark" '' '100' "$($scene)_dark" }
Look 'menu,light,desktop' 'menu at once, before' $all '100' 'menu_before'
Look 'menu,light,desktop' 'menu at 5 s' '' '5000' 'menu_late'
exit 0
