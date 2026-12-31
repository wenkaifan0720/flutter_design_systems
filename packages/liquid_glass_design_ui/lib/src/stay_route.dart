import 'package:flutter/widgets.dart';

/// The stay in the navigator of a part that a function brings up, a sheet or a menu: it brings its own motion, its own way of darkening the page
/// and its own ways out.
///
/// [builder] is told whether the part is open, which it is from the frame after it was laid down until something pops this, and is given what
/// it calls as it closes by itself.
class StayRoute<T> extends PopupRoute<T> {
  /// Creates it.
  StayRoute({
    required this.look,
    required this.builder,
    this.dismissible = true,
    this.bars = true,
    this.goes = const Duration(milliseconds: 500),
  });

  /// Puts the part in the look of the page that asked for it.
  final Widget Function(Widget part) look;

  /// Makes the part.
  final Widget Function(bool open, ValueChanged<bool> onOpenChanged) builder;

  /// Whether the system's back closes it.
  final bool dismissible;

  /// Whether it keeps the page from being pressed and read meanwhile; off where the part does so itself.
  final bool bars;

  /// As long as the slowest part takes to go: it has left the screen by then, whatever it was closed by.
  final Duration goes;

  /// The page it was brought up over, where what it comes out of is.
  BuildContext? get under => switch (_under) {
    final ModalRoute<dynamic> page => page.subtreeContext,
    _ => null,
  };
  Route<dynamic>? _under;

  @override
  void didChangePrevious(Route<dynamic>? previousRoute) {
    _under = previousRoute;
    super.didChangePrevious(previousRoute);
  }

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildModalBarrier() =>
      bars ? super.buildModalBarrier() : const SizedBox.shrink();

  // It is all there at once for the navigator, so that it stays for all of [goes] also where it is closed while the part still comes.
  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Duration get reverseTransitionDuration => goes;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => look(
    PopScope(
      canPop: dismissible,
      child: _Stay(animation: animation, builder: builder),
    ),
  );
}

class _Stay extends StatefulWidget {
  const _Stay({required this.animation, required this.builder});

  final Animation<double> animation;
  final Widget Function(bool open, ValueChanged<bool> onOpenChanged) builder;

  @override
  State<_Stay> createState() => _StayState();
}

class _StayState extends State<_Stay> {
  // It opens a frame after it was laid down, and so comes up.
  bool _begun = false;

  bool get _stays => widget.animation.status.isForwardOrCompleted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _begun = true);
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.animation,
    builder: (context, _) => widget.builder(_begun && _stays, (open) {
      // Not once more while it goes already, which would close the page under it.
      if (!open && _stays) Navigator.pop(context);
    }),
  );
}
