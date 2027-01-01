/// What the bars of a page cover of the list under them.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Tells the lists in [child] how much of it the bars of the page cover.
///
/// A design system's page puts it round what scrolls under its bars. Do the same
/// if you lay a bar of your own over a list. An index of letters then keeps
/// clear of the bar, a section jumped to begins where it ends, and a list that
/// scrolls by itself during a drag does so before the pointer is under it.
///
/// ```dart
/// RawScrollPadding(
///   padding: const EdgeInsets.only(top: 56),
///   child: ListView(
///     padding: const EdgeInsets.only(top: 56),
///     children: const [Text('First'), Text('Second')],
///   ),
/// )
/// ```
///
/// A bar with a large title covers less once the page has scrolled: give how
/// much in [scrolled], and what it is on the way there in [current], also as a
/// bar goes away on scroll. The lists aren't built again as [current] changes.
///
/// {@category Scrolling}
class RawScrollPadding extends InheritedWidget {
  /// Tells the lists in [child] that bars cover [padding] of it.
  const RawScrollPadding({
    super.key,
    required this.padding,
    EdgeInsets? scrolled,
    this.current,
    required super.child,
  }) : scrolled = scrolled ?? padding;

  /// What is covered with the page at its top, from each edge of [child], the
  /// safe area counted in.
  final EdgeInsets padding;

  /// What is still covered once the page has scrolled.
  final EdgeInsets scrolled;

  /// What is covered now: [padding] with the page at its top, on the way to
  /// [scrolled] as it scrolls, and less than that while a bar is away. Null when
  /// it is always [padding].
  final ValueListenable<EdgeInsets>? current;

  /// The nearest round [context]; null without one.
  ///
  /// It rebuilds [context] when [padding] or [scrolled] changes, not when the
  /// value of [current] does.
  static RawScrollPadding? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RawScrollPadding>();

  /// What of the box at [context] no bar covers now, on the screen. Without a
  /// [RawScrollPadding] round it that is what the safe area leaves,
  /// [MediaQueryData.padding].
  ///
  /// Ask for it when it is needed, as a drag moves: it doesn't rebuild
  /// [context]. The box has to be laid out.
  static Rect freeOf(BuildContext context) {
    final whole = _onScreen(context.findRenderObject()! as RenderBox),
        scope = context
            .getElementForInheritedWidgetOfExactType<RawScrollPadding>();
    final Rect free;
    if (scope?.findRenderObject() case final RenderBox page when page.hasSize) {
      final bars = scope!.widget as RawScrollPadding;
      free = (bars.current?.value ?? bars.padding).deflateRect(_onScreen(page));
    } else {
      final screen = context.getInheritedWidgetOfExactType<MediaQuery>()?.data;
      if (screen == null) return whole;
      free = screen.padding.deflateRect(Offset.zero & screen.size);
    }
    // Wholly under a bar nothing is left, at the edge it lies past.
    return Rect.fromLTRB(
      clampDouble(free.left, whole.left, whole.right),
      clampDouble(free.top, whole.top, whole.bottom),
      clampDouble(free.right, whole.left, whole.right),
      clampDouble(free.bottom, whole.top, whole.bottom),
    );
  }

  static Rect _onScreen(RenderBox box) => MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );

  @override
  bool updateShouldNotify(RawScrollPadding old) =>
      padding != old.padding ||
      scrolled != old.scrolled ||
      current != old.current;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<EdgeInsets>('padding', padding))
      ..add(
        DiagnosticsProperty<EdgeInsets>(
          'scrolled',
          scrolled,
          defaultValue: padding,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsets>(
          'current',
          current?.value,
          defaultValue: null,
        ),
      );
  }
}
