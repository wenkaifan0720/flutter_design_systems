import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import 'common.dart';
import 'rim_scroll.dart';

/// A row (or a column) of keys set into one enamel plate in a chrome bezel:
/// a text editor's formatting, a canvas's tools. The keys sit in seats cut
/// in the plate. Arrows move between the keys; Tab leaves the toolbar. With
/// [overflowBuilder], keys that do not fit fold into what it builds.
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
  });

  /// The keys, with [StreamlineToolbarDivider]s between groups.
  final List<Widget> children;

  /// What a screen reader calls the toolbar.
  final String? semanticLabel;

  /// A row or a column.
  final Axis direction;

  /// Builds the key the keys that do not fit fold into; with none, the
  /// toolbar scrolls, its keys sliding under the bezel, which shades the
  /// edge more of them lie past.
  final RawToolbarOverflowBuilder? overflowBuilder;

  /// Whether the keys sit in a plate of their own, or straight on the
  /// surface they are on.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final overflow = overflowBuilder;
    // The keys sit 7 in from the plate's edge: the bezel's 3, then 4 of
    // enamel. A line that scrolls runs out to the bezel, and its keys slide
    // under it.
    final Widget line = overflow == null
        ? Padding(
            padding: EdgeInsets.all(framed ? 3 : 0),
            child: RimScroll(
              radius: framed ? _radius - 3 : 0,
              clip: framed,
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: SingleChildScrollView(
                  scrollDirection: direction,
                  padding: EdgeInsets.all(framed ? 4 : 0),
                  child: Flex(
                    direction: direction,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: children,
                  ),
                ),
              ),
            ),
          )
        : Padding(
            padding: EdgeInsets.all(framed ? 7 : 0),
            child: RawToolbarOverflow(
              direction: direction,
              spacing: 4,
              overflowBuilder: overflow,
              isSeparator: (i) => children[i] is StreamlineToolbarDivider,
              children: children,
            ),
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: InToolbar(
        child: framed
            ? InkPaint(
                painter: _PlatePainter(Metal.of(context)),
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
  _PlatePainter(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) =>
      m.panel(c, rr(Offset.zero & s, StreamlineToolbar._radius), 3);

  @override
  bool shouldRepaint(_PlatePainter old) => old.m != m;
}

/// A line engraved across a [StreamlineToolbar] between groups of keys.
///
/// {@category Actions}
class StreamlineToolbarDivider extends StatelessWidget {
  /// A line across a toolbar running in [direction].
  const StreamlineToolbarDivider({super.key, this.direction = Axis.horizontal});

  /// The toolbar's direction: a line down a row, across a column.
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
        child: InkPaint(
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

/// A page's main action, floating over it: a large round catalin key in
/// the accent, in a chrome ring (with [label], a capsule). It travels into
/// its ring when pressed, like every key.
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
  /// A floating key showing [icon].
  const StreamlineFloatingActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.label,
    this.focusNode,
    this.autofocus = false,
  }) : assert(semanticLabel != null || label != null);

  /// Its icon.
  final Widget icon;

  /// What it does; null turns it off.
  final VoidCallback? onPressed;

  /// What a screen reader says; [label]'s words when null.
  final String? semanticLabel;

  /// Words beside the icon: an extended key.
  final Widget? label;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first shows.
  final bool autofocus;

  static const double _size = 60;

  @override
  Widget build(BuildContext context) => RawToasterKeepClear(
    child: RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel ?? wordsOf(label),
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
                  rr(Offset.zero & s, keyCorner(s.height)),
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
