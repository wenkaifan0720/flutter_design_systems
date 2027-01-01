import 'package:flutter/widgets.dart';

import 'sizes.dart' show macSizesAt;
import 'tone.dart' show GlassWords;
import 'tones.dart' show Tones, TonesChange;

/// Whether the app's window is the one in use, for the parts on it. `GlassHost` gives it.
class WindowActive extends InheritedWidget {
  /// Tells [child] whether the window is [active].
  const WindowActive({super.key, required this.active, required super.child});

  /// Whether the window is the one in use.
  final bool active;

  /// What the host says at [context]; true without one.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WindowActive>()?.active ??
      true;

  @override
  bool updateShouldNotify(WindowActive old) => active != old.active;
}

/// Whether the parts at [context] are calm: a Mac's, in a window that isn't in use. Apple's controls are grey there where they were in the
/// accent; links, words, pictures and what an app coloured for its meaning keep their colour.
bool calmAt(BuildContext context) =>
    !WindowActive.of(context) && macSizesAt(context);

// What was in the accent is then a share of black in the light and of white in the dark, each part its own. Measured on a window of 255 and
// of 30, macOS 27.3: a switch that is on 219 and 62, the filled part of a slider 197 and 81, what is on in a group 205 and 74 over its
// trough, the filled part of a progress bar 170 in both. What is chosen in a list or marked in a field is 220 and 70. A prominent button, and
// one in any other colour, is as a plain one. In a toolbar a sign is at 138 on glass of 251 and at 126 on glass of 28, one that is on over a
// mark of 204 and 70, and the window's title 133 and 129.

/// A switch that is on.
const calmSwitch = Tones(
  Color(0x24000000),
  Color(0x24FFFFFF),
  Color(0x24000000),
  Color(0x24FFFFFF),
);

/// The filled part of a slider, over its line.
const calmSlider = Tones(
  Color(0x25000000),
  Color(0x26FFFFFF),
  Color(0x25000000),
  Color(0x26FFFFFF),
);

/// What is on in a group of toggles, over its trough.
const calmToggle = Tones(
  Color(0x22000000),
  Color(0x22FFFFFF),
  Color(0x22000000),
  Color(0x22FFFFFF),
);

/// The filled part of a progress bar.
const calmProgress = Color(0xFFAAAAAA);

/// What lies under a chosen row and under marked words.
const calmChosen = Tones(
  Color(0xFFDCDCDC),
  Color(0xFF464646),
  Color(0xFFDCDCDC),
  Color(0xFF464646),
);

/// A sign of a bar's, on its glass or on the mark of one that is on.
const calmSign = Tones(
  Color(0x73000000),
  Color(0x6EFFFFFF),
  Color(0x73000000),
  Color(0x6EFFFFFF),
);

/// The mark under a sign that is on.
const calmMark = Tones(
  Color(0x30000000),
  Color(0x2FFFFFFF),
  Color(0x30000000),
  Color(0x2FFFFFFF),
);

/// A bar's title.
const calmTitle = Tones(
  Color(0x7A000000),
  Color(0x70FFFFFF),
  Color(0x7A000000),
  Color(0x70FFFFFF),
);

/// Words and signs on a bar's glass, which are [calmSign] while the window isn't in use. One in a colour of its own keeps that.
class CalmSigns extends StatelessWidget {
  /// Holds [child].
  const CalmSigns({super.key, required this.child});

  /// What is on the glass.
  final Widget child;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: GlassWords.of(context)?.brightness,
    builder: (context, dark, strong) {
      final ink = calmAt(context) ? calmSign.at(dark, strong) : null;
      return DefaultTextStyle.merge(
        style: TextStyle(color: ink),
        child: IconTheme.merge(
          data: IconThemeData(color: ink),
          child: child,
        ),
      );
    },
  );
}
