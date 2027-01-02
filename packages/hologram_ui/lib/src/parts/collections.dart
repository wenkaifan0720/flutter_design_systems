import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'feedback.dart' show HologramSpinner;

/// A heading that opens and closes the content below it.
///
/// Enter and Space do the same as a tap. With Reduce Motion the content only
/// fades. In a [HologramAccordion] it needs a [value], and the accordion
/// remembers what is open.
///
/// ```dart
/// HologramDisclosure(title: const Text('Rounding'), child: const Text('To the quarter hour.'))
/// ```
///
/// {@category Display}
class HologramDisclosure extends StatelessWidget {
  /// A [title] that opens and closes [child].
  const HologramDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.leading,
    this.trailing,
    this.value,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.enabled = true,
    this.maintainState = false,
    this.style,
  });

  /// The title.
  final Widget title;

  /// The content.
  final Widget child;

  /// An icon before the title.
  final Widget? leading;

  /// What is at the end of the heading, such as a number.
  final Widget? trailing;

  /// Its value in a [HologramAccordion].
  final Object? value;

  /// Whether it is open, when the app remembers it; null leaves it to the
  /// component.
  final bool? expanded;

  /// Whether it is open at first, when [expanded] is null.
  final bool initiallyExpanded;

  /// Called with whether it opens.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether it can be opened and closed.
  final bool enabled;

  /// Whether the content keeps its state while it is closed.
  final bool maintainState;

  /// The style of the heading, over [HologramThemeData.disclosureStyle], with
  /// [WidgetState.selected] while it is open.
  ///
  /// Uses `foregroundColor`, `textStyle`, `padding` and `mouseCursor`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.disclosureStyle];
    final lead = leading;
    final trail = trailing;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return RawDisclosure(
      value: value,
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      enabled: enabled,
      heading: true,
      maintainState: maintainState,
      motion: theme.motion.travel,
      layoutBuilder: (context, header, body) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, ?body],
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        mouseCursor: hologramCursor(layers),
        builder: (context, states, _) {
          final look = RawStyleOf(layers, {
            ...states,
            if (details.isExpanded) WidgetState.selected,
          });
          final off = states.contains(WidgetState.disabled);
          final ink = off ? c.inkFaint : (look.foregroundColor ?? c.ink);
          return HologramSurface(
            kind: HologramSurfaceKind.quiet,
            states: states,
            effects: look.effects,
            radius: theme.controlRadius,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: theme.density.height(theme.controlHeight + 4),
              ),
              child: Padding(
                padding:
                    look.padding(Directionality.of(context)) ??
                    const EdgeInsetsDirectional.fromSTEB(10, 8, 12, 8),
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: off ? c.inkFaint : c.inkMuted,
                    size: hologramGlyphSize(context, 18),
                  ),
                  child: Row(
                    children: [
                      AnimatedBuilder(
                        animation: details.animation,
                        builder: (context, glyph) => Transform.rotate(
                          // The end chevron turns to point down.
                          angle:
                              details.animation.value.clamp(0.0, 1.0) *
                              (rtl ? -math.pi / 2 : math.pi / 2),
                          child: glyph,
                        ),
                        child: HologramTheme.glyph(
                          context,
                          RawGlyph.chevronEnd,
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (lead != null) ...[lead, const SizedBox(width: 10)],
                      Expanded(
                        // Too long to stand beside the title, it goes under it.
                        child: RawBesideOrUnder(
                          spacing: 12,
                          underSpacing: 4,
                          end: trail == null
                              ? null
                              : DefaultTextStyle(
                                  style: theme.textTheme.caption.copyWith(
                                    color: off ? c.inkFaint : c.inkMuted,
                                  ),
                                  child: trail,
                                ),
                          child: DefaultTextStyle(
                            style: theme.textTheme.bodyStrong
                                .merge(look.textStyle)
                                .copyWith(color: ink),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            child: title,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        builder: (context, body) {
          final t = Curves.easeOutCubic.transform(
            details.animation.value.clamp(0.0, 1.0),
          );
          // Under Reduce Motion nothing travels: the body stands at its
          // height and only fades.
          final still = RawMotionScope.of(context) != RawMotionMode.full;
          return ClipRect(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: still ? 1 : t,
              child: Opacity(opacity: t, child: body),
            ),
          );
        },
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            10 + hologramGlyphSize(context, 18) + 10,
            2,
            12,
            14,
          ),
          child: DefaultTextStyle(
            style: theme.textTheme.body.copyWith(color: c.inkMuted),
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<bool?>('expanded', expanded, defaultValue: null),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// Several [HologramDisclosure]s on one surface, with lines between them.
///
/// The arrow keys, Home and End move between the headings. With [multiple]
/// false, one closes when another opens.
///
/// ```dart
/// HologramAccordion<String>(children: [
///   HologramDisclosure(value: 'a', title: const Text('Billing'), child: billing),
///   HologramDisclosure(value: 'b', title: const Text('Rounding'), child: rounding),
/// ])
/// ```
///
/// {@category Display}
class HologramAccordion<T> extends StatelessWidget {
  /// An accordion with [children], each a [HologramDisclosure] with a value.
  const HologramAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.framed = true,
    this.style,
  });

  /// The [HologramDisclosure]s.
  final List<Widget> children;

  /// The values that are open, when the app remembers them; null leaves it to
  /// the component.
  final Set<T>? expanded;

  /// The values that are open at first, when [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Called with the open values after a change.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several can be open at once.
  final bool multiple;

  /// Whether the last open one can be closed.
  final bool collapsible;

  /// Whether there is a surface behind them.
  final bool framed;

  /// Its style, over [HologramThemeData.accordionStyle].
  ///
  /// Uses `sideColor` for the surface and the lines.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final look = RawStyleOf([style, theme.accordionStyle], const {});
    final rule = look.sideColor?.withValues(alpha: 0.3) ?? theme.colors.rule;
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: SizedBox(height: 1, child: ColoredBox(color: rule)),
            ),
          child,
        ],
      ],
    );
    return RawAccordion<T>(
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      multiple: multiple,
      collapsible: collapsible,
      child: framed
          ? HologramSurface(
              kind: HologramSurfaceKind.plane,
              color: look.sideColor,
              effects: look.effects,
              radius: theme.panelRadius,
              child: Padding(padding: const EdgeInsets.all(4), child: column),
            )
          : column,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'single'))
      ..add(IntProperty('children', children.length));
  }
}

