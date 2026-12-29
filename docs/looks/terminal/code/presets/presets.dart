// Terminal's five style presets beside its own: each a style with no colours of its own and its own colours in light
// and dark mode (TermPreset); Phosphor's are a whole screen's, one hue in all of them. They keep to Terminal's laws: frames drawn in box-drawing cells, the bundled monospace
// face on the grid, sizes in whole cells and lines, the cursor as the keyboard's focus, no shade under a pane and a
// 40-point floor for a finger. Copy one into an app, or dress any palette in its style.
import 'package:terminal_ui/terminal_ui.dart';

import 'bbs.dart';
import 'modern_tui.dart';
import 'operator.dart';
import 'phosphor.dart';
import 'preset.dart';
import 'soft_shell.dart';

export 'bbs.dart';
export 'modern_tui.dart';
export 'operator.dart';
export 'phosphor.dart';
export 'preset.dart';
export 'soft_shell.dart';

/// Terminal's own: its style as it is, in its cyan.
const TermPreset terminalOwn = TermPreset(
  name: "Terminal's own",
  description: 'A terminal screen: light box-drawn frames, square brackets, a blinking block cursor and one-line controls.',
  palette: TermThemeData.defaultPalette,
  style: _own,
);

TermThemeData _own(TermThemeData base) => base;

/// Terminal's own and the five presets.
const List<TermPreset> termStylePresets = [
  terminalOwn,
  softShell,
  phosphor,
  operator,
  bbs,
  modernTui,
];
