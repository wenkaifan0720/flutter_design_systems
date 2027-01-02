import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// What was chosen in a menu: its row goes light and dark three times, and then
/// the menu is gone and the command runs.
///
/// A row is named by its place, such as `0.3.1` for the second row in the
/// submenu of the fourth row of the first menu.
class MacOs9Blink extends ChangeNotifier {
  static const Duration _step = Duration(milliseconds: 50);
  static const int _steps = 6;

  String? _chosen;
  int _at = 0;
  Timer? _timer;
  VoidCallback? _run;
  bool _isDisposed = false;

  /// Whether a row blinks at the moment. Its menu stays as long.
  bool get isOn => _chosen != null;

  /// Whether the row at [place] is dark while something blinks: the chosen one in
  /// turn, and all the time the ones whose submenus it is in. Null when it isn't
  /// one of them.
  bool? shows(String place) {
    final chosen = _chosen;
    if (chosen == place) return _at.isOdd;
    return (chosen?.startsWith('$place.') ?? false) ? true : null;
  }

  /// Blinks the row at [place], then calls [run]. With less motion it calls it at
  /// once.
  void choose(BuildContext context, String place, VoidCallback run) {
    _finish();
    if (RawMotionPolicy.of(context).reduceMotion) return run();
    _chosen = place;
    _at = 0;
    _run = run;
    notifyListeners();
    // It goes on when the menu is taken away meanwhile, so that no command is
    // lost.
    _timer = Timer.periodic(_step, (_) {
      _at++;
      _at == _steps ? _finish() : _tell();
    });
    _goOn(Duration.zero);
  }

  // Asks for frames meanwhile, as an animation does, so that a test which lets
  // the app settle sees the command run.
  void _goOn(Duration _) {
    if (isOn) SchedulerBinding.instance.scheduleFrameCallback(_goOn);
  }

  void _finish() {
    final run = _run;
    if (run == null) return;
    _timer?.cancel();
    _timer = null;
    _run = null;
    _chosen = null;
    _tell();
    run();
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

/// Gives [builder] a [MacOs9Blink] for one menu or menu bar.
class MacOs9Blinking extends StatefulWidget {
  /// A menu that [builder] builds.
  const MacOs9Blinking({super.key, required this.builder});

  /// Builds the menu. Give it [closeMotionOf], put its surfaces in a
  /// [MacOs9BlinkingSurface] and ask `blink` how a row looks.
  final Widget Function(BuildContext context, MacOs9Blink blink) builder;

  /// How a menu closes: a little later than the blink ends.
  static RawMotion closeMotionOf(BuildContext context) =>
      RawMotionPolicy.of(context).reduceMotion
      ? RawMotion.none
      : const RawMotion.timed(
          duration: Duration(milliseconds: 350),
          exact: true,
        );

  @override
  State<MacOs9Blinking> createState() => _MacOs9BlinkingState();
}

class _MacOs9BlinkingState extends State<MacOs9Blinking> {
  final MacOs9Blink _blink = MacOs9Blink();

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _blink);
}

/// The surface of a menu, which is there while the menu is open and while a row
/// blinks. Otherwise it goes at once.
class MacOs9BlinkingSurface extends StatelessWidget {
  /// Shows [child] as long as the menu with [animation] is open.
  const MacOs9BlinkingSurface({
    super.key,
    required this.blink,
    required this.animation,
    required this.child,
  });

  /// What blinks in the menu.
  final MacOs9Blink blink;

  /// Runs back while the menu closes ([RawPopoverInfo.animation]).
  final Animation<double> animation;

  /// The surface.
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([blink, animation]),
    builder: (context, child) => IgnorePointer(
      ignoring: blink.isOn,
      child: Opacity(
        opacity: blink.isOn || animation.value >= 1 ? 1 : 0,
        child: child,
      ),
    ),
    child: child,
  );
}
