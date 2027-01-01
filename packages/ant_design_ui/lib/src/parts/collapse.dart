import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A panel of an [AntCollapse].
///
/// {@category Containers}
@immutable
class AntCollapsePanel<T> {
  /// A panel with a [title] that opens [child].
  const AntCollapsePanel({
    required this.value,
    required this.title,
    required this.child,
    this.extra,
    this.enabled = true,
    this.maintainState = false,
  });

  /// The value it stands for in [AntCollapse.expanded].
  final T value;

  /// The title.
  final Widget title;

  /// The content.
  final Widget child;

  /// A widget at the end of the title, which can have its own button.
  final Widget? extra;

  /// Whether it can be opened and closed.
  final bool enabled;

  /// Whether [child] keeps its state while it is hidden.
  final bool maintainState;
}

/// Titles below each other; a press on one opens or closes its content.
///
/// ```dart
/// const AntCollapse<String>(
///   initiallyExpanded: {'hours'},
///   panels: [
///     AntCollapsePanel(
///       value: 'hours',
///       title: Text('Hours'),
///       child: Text('They are counted by the quarter.'),
///     ),
///     AntCollapsePanel(
///       value: 'invoices',
///       title: Text('Invoices'),
///       child: Text('They go out on the first of the month.'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class AntCollapse<T> extends StatelessWidget {
  /// A collapse with [panels].
  const AntCollapse({
    super.key,
    required this.panels,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.accordion = false,
    this.bordered = true,
    this.ghost = false,
    this.arrowAtEnd = false,
    this.size = AntSize.middle,
    this.headingLevel,
    this.style,
  });

  /// The panels.
  final List<AntCollapsePanel<T>> panels;

  /// The values of the open ones; when null, it keeps them itself.
  final Set<T>? expanded;

  /// The values of those that are open at first, when [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Called with the values that should be open when a title is pressed.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether opening one closes the others.
  final bool accordion;

  /// Whether it has a border, and a white background behind open content. On a
  /// phone only a `side` in the style makes a border all around; without it
  /// there are lines above and below.
  final bool bordered;

  /// Whether it has no background and no lines.
  final bool ghost;

  /// Whether the arrow is at the end of the title, as it always is on a phone.
  final bool arrowAtEnd;

  /// The size on a desktop.
  final AntSize size;

  /// The heading level of the titles, for a screen reader.
  final int? headingLevel;

  /// Its style, over [AntThemeData.collapseStyle]. The text, the icon and
  /// `padding` are those of the titles.
  ///
  /// Doesn't use `minimumSize`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).collapseStyle];
    final part = AntPart(context, layers, const {}, size: size, control: false);
    final c = part.colors;
    final phone = part.isMobile;
    final edge = part.rimOr(c.border);
    // A phone's goes from edge to edge between two lines, unless a style gives
    // it a side: that is round it all.
    final framed = bordered && !ghost && (!phone || (part.rimWidth ?? 0) > 0);
    final line = part.look.sideColor ?? c.border;
    final face = AntFace(
      fill:
          part.look.backgroundColor ??
          (ghost
              ? c.fillQuaternary.withValues(alpha: 0)
              : phone
              ? c.container
              : c.fillQuaternary),
      line: framed ? line : null,
      radius: phone && !framed ? 0 : part.corners.lg,
      corners: part.look.borderRadius?.resolve(part.direction),
    );
    return RawAccordion<T>(
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      multiple: !accordion,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: phone && !ghost && !framed
              ? Border.symmetric(horizontal: edge)
              : null,
        ),
        child: AntSurface(
          face: framed ? part.rimmed(face) : face,
          child: Padding(
            padding: framed
                ? const EdgeInsets.all(1)
                : EdgeInsets.symmetric(
                    vertical: phone && !ghost ? edge.width : 0,
                  ),
            child: RawClipRRect(
              borderRadius: phone && !framed
                  ? BorderRadius.zero
                  : part.cornersOf(face),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, panel) in panels.indexed) ...[
                    if (i > 0 && !ghost)
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: phone ? 12 : 0,
                        ),
                        child: AntHairline(color: line),
                      ),
                    _panel(context, layers, part, panel, line),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _panel(
    BuildContext context,
    List<AntStyle?> layers,
    AntPart part,
    AntCollapsePanel<T> panel,
    Color line,
  ) {
    final c = part.colors;
    final m = part.metrics;
    final phone = part.isMobile;
    final body = switch (part.size) {
      _ when phone => const EdgeInsets.all(12),
      AntSize.small => EdgeInsets.all(m.sm),
      AntSize.middle => EdgeInsets.fromLTRB(
        16,
        ghost
            ? m.sm
            : bordered
            ? m.base
            : 4,
        16,
        ghost ? m.sm : m.base,
      ),
      AntSize.large => EdgeInsets.symmetric(
        horizontal: m.lg,
        vertical: ghost ? m.sm : m.lg,
      ),
    };
    final open = DefaultTextStyle(
      style: phone
          ? part.type.small.copyWith(color: c.textTertiary, height: 1.5)
          : part.words.copyWith(color: c.text),
      child: SizedBox(
        width: double.infinity,
        child: Padding(padding: body, child: panel.child),
      ),
    );
    return RawDisclosure(
      value: panel.value,
      enabled: panel.enabled,
      heading: true,
      headingLevel: headingLevel,
      maintainState: panel.maintainState,
      motion: rawReduceMotionOf(context)
          ? RawMotion.none
          : phone
          ? const RawMotion.spring(dampingRatio: 0.884, stiffness: 200)
          : const RawMotion.timed(
              duration: antMid,
              curve: antEaseInOut,
              reverseCurve: FlippedCurve(antEaseInOut),
            ),
      headerBuilder: (context, details) {
        final title = RawButton(
          onPressed: details.toggle,
          mouseCursor: AntPart.cursor(layers, enabled: details.toggle != null),
          builder: (context, states, _) => _title(
            AntPart(context, layers, states, size: size, control: false),
            panel,
            details,
          ),
        );
        final extra = panel.extra;
        return extra == null
            ? title
            : Row(
                children: [
                  Expanded(child: title),
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: phone ? 12 : m.base,
                    ),
                    // Said after the title.
                    child: Semantics(container: true, child: extra),
                  ),
                ],
              );
      },
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        builder: (context, body) {
          final t = details.animation.value.clamp(0.0, 1.0);
          return ClipRect(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: t,
              child: phone ? body : Opacity(opacity: t, child: body),
            ),
          );
        },
        child: phone && !ghost
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 12),
                    child: AntHairline(color: line),
                  ),
                  open,
                ],
              )
            : ghost || !bordered
            ? open
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: c.container,
                  border: Border(top: BorderSide(color: line)),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: open,
                ),
              ),
      ),
    );
  }

  Widget _title(
    AntPart part,
    AntCollapsePanel<T> panel,
    RawDisclosureDetails details,
  ) {
    final c = part.colors;
    final m = part.metrics;
    final phone = part.isMobile;
    final end = arrowAtEnd || phone;
    final ink = part.ink(phone ? c.text : part.inkOwn);
    final type = phone ? part.type.large : part.words;
    final line = MediaQuery.textScalerOf(part.context)
        .scale(type.fontSize! * type.height!);
    final arrow = AnimatedBuilder(
      animation: details.animation,
      builder: (context, sign) {
        final t = details.animation.value;
        final ltr = part.direction == TextDirection.ltr;
        return Transform.rotate(
          angle: phone ? -math.pi * t : (ltr ? math.pi / 2 : -math.pi / 2) * t,
          child: sign,
        );
      },
      child: phone
          ? AntIcon(
              AntMarks.right,
              size: part.look.iconSize ?? 19,
              color: part.iconInk(c.textQuaternary),
            )
          : AntIcon(
              AntIcons.rightOutlined,
              size: part.look.iconSize ?? part.type.small.fontSize,
              color: part.iconInk(ink),
            ),
    );
    final sign = SizedBox(
      height: line,
      child: Center(
        widthFactor: 1,
        child: phone ? RotatedBox(quarterTurns: 1, child: arrow) : arrow,
      ),
    );
    return part.surface(
      AntFace(
        fill: phone && part.isPressed
            ? c.border
            : c.border.withValues(alpha: 0),
        radius: 0,
        // Inside: the next title leaves no room for a ring.
        focusGap: -3,
      ),
      rim: false,
      child: antPale(
        part,
        Padding(
          padding: part.padding(
            phone
                ? const EdgeInsets.all(12)
                : switch (part.size) {
                    AntSize.small => EdgeInsets.symmetric(
                      horizontal: m.sm,
                      vertical: m.xs,
                    ),
                    AntSize.middle => EdgeInsets.symmetric(
                      horizontal: m.base,
                      vertical: m.sm,
                    ),
                    AntSize.large => EdgeInsets.symmetric(
                      horizontal: m.lg,
                      vertical: m.base,
                    ),
                  },
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!end) ...[sign, SizedBox(width: m.sm)],
              Expanded(
                child: AntWords(
                  style: part.text(type, ink),
                  duration: antSlow,
                  child: panel.title,
                ),
              ),
              if (end) ...[SizedBox(width: phone ? 4 : m.sm), sign],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('panels', panels.length))
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(FlagProperty('accordion', value: accordion, ifTrue: 'accordion'))
      ..add(FlagProperty('bordered', value: bordered, ifFalse: 'no line'))
      ..add(FlagProperty('ghost', value: ghost, ifTrue: 'ghost'))
      ..add(EnumProperty<AntSize>('size', size))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