/// A group of rows on one surface, with lines between them, a heading above and
/// a note below.
///
/// A screen reader uses the heading as the name of the group.
///
/// ```dart
/// HologramListGroup(
///   header: const Text('Reminders'),
///   footer: const Text('Sent at 17:00 local.'),
///   children: [HologramListRow(title: const Text('Daily'), trailing: toggle)],
/// )
/// ```
///
/// {@category Display}
class HologramListGroup extends StatelessWidget {
  /// A group with [children].
  const HologramListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.style,
  });

  /// The rows.
  final List<Widget> children;

  /// The heading above the group.
  final Widget? header;

  /// A note below the group.
  final Widget? footer;

  /// Its style, over [HologramThemeData.listGroupStyle].
  ///
  /// Uses `sideColor` for the surface and the lines.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.listGroupStyle], const {});
    final rule = look.sideColor?.withValues(alpha: 0.3) ?? c.rule;
    final head = header;
    final foot = footer;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (head != null) ...[
          hologramHeading(
            head,
            Padding(
              // In line with the rows' words, the rows 4 in from the edge.
              padding: const EdgeInsetsDirectional.only(start: 16),
              child: Semantics(
                header: true,
                child: DefaultTextStyle(
                  style: theme.textTheme.label.copyWith(color: c.inkMuted),
                  child: head,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        HologramSurface(
          kind: HologramSurfaceKind.plane,
          color: look.sideColor,
          effects: look.effects,
          radius: theme.panelRadius,
          // A lit row stands inside the group's edge, a gap all round, as
          // a menu's items do, never on it.
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, row) in children.indexed) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: SizedBox(
                        height: 1,
                        child: ColoredBox(color: rule),
                      ),
                    ),
                  row,
                ],
              ],
            ),
          ),
        ),
        if (foot != null) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DefaultTextStyle(
              style: theme.textTheme.caption.copyWith(color: c.inkMuted),
              child: foot,
            ),
          ),
        ],
      ],
    );
  }
}

