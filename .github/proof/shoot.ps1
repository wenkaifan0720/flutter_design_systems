# Starts an app for one scene after the other and photographs the screen.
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
$stint = "$env:GITHUB_WORKSPACE\site\study\liquid_glass_design_ui\build\windows\x64\runner\Release\stint_liquid_glass_design.exe"
Setting 'as it comes'
foreach ($scene in 'buttons', 'menu', 'context', 'sheet', 'bar', 'scroll') { foreach ($b in 'light', 'dark') { Shot $gallery "$scene,$b,desktop" "win_${scene}_$b" } }
Shot $gallery 'buttons,light,mobile' 'win_mobile_light'
foreach ($s in @('page=today&theme=light', 'stint_today_light'), @('page=tasks&theme=dark', 'stint_tasks_dark'), @('page=chat&theme=light', 'stint_chat_light')) { Shot $stint $s[0] "win_$($s[1])" }

# The setting off before the start, then changed while the app is open.
Effects 0; Setting 'off'
foreach ($b in 'light', 'dark') { Shot $gallery "buttons,$b,desktop" "win_off_buttons_$b"; Shot $gallery "menu,$b,desktop" "win_off_menu_$b" }
Effects 1; Setting 'on'
$p = Start-App $gallery 'buttons,light,desktop'
Say '== off while the app is open'; Effects 0; Start-Sleep 3; Photograph 'win_live_1_changed'
$n = Start-Process notepad -PassThru; Start-Sleep 4; Say '== another app in front'; Photograph 'win_live_2_other'
Stop-Process -Id $n.Id -Force -ErrorAction SilentlyContinue; Get-Process notepad -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
Click 200 25; Start-Sleep 3; Say '== clicked again'; Photograph 'win_live_3_back'
Effects 1; Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue

# Alt by itself, by the keyboard: to the menu bar, Right and Down into the second menu, Escape and Alt back.
$p = Start-App $gallery 'keys,light,desktop'; Click 700 600; Start-Sleep 1
Key 0x12; Photograph 'win_alt_1_bar'; Key 0x27; Key 0x28; Photograph 'win_alt_2_menu'; Key 0x1B; Key 0x12; Photograph 'win_alt_3_back'
Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue

# A contrast theme.
Say "== contrast on: $([Proof]::Contrast($true))"; Start-Sleep 6; Setting 'contrast on'
foreach ($b in 'light', 'dark') { Shot $gallery "buttons,$b,desktop" "win_contrast_$b" }
Say "== contrast off: $([Proof]::Contrast($false))"; Start-Sleep 4; Setting 'contrast off'
exit 0
