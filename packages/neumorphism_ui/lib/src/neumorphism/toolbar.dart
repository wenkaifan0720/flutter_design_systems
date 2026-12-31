/// Neumorphism's toolbar.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A toolbar for controls that belong together, such as those for the format of
/// a text. Put [NeumorphicIconButton]s, [NeumorphicButton]s and a
/// [NeumorphicToggleGroup] in it.
///
/// Tab goes to the control used last, and the next Tab leaves the toolbar. The
/// arrow keys move between the controls. From a search field or a slider in it,
/// Tab goes on to the next control.
///
/// ```dart
/// NeumorphicToolbar(semanticLabel: 'Formatting', children: [NeumorphicIconButton(const Icon(LucideIcons.bold), semanticLabel: 'Bold', selected: bold, onPressed: toggleBold)])
/// ```
class NeumorphicToolbar extends StatelessWidget {
  /// A toolbar of [children].
  const NeumorphicToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
  });

  /// The controls, in order.
  final List<Widget> children;

  /// The name for a screen reader, such as "Text formatting".
  final String? semanticLabel;

  /// Whether the controls are side by side or one above the other.
  final Axis direction;

  /// Builds a control for those that don't fit, such as a [NeumorphicMenu],
  /// from the indexes of the hidden [children]. Null lets the toolbar scroll.
  final RawToolbarOverflowBuilder? overflowBuilder;

  @override
  Widget build(BuildContext context) {
    final overflow = overflowBuilder;
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: overflow == null
          ? _ShadowsOut(
              direction: direction,
              // No scrollbar over the controls, as over a strip of tabs.
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: SingleChildScrollView(
                  scrollDirection: direction,
                  // The controls' light and shade reach past the line: they
                  // are cut only at the line's ends, and only while it scrolls.
                  clipBehavior: Clip.none,
                  child: Flex(
                    direction: direction,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: children,
                  ),
                ),
              ),
            )
          : RawToolbarOverflow(
              direction: direction,
              spacing: 12,
              overflowBuilder: overflow,
              children: children,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      )
      ..add(
        ObjectFlagProperty<RawToolbarOverflowBuilder>.has(
          'overflowBuilder',
          overflowBuilder,
        ),
      );
  }
}

// Cuts the line at its two ends while it scrolls (what is scrolled out of
// view stays out of view) and nowhere else: the controls' light and shade
// reach past its sides, and past its ends while it fits.
class _ShadowsOut extends StatefulWidget {
  const _ShadowsOut({required this.direction, required this.child});

  final Axis direction;
  final Widget child;

  @override
  State<_ShadowsOut> createState() => _ShadowsOutState();
}

class _ShadowsOutState extends State<_ShadowsOut> {
  bool _scrolls = false;

  bool _heard(ScrollMetricsNotification note) {
    final scrolls = note.metrics.maxScrollExtent > 0;
    if (scrolls != _scrolls) setState(() => _scrolls = scrolls);
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: _heard,
        child: _scrolls
            ? ClipRect(clipper: _Ends(widget.direction), child: widget.child)
            : widget.child,
      );
}

class _Ends extends CustomClipper<Rect> {
  const _Ends(this.direction);

  final Axis direction;

  // As far past the sides as any light or shade reaches.
  static const double _reach = 1000;

  @override
  Rect getClip(Size size) => direction == Axis.horizontal
      ? Rect.fromLTRB(0, -_reach, size.width, size.height + _reach)
      : Rect.fromLTRB(-_reach, 0, size.width + _reach, size.height);

  @override
  bool shouldReclip(_Ends oldClipper) => oldClipper.direction != direction;
}
