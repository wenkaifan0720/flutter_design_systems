/// A toolbar in Neumorphism's hand.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The controls that act on one thing (a note's formatting, a player's
/// transport) on one line: [NeumorphicIconButton]s (pressed into the wall
/// while `selected`), [NeumorphicButton]s and a [NeumorphicToggleGroup], a
/// control's breath between them, each casting its own soft shadow.
///
/// The line is one tab stop: Tab lands on the control used last (the first
/// at first), the next Tab leaves. Left and Right ([direction]'s arrows,
/// mirrored right to left) move between the controls and wrap, Home and End
/// go to the ends, turned-off controls are passed over and a text field
/// keeps its own arrows; keyboard focus lifts each control in the look's
/// own way. A screen reader hears a group named [semanticLabel] round the
/// controls' own nodes. Built on ui_core's RawToolbar.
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

  /// What a screen reader calls the toolbar ("Formatting").
  final String? semanticLabel;

  /// Along the line (the default) or down.
  final Axis direction;

  /// Builds a "More" control for the controls that do not fit (a
  /// [NeumorphicMenu] of them, say), given the indexes of the hidden
  /// [children]; null: the line scrolls along instead.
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
