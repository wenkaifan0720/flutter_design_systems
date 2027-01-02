import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// What was chosen in a menu: its row goes light and blue again once, and then
/// the command runs and the menu fades, with its row still blue.
///
/// A row is named by its place, such as `0.3.1` for the second row in the
/// submenu of the fourth row of the first menu.
class MacOsXBlink extends ChangeNotifier {
  // Blue for a moment still, then light, then blue again.
  static const List<Duration> _steps = [
    Duration(milliseconds: 40),
    Duration(milliseconds: 50),
    Duration(milliseconds: 80),
  ];
  static const Duration _time = Duration(milliseconds: 170);
  static const Duration _fade = Duration(milliseconds: 120);

  String? _chosen;
  int _at = 0;
  Timer? _timer;
  VoidCallback? _run;
  bool _isDisposed = false;
  bool _blinked = false;

  // The menu that opened last, of a bar with several.
  State? _newest;

  /// Whether the row at [place] is blue from the choice until the menu is gone:
  /// the chosen one in turn, and all the time the ones whose submenus it is in.
  /// Null while nothing is chosen.
  bool? shows(String place) {
    final chosen = _chosen;
    if (chosen == null) return null;
    return chosen == place ? _at != 1 : chosen.startsWith('$place.');
  }

  /// Blinks the row at [place], then calls [run]. With less motion it calls it at
  /// once.
  void choose(BuildContext context, String place, VoidCallback run) {
    _finish();
    if (RawMotionPolicy.of(context).reduceMotion) return run();
    _chosen = place;
    _blinked = true;
    _at = 0;
    _run = run;
    notifyListeners();
    _wait();
  }

  // It goes on when the menu is taken away meanwhile, so that no command is lost.
  void _wait() => _timer = Timer(_steps[_at], () {
    _at++;
    if (_at == _steps.length) return _finish();
    _tell();
    _wait();
  });

  void _finish() {
    final run = _run;
    if (run == null) return;
    _timer?.cancel();
    _timer = null;
    _run = null;
    _at = _steps.length;
    _tell();
    run();
  }

  // The menu that opened last is gone.
  void _rest() {
    if (_run != null || _chosen == null) return;
    _chosen = null;
    _tell();
  }

  void _tell() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

/// Gives [builder] a [MacOsXBlink] for one menu or menu bar.
class MacOsXBlinking extends StatefulWidget {
  /// A menu that [builder] builds.
  const MacOsXBlinking({super.key, required this.builder});

  /// Builds the menu. Give it [closeMotionOf], put its surfaces in a
  /// [MacOsXBlinkingSurface] and ask `blink` how a row looks.
  final Widget Function(BuildContext context, MacOsXBlink blink) builder;

  /// How a menu closes: a blink, and then it fades.
  static RawMotion closeMotionOf(BuildContext context) =>
      RawMotionPolicy.of(context).reduceMotion
      ? RawMotion.none
      : RawMotion.timed(
          duration: MacOsXBlink._time + MacOsXBlink._fade,
          exact: true,
        );

  @override
  State<MacOsXBlinking> createState() => _MacOsXBlinkingState();
}

class _MacOsXBlinkingState extends State<MacOsXBlinking> {
  final MacOsXBlink _blink = MacOsXBlink();

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _blink);
}

/// The surface of a menu. It is there while the menu is open and while a row
/// blinks, and then it fades.
class MacOsXBlinkingSurface extends StatefulWidget {
  /// Shows [child] as long as the menu with [animation] is open.
  const MacOsXBlinkingSurface({
    super.key,
    required this.blink,
    required this.animation,
    this.isSubmenu = false,
    required this.child,
  });

  /// What blinks in the menu.
  final MacOsXBlink blink;

  /// Runs back while the menu closes ([RawPopoverInfo.animation]).
  final Animation<double> animation;

  /// Whether another menu opened it. Without a blink such a one is gone at once.
  final bool isSubmenu;

  /// The surface.
  final Widget child;

  @override
  State<MacOsXBlinkingSurface> createState() => _MacOsXBlinkingSurfaceState();
}

class _MacOsXBlinkingSurfaceState extends State<MacOsXBlinkingSurface> {
  late final Animation<double> _shown = widget.animation.drive(
    Animatable.fromCallback(_opacityAt),
  );

  @override
  void initState() {
    super.initState();
    final blink = widget.blink;
    if (blink._run == null) {
      blink
        .._blinked = false
        .._chosen = null;
    }
    if (!widget.isSubmenu) blink._newest = this;
  }

  @override
  void dispose() {
    final blink = widget.blink;
    // After this frame, in which nothing else can be built.
    if (blink._newest == this) scheduleMicrotask(blink._rest);
    super.dispose();
  }

  double _opacityAt(double value) {
    if (value >= 1) return 1;
    final blinked = widget.blink._blinked;
    // Another menu of the bar takes its place.
    if (!blinked && widget.blink._newest != this) return 0;
    final all = MacOsXBlink._time + MacOsXBlink._fade;
    final gone = all * (1 - value);
    // Without a blink it fades at once.
    final since = blinked ? gone - MacOsXBlink._time : gone;
    return (1 - since.inMicroseconds / MacOsXBlink._fade.inMicroseconds).clamp(
      0,
      1,
    );
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _shown, child: widget.child);
}
