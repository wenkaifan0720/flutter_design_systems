import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rim_scroll.dart';

/// A row or column of buttons on one surface, as for formatting text. The arrow
/// keys move between them, and Tab leaves the toolbar. From a search field or a
/// slider in it, Tab goes on to the next control. With an [overflowBuilder] the
/// buttons that don't fit go into what it builds.
///
/// ```dart
/// StreamlineToolbar(
///   semanticLabel: 'Formatting',
///   children: [
///     StreamlineIconButton(
///       icon: const StreamlineIcon(StreamlineIcons.edit),
///       semanticLabel: 'Edit',
///       onPressed: () {},
///     ),
///     const StreamlineToolbarDivider(),
///     StreamlineIconButton(
///       icon: const StreamlineIcon(StreamlineIcons.trash),
///       semanticLabel: 'Delete',
///       onPressed: () {},
///     ),
///   ],
/// )
/// ```
///
/// {@category Actions}
class StreamlineToolbar extends StatelessWidget {
  /// A toolbar of [children].
  const StreamlineToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
    this.framed = true,
    this.style,
  });

  /// The buttons, with a [StreamlineToolbarDivider] between groups.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it is a row or a column.
  final Axis direction;

  /// Builds the button that holds what doesn't fit. When null, the toolbar
  /// scrolls instead.
  final RawToolbarOverflowBuilder? overflowBuilder;

  /// Whether the toolbar has a surface of its own. When false, the buttons
  /// stand directly on what is behind them.
  final bool framed;

  /// Its style, over [StreamlineThemeData.toolbarStyle]. Uses `backgroundColor`
  /// for the surface, `borderRadius`, `padding` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).toolbarStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final overflow = overflowBuilder;
    final look = RawStyleOf([
      style,
      StreamlineTheme.of(context).toolbarStyle,
    ], const {});
    final dir = Directionality.of(context);
    final radius = radiusOf(look, dir) ?? Metal.of(context).corner(_radius);
    final room = look.padding(dir) ?? const EdgeInsets.all(4);
    final rim = Metal.of(context).rim(3);
    // The keys sit 7 in from the plate's edge: the bezel's 3, then 4 of
    // enamel. A line that scrolls runs out to the bezel, and its keys slide
    // under it.
    final Widget line = overflow == null
        ? Padding(
            padding: EdgeInsets.all(framed ? rim : 0),
            child: RimScroll(
              radius: framed ? math.max(0, radius - rim) : 0,
              clip: framed,
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: SingleChildScrollView(
                  scrollDirection: direction,
                  padding: framed ? room : EdgeInsets.zero,
                  child: Flex(
                    direction: direction,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: AppContent.all(children),
                  ),
                ),
              ),
            ),
          )
        : Padding(
            padding: framed ? room + EdgeInsets.all(rim) : EdgeInsets.zero,
            child: RawToolbarOverflow(
              direction: direction,
              spacing: 4,
              overflowBuilder: overflow,
              isSeparator: (i) => children[i] is StreamlineToolbarDivider,
              children: AppContent.all(children),
            ),
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: InToolbar(
        child: framed
            ? StreamlinePaint(
                painter: _PlatePainter(Metal.of(context), radius),
                child: StreamlineSeat(child: line),
              )
            : line,
      ),
    );
  }

  static const double _radius = 14;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(EnumProperty('direction', direction))
      ..add(FlagProperty('framed', value: framed, ifFalse: 'unframed'));
  }
}

class _PlatePainter extends CustomPainter {
  _PlatePainter(this.m, this.radius);

  final Metal m;
  final double radius;

  @override
  void paint(Canvas c, Size s) => m.panel(c, rr(Offset.zero & s, radius), 3);

  @override
  bool shouldRepaint(_PlatePainter old) => old.m != m || old.radius != radius;
}

/// A line between groups of buttons in a [StreamlineToolbar].
///
/// {@category Actions}
class StreamlineToolbarDivider extends StatelessWidget {
  /// A line in a toolbar that runs in [direction].
  const StreamlineToolbarDivider({super.key, this.direction = Axis.horizontal});

