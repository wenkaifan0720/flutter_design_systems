import 'package:flutter/widgets.dart';

/// The part of a list section's card a row stands on: its colour, and how round the card is at the row's top and bottom.
typedef RowGround = ({Color color, double top, double bottom});

/// Tells a list section how one of its rows is swiped. Behind a row swiped aside lies the page, not the card, as in iOS's lists. A row deleted
/// with a destructive swipe action is not faded as it goes: the rows after it slide over it as it stands, a little quicker than after a
/// tap, and the red action stays whole until it is covered. Where no row comes after it, it is cut off by what follows as that moves up.
class RowExit extends InheritedWidget {
  /// Puts [exit] round [child].
  const RowExit({
    super.key,
    required this.exit,
    this.ground,
    required super.child,
  });

  /// Where the row's way out is noted.
  final RowExitNote exit;

  /// What the row stands on; null when that is the page.
  final RowGround? ground;

  /// The note of the row round [context]; null when it isn't a row of a list section.
  static RowExitNote? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RowExit>()?.exit;

  /// What the row round [context] stands on, null for the page. [context] is built again when that changes.
  static RowGround? groundOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RowExit>()?.ground;

  /// Notes that the row round [context] goes by a destructive swipe action, when it is a row of a list section.
  static void swiped(BuildContext context) => of(context)?.swiped = true;

  @override
  bool updateShouldNotify(RowExit oldWidget) => ground != oldWidget.ground;
}

/// A row's way out of its section.
class RowExitNote extends ChangeNotifier {
  // A row that goes writes on it once more, after the frame it went in: the list may have let go of it by then.
  bool _over = false;

  @override
  void notifyListeners() {
    if (!_over) super.notifyListeners();
  }

  @override
  void dispose() {
    _over = true;
    super.dispose();
  }

  /// Whether it goes by a destructive swipe action.
  bool swiped = false;

  /// Which way it is swiped off its rest, left or right; null at rest. While it is, the card leaves its place out.
  AxisDirection? get aside => _aside;
  AxisDirection? _aside;
  set aside(AxisDirection? value) {
    if (value == _aside) return;
    _aside = value;
    _closing = false;
    notifyListeners();
  }

  /// Whether it is on its way back to its rest.
  set closing(bool value) {
    if (value == _closing) return;
    _closing = value;
    notifyListeners();
  }

  bool _closing = false;

  /// How much of it is gone, from 0 to 1, while its section takes it out after a destructive swipe action; null otherwise.
  double? get gone => _gone;
  double? _gone;
  set gone(double? value) {
    if (value == _gone) return;
    _gone = value;
    notifyListeners();
  }

  /// Whether there are separators beside it: they go as it leaves its rest and come back as soon as it closes.
  bool get lined => _aside == null || _closing;
}
