import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'feedback.dart' show HologramSpinner;

/// A heading that opens and closes what is under it: a chevron that turns
/// down, the title, and the body drawn down under it (at once under Reduce
/// Motion). Enter or Space toggles it; the heading lights under a pointer
/// and the keyboard. Built on ui_core's `RawDisclosure`.
///
/// In a [HologramAccordion] give it a [value]; the accordion keeps which
/// are open.
///
/// ```dart
/// HologramDisclosure(title: const Text('Rounding'), child: const Text('To the quarter hour.'))
/// ```
///
/// {@category Display}
class HologramDisclosure extends StatelessWidget {
  /// A disclosure of [child] under [title].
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

  /// The heading's words.
  final Widget title;

  /// What it opens to.
  final Widget child;

  /// A glyph before the title.
  final Widget? leading;

  /// What stands at the heading's end: a count, a status.
  final Widget? trailing;

  /// Its key in a [HologramAccordion].
  final Object? value;

  /// Whether it is open, when the app keeps it; null keeps it here.
  final bool? expanded;

  /// Whether it starts open, when it keeps it.
  final bool initiallyExpanded;

  /// Called with whether it is opening.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether it opens and closes.
  final bool enabled;

  /// Whether the body keeps its state while closed.
  final bool maintainState;

  /// Its style over [HologramThemeData.disclosureStyle]: the heading's
  /// `foregroundColor`, `padding`, `textStyle` (selected while open).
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
            radius: theme.controlRadius,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: theme.controlHeight + 4),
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
                        child: DefaultTextStyle(
                          style: theme.textTheme.bodyStrong
                              .merge(look.textStyle)
                              .copyWith(color: ink),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          child: title,
                        ),
                      ),
                      if (trail != null) ...[
                        const SizedBox(width: 12),
                        DefaultTextStyle(
                          style: theme.textTheme.caption.copyWith(
                            color: off ? c.inkFaint : c.inkMuted,
                          ),
                          child: trail,
                        ),
                      ],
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

/// Disclosures stacked in one plane, a rule of light between them. The
/// arrows move between their headings, Home and End go to the ends; with
/// [multiple] false, opening one closes the others. Built on ui_core's
/// `RawAccordion`.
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
  /// An accordion of [children], each a [HologramDisclosure] with a value.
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

  /// The disclosures.
  final List<Widget> children;

  /// The values open, when the app keeps them; null keeps them here.
  final Set<T>? expanded;

  /// The values open at first, when it keeps them.
  final Set<T> initiallyExpanded;

  /// Called with the values open after a change.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several may be open at once.
  final bool multiple;

  /// Whether the last open one may close.
  final bool collapsible;

  /// Whether they stand in a plane.
  final bool framed;

  /// Its style over [HologramThemeData.accordionStyle]: `sideColor` (its
  /// plane's light and its rules).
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

/// A group of rows under one heading: the rows in one plane of light, a
/// rule between them, a note under the group. The heading names the group
/// to a screen reader.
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
  /// A group of [children].
  const HologramListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.style,
  });

  /// The rows.
  final List<Widget> children;

  /// Words over the group.
  final Widget? header;

  /// A note under it.
  final Widget? footer;

  /// Its style over [HologramThemeData.listGroupStyle]: `sideColor` (its
  /// plane's light and its rules).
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
          Padding(
            // In line with the rows' words.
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
          const SizedBox(height: 8),
        ],
        HologramSurface(
          kind: HologramSurfaceKind.plane,
          color: look.sideColor,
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

/// A scroll view with Hologram's scroll bar: a thin bar of light that a
/// drag moves and that brightens under a pointer; a press on the track
/// pages. The area is a tab stop, so the arrows, Page Up and Page Down
/// scroll it, and its edge lights while the keyboard is on it. Built on
/// ui_core's `RawScrollArea`.
///
/// [child] must scroll with [controller].
///
/// {@category Display}
class HologramScrollArea extends StatelessWidget {
  /// A scroll area round [child].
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

  /// The controller [child] scrolls with.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// Whether the bar shows at rest; otherwise while it scrolls and under
  /// a pointer.
  final bool alwaysShown;

  /// Whether the area is a tab stop.
  final bool focusable;

  /// What a screen reader calls the area.
  final String? semanticLabel;

  /// Its style over [HologramThemeData.scrollAreaStyle]: `sideColor` (the
  /// bar's light).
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

/// Two panes and a divider a drag moves: a rule of light with a grip that
/// lights under a pointer, a drag and the keyboard. The divider is a tab
/// stop: the arrows move it, Enter folds the first pane away and brings it
/// back. Built on ui_core's `RawSplitView`.
///
/// ```dart
/// HologramSplitView(first: list, second: detail, initialFraction: 0.35, minFirst: 220)
/// ```
///
/// {@category Display}
class HologramSplitView extends StatefulWidget {
  /// [first] and [second] split by a divider.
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

  /// The first pane: the start, or the top.
  final Widget first;

  /// The second pane.
  final Widget second;

  /// Which way the panes lie: side by side, or one over the other.
  final Axis axis;

  /// The first pane's share, when the app keeps it; null keeps it here.
  final double? fraction;

  /// The first pane's share at first, when it keeps it.
  final double initialFraction;

  /// Called with the share as the divider moves.
  final ValueChanged<double>? onChanged;

  /// The least the first pane is.
  final double minFirst;

  /// The least the second pane is.
  final double minSecond;

  /// What a screen reader calls the divider.
  final String? semanticLabel;

  /// Its style over [HologramThemeData.splitViewStyle]: `sideColor` (the
  /// divider's light).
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
                radius: 999,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Pull to refresh: a pull on [child] (a scroll view) draws a disc of
/// light down, its ring filling as the pull nears its mark; let go past it
/// and the ring runs until [onRefresh] ends. A screen reader gets a
/// "Refresh" action and hears it start and end. Built on ui_core's
/// `RawRefreshIndicator`.
///
/// ```dart
/// HologramRefreshIndicator(onRefresh: reload, child: ListView(children: rows))
/// ```
///
/// {@category Feedback}
class HologramRefreshIndicator extends StatelessWidget {
  /// Pull to refresh on [child].
  const HologramRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.refreshLabel,
    this.style,
  });

  /// Called on a full pull; the ring runs until it completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// The screen reader's action's name; "Refresh" when null.
  final String? refreshLabel;

  /// Its style over [HologramThemeData.refreshStyle]: `sideColor` (the
  /// disc's light).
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