  /// The toolbar's direction.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final across = direction == Axis.horizontal;
    return Padding(
      padding: across
          ? const EdgeInsets.symmetric(horizontal: 4)
          : const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        width: across ? 2 : 28,
        height: across ? 28 : 2,
        child: StreamlinePaint(
          painter: _CutPainter(Metal.of(context), across: across),
        ),
      ),
    );
  }
}

class _CutPainter extends CustomPainter {
  _CutPainter(this.m, {required this.across});

  final Metal m;
  final bool across;

  @override
  void paint(Canvas c, Size s) {
    final night = m.night;
    final dark = fill(
      night ? const Color(0x8C000000) : const Color(0x2E1C2630),
    );
    final lit = fill(night ? const Color(0x14FFFFFF) : const Color(0xB3FFFFFF));
    if (across) {
      c
        ..drawRect(Rect.fromLTWH(0, 0, 1, s.height), dark)
        ..drawRect(Rect.fromLTWH(1, 0, 1, s.height), lit);
    } else {
      c
        ..drawRect(Rect.fromLTWH(0, 0, s.width, 1), dark)
        ..drawRect(Rect.fromLTWH(0, 1, s.width, 1), lit);
    }
  }

  @override
  bool shouldRepaint(_CutPainter old) => old.m != m || old.across != across;
}

/// The main action of a page, floating over it: a large round button in the
/// accent colour, or a wide one with a [label].
///
/// ```dart
/// StreamlineFloatingActionButton(
///   icon: const StreamlineIcon(StreamlineIcons.plus),
///   semanticLabel: 'New task',
///   onPressed: () {},
/// )
/// ```
///
/// {@category Actions}
class StreamlineFloatingActionButton extends StatelessWidget {
  /// A floating button with [icon].
  const StreamlineFloatingActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.label,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(semanticLabel != null || label != null);

  /// The icon.
  final Widget icon;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// A label beside the icon, which makes the button wide.
  final Widget? label;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  static const double _size = 60;

  /// Its style, over [StreamlineThemeData.fabStyle]. Uses `backgroundColor`,
  /// `foregroundColor`, `textStyle`, `mouseCursor` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).fabStyle],
    _build,
    ground: DressedGround.cast,
  );

  Widget _build(BuildContext context) => RawToasterKeepClear(
    child: RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel ?? wordsOf(label),
      mouseCursor: cursorOf([style, StreamlineTheme.of(context).fabStyle]),
      builder: (context, states, _) {
        final m = Metal.of(context);
        final theme = m.theme;
        final c = m.colors;
        final words = label;
        final ink = c.onAccent;
        final face = IconTheme.merge(
          data: IconThemeData(
            color: ink,
            // Beside words it grows with them.
            size: words == null
                ? 24
                : MediaQuery.textScalerOf(context).scale(24).clamp(24, 36),
            applyTextScaling: false,
          ),
          child: words == null
              ? Center(child: icon)
              : Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(22, 10, 26, 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      icon,
                      const Gap(10),
                      Flexible(
                        child: legendOf(
                          context,
                          words,
                          theme.textTheme.legend.copyWith(color: ink),
                          caps: theme.textTheme.capitals,
                          maxLines: 2,
                        ),
                      ),
                    ],
                  ),
                ),
        );
        return ConstrainedBox(
          constraints: const BoxConstraints(minWidth: _size, minHeight: _size),
          child: SizedBox(
            width: words == null ? _size : null,
            height: words == null ? _size : null,
            child: MetalPart(
              states: states,
              paint: (cv, s, v) {
                final key = m.frame(
                  cv,
                  m.key(Offset.zero & s, most: keyCorner(s.height)),
                  4,
                  false,
                  focus: v.focus,
                );
                m.catalin(cv, key, c.accent, v);
              },
              travel: (v) => 2 * v.press,
              child: face,
            ),
          ),
        );
      },
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('semanticLabel', semanticLabel));
  }
}