/// A scroll view with a scrollbar that can be dragged.
///
/// A press on the track scrolls by a page. The area takes the keyboard focus,
/// so that the arrow keys, Page Up and Page Down scroll it.
///
/// [child] has to scroll with [controller].
///
/// {@category Display}
class HologramScrollArea extends StatelessWidget {
  /// A scrollbar for [child].
  const HologramScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.alwaysShown = false,
    this.focusable = true,
    this.semanticLabel,
    this.style,
  });

  /// The controller of the scroll view in [child].
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// The direction it scrolls in.
  final Axis axis;

  /// Whether the scrollbar is always shown, or only while it scrolls and under
  /// the pointer.
  final bool alwaysShown;

  /// Whether the area takes the keyboard focus.
  final bool focusable;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.scrollAreaStyle].
  ///
  /// Uses `sideColor` for the scrollbar.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.scrollAreaStyle];
    return RawScrollArea(
      controller: controller,
      axis: axis,
      thickness: 10,
      minThumbLength: 28,
      visibility: alwaysShown
          ? RawScrollbarVisibility.always
          : RawScrollbarVisibility.auto,
      focusable: focusable,
      semanticLabel: semanticLabel,
      step: 40,
      // The area stays the Stack's first child, so the scroll view keeps
      // its state as the focus comes and goes.
      frameBuilder: (context, states, area) => Stack(
        children: [
          area,
          if (states.contains(WidgetState.focused))
            Positioned.fill(
              child: IgnorePointer(
                child: HologramSurface(
                  kind: HologramSurfaceKind.control,
                  states: const {WidgetState.focused},
                  radius: theme.controlRadius,
                  light: HologramLight.of(
                    HologramSurfaceKind.control,
                    const {WidgetState.focused},
                    colors: c,
                    effects: theme.effects,
                  ).copyWith(fill: 0),
                ),
              ),
            ),
        ],
      ),
      trackBuilder: (context, thumb) => const SizedBox.expand(),
      thumbBuilder: (context, thumb) {
        if (!thumb.visible) return const SizedBox.expand();
        final look = RawStyleOf(layers, thumb.states);
        final lit =
            thumb.states.contains(WidgetState.hovered) ||
            thumb.states.contains(WidgetState.dragged);
        // A thin bar at rest, wider under a pointer.
        return Padding(
          padding: axis == Axis.vertical
              ? EdgeInsets.symmetric(horizontal: lit ? 2 : 3.5, vertical: 2)
              : EdgeInsets.symmetric(vertical: lit ? 2 : 3.5, horizontal: 2),
          child: HologramSurface(
            kind: HologramSurfaceKind.track,
            states: {if (lit) WidgetState.selected},
            color: look.sideColor,
            effects: look.effects,
            radius: 999,
          ),
        );
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Axis>('axis', axis));
  }
}

