import 'package:flutter/widgets.dart';

/// Whether the page around something is the current one. It is false under
/// another page, a dialog or a sheet, where nothing should move.
class SpectrumSight extends StatelessWidget {
  /// Tells [child] whether its page is the current one.
  const SpectrumSight({super.key, required this.child});

  /// The page.
  final Widget child;

  /// Whether the page around [context] is the current one.
  static bool of(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<_Sight>()?.current ?? true) &&
      (ModalRoute.isCurrentOf(context) ?? true);

  @override
  Widget build(BuildContext context) =>
      _Sight(current: of(context), child: child);
}

class _Sight extends InheritedWidget {
  const _Sight({required this.current, required super.child});

  final bool current;

  @override
  bool updateShouldNotify(_Sight old) => old.current != current;
}
