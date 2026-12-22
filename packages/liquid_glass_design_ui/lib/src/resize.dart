import 'package:flutter/widgets.dart';

/// Keeps what [child] opens over the page open while the window changes size or the page behind it scrolls: a sheet, a popover.
///
/// A [RawMenuAnchor], which those are built on, closes for both, as a menu should. Only the outermost of several does, so this puts one
/// around them that never opens.
class StaysOpen extends StatefulWidget {
  /// Creates it.
  const StaysOpen({super.key, required this.child});

  /// What opens: a RawPopover.
  final Widget child;

  @override
  State<StaysOpen> createState() => _StaysOpenState();
}

class _StaysOpenState extends State<StaysOpen> {
  final _outermost = MenuController();

  @override
  Widget build(BuildContext context) => RawMenuAnchor(
    controller: _outermost,
    overlayBuilder: (context, info) => const SizedBox.shrink(),
    child: widget.child,
  );
}

/// Closes a menu when the window changes size, as a phone that is turned does, also where it isn't the outermost [RawMenuAnchor]: on a sheet,
/// or on the page under one.
mixin ClosesOnResize<T extends StatefulWidget> on State<T> {
  Size? _window;

  /// Closes it, if it is open.
  void closeForResize();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final window = MediaQuery.sizeOf(context);
    if (_window != null && window != _window) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) closeForResize();
      });
    }
    _window = window;
  }
}