/// Two areas with a line between them that can be dragged.
///
/// With the keyboard focus on the line, the arrow keys move it, and Enter
/// closes the first area and opens it again.
///
/// ```dart
/// HologramSplitView(first: list, second: detail, initialFraction: 0.35, minFirst: 220)
/// ```
///
/// {@category Display}
class HologramSplitView extends StatefulWidget {
  /// [first] and [second] beside each other.
  const HologramSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.5,
    this.onChanged,
    this.minFirst = 0,
    this.minSecond = 0,
    this.semanticLabel,
    this.style,
  });

  /// The first area, at the start or at the top.
  final Widget first;

  /// The second area.
  final Widget second;

  /// Whether they are side by side or one above the other.
  final Axis axis;

  /// The share of the first area, when the app remembers it; null leaves it to
  /// the component.
  final double? fraction;

  /// The share of the first area at first, when [fraction] is null.
  final double initialFraction;

  /// Called with the share while the line moves.
  final ValueChanged<double>? onChanged;

  /// The smallest size of the first area.
  final double minFirst;

  /// The smallest size of the second area.
  final double minSecond;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.splitViewStyle].
  ///
  /// Uses `sideColor` for the line and its handle.
  final RawStyle? style;

  @override
  State<HologramSplitView> createState() => _HologramSplitViewState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Axis>('axis', axis));
  }
}

class _HologramSplitViewState extends State<HologramSplitView> {
  late double _fraction = widget.initialFraction;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.splitViewStyle];
    return RawSplitView(
      first: widget.first,
      second: widget.second,
      axis: widget.axis,
      fraction: widget.fraction ?? _fraction,
      onChanged: (value) {
        if (widget.fraction == null) setState(() => _fraction = value);
        widget.onChanged?.call(value);
      },
      minFirst: widget.minFirst,
      minSecond: widget.minSecond,
      semanticLabel: widget.semanticLabel,
      dividerThickness: 9,
      hitExtent: 16,
      dividerBuilder: (context, states, axis) {
        final look = RawStyleOf(layers, states);
        final lit =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.dragged) ||
            states.contains(WidgetState.focused);
        final held =
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.dragged);
        final across = axis == Axis.horizontal;
        final rule = look.sideColor ?? (lit ? c.light : c.rule);
        return Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: across ? 1 : double.infinity,
              height: across ? double.infinity : 1,
              child: ColoredBox(color: rule),
            ),
            SizedBox(
              width: across ? 6 : (held ? 44 : 32),
              height: across ? (held ? 44 : 32) : 6,
              child: HologramSurface(
                kind: HologramSurfaceKind.track,
                // Held, the grip burns harder and draws longer than under a
                // pointer.
                states: {
                  if (lit) WidgetState.selected,
                  if (held) WidgetState.pressed,
                },
                color: look.sideColor,
                effects: look.effects,
                radius: 999,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Pull down to load again.
///
/// A disc comes down while the user pulls [child], with a ring that fills. When
/// it is full and the user lets go, the ring turns until [onRefresh] is done. A
/// screen reader has an action for it and says when it starts and ends.
///
/// ```dart
/// HologramRefreshIndicator(onRefresh: reload, child: ListView(children: rows))
/// ```
///
/// {@category Feedback}
class HologramRefreshIndicator extends StatelessWidget {
  /// Pull to refresh for [child].
  const HologramRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.refreshLabel,
    this.style,
  });

  /// Loads the content again. The ring turns until it completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// The name of the action for a screen reader; null uses "Refresh" in the
  /// user's language.
  final String? refreshLabel;

  /// Its style, over [HologramThemeData.refreshStyle].
  ///
  /// Uses `sideColor` for the disc and the ring.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final look = RawStyleOf([style, theme.refreshStyle], const {});
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      refreshLabel: refreshLabel,
      triggerDistance: 80,
      restExtent: 60,
      indicatorBuilder: (context, details) => SizedBox(
        height: details.extent,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.bottomCenter,
            minHeight: 0,
            maxHeight: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: SizedBox.square(
                dimension: 40,
                child: HologramSurface(
                  kind: HologramSurfaceKind.float,
                  color: look.sideColor,
                  effects: look.effects,
                  radius: 20,
                  child: Center(
                    child: HologramSpinner(
                      size: 22,
                      value: details.mode == RawRefreshIndicatorMode.refresh
                          ? null
                          : details.progress.clamp(0.0, 1.0),
                      style: style,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      child: child,
    );
  }
}
