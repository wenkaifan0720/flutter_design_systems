/// Panels side by side, with tabs that people drag to other places.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/divider_line.dart';
import '../helpers/edge_fade.dart';
import '../helpers/kit_paint.dart';
import '../helpers/slots.dart';
import '../helpers/styled.dart';
import '../theme.dart';

export 'package:ui_core/ui_core.dart'
    show
        RawDockGroup,
        RawDockLayout,
        RawDockNode,
        RawDockPanel,
        RawDockSide,
        RawDockSplit;

/// Panels side by side, in groups with tabs, that people arrange as in an editor.
/// Give it a height, with an [Expanded] or a [SizedBox].
///
/// Your app keeps the [layout]: [onChanged] gives the next one when people move,
/// close or resize a panel. A panel keeps what is typed in it and how far it is
/// scrolled wherever it goes.
///
/// A tab is dragged to other tabs, to a side of a panel, or to an edge. With the
/// keyboard Alt+Enter picks it up, on a Mac Option+Return, and the arrow keys bring it
/// to a place. In a narrow window all panels are tabs of one group.
///
/// ```dart
/// MinimalDockView(layout: layout, onChanged: (next) => setState(() => layout = next), panelOf: (id) => RawDockPanel(label: id, closable: true, builder: (context) => Center(child: Text(id))))
/// ```
class MinimalDockView extends StatelessWidget {
  /// The panels as [layout] has them.
  const MinimalDockView({
    super.key,
    required this.layout,
    required this.onChanged,
    required this.panelOf,
    this.trailingBuilder,
    this.actionsBuilder,
    this.emptyBuilder,
    this.style,
  });

  /// Where the panels are.
  final RawDockLayout layout;

  /// Called with the next layout when people select, close, move or resize
  /// something. Null disables all of it.
  ///
  /// The [RawDockLayout.panels] of both say which panels people close. To ask
  /// first whether to save one, use the next layout only after the answer:
  ///
  /// ```dart
  /// final closed = layout.panels.difference(next.panels);
  /// if (closed.any(unsaved.contains) && !await askToSave(closed)) return;
  /// setState(() => layout = next);
  /// ```
  final ValueChanged<RawDockLayout>? onChanged;

  /// Gives the panel for an id in [layout]; null for one that is gone.
  final RawDockPanel? Function(String id) panelOf;

  /// Builds what stands right after the last tab of a group, such as a button for a
  /// new one; null for none.
  final Widget? Function(BuildContext context, RawDockGroup group)?
  trailingBuilder;

  /// Builds the buttons at the end of a group's bar; null for none.
  final Widget? Function(BuildContext context, RawDockGroup group)?
  actionsBuilder;

  /// Fills a group that has an id and no panel; null leaves it empty.
  final Widget Function(BuildContext context, RawDockGroup group)? emptyBuilder;

  /// The style of a tab, over [MinimalComponentThemes.dockView].
  /// [WidgetState.selected] is the one that is shown, and [WidgetState.dragged] one
  /// that is dragged.
  ///
  /// Doesn't use `shape`, `side`, `overlayColor`, `tapTargetSize` and the
  /// widths of its sizes. Also uses `iconColor` and `iconSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final page = minimalBackgroundColor(context);
    final strip = Color.alphaBlend(t.sunken, page);
    final line = BorderSide(color: t.border, width: t.hairline);
    return RawDockView(
      layout: layout,
      onChanged: onChanged,
      panelOf: panelOf,
      dividerThickness: t.hairline,
      tabBuilder: (context, panel, details) =>
          _Tab(panel: panel, details: details, style: style, page: page),
      dividerBuilder: (context, states, axis) => MinimalDividerLine(
        states: {
          ...states,
          if (states.contains(WidgetState.hovered)) WidgetState.pressed,
        },
        axis: axis,
      ),
      targetBuilder: (context) => Padding(
        padding: const EdgeInsets.all(MinimalSpacing.s4),
        child: DecoratedBox(
          decoration: minimalFrame(
            t.shapes.small,
            fill: t.primary.withValues(alpha: 0.1),
            side: minimalLineSide(t.primary, math.max(1, t.borderWidth)),
          ),
        ),
      ),
      // Without one it still fades the tabs before it.
      trailingBuilder: (context, group) => _Trailing(
        height: _heightOf(context, [style, t.components.dockView]),
        fill: strip,
        child: trailingBuilder?.call(context, group),
      ),
      barBuilder: (context, group, axis, tabs) {
        final isRow = axis == Axis.horizontal;
        final actions = isRow ? actionsBuilder?.call(context, group) : null;
        final row = isRow ? _Faded(fill: strip, child: tabs) : tabs;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: strip,
            border: isRow && group.expanded ? Border(bottom: line) : null,
          ),
          child: MinimalBackgroundFill(
            fill: strip,
            child: actions == null
                ? row
                : Row(
                    children: [
                      Expanded(child: row),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: MinimalSpacing.s4,
                        ),
                        child: actions,
                      ),
                    ],
                  ),
          ),
        );
      },
      emptyBuilder: emptyBuilder,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawDockLayout>('layout', layout))
      ..add(
        ObjectFlagProperty<ValueChanged<RawDockLayout>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDockPanel? Function(String id)>.has(
          'panelOf',
          panelOf,
        ),
      )
      ..add(ObjectFlagProperty.has('trailingBuilder', trailingBuilder))
      ..add(ObjectFlagProperty.has('actionsBuilder', actionsBuilder))
      ..add(ObjectFlagProperty.has('emptyBuilder', emptyBuilder))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

// The height of a bar: a tab's, for the text size and the pointer.
double _heightOf(BuildContext context, List<MinimalStyle?> styles) => math.max(
  minimalGrownHeight(
    context,
    RawStyleOf(styles, const {}).boxSize(const Size(0, 36)).height,
  ),
  minimalTapTargetHeight(context),
);

// Whether tabs are cut off at the start, and at the end.
typedef _Cut = ({bool start, bool end});

class _CutScope extends InheritedNotifier<ValueNotifier<_Cut>> {
  const _CutScope({required super.notifier, required super.child});

  static _Cut of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CutScope>()!.notifier!.value;
}

// Tabs that fade into the bar where they are cut off. What stands after the last tab
// stays as it is, and fades those before it.
class _Faded extends StatefulWidget {
  const _Faded({required this.fill, required this.child});

  final Color fill;
  final Widget child;

  @override
  State<_Faded> createState() => _FadedState();
}

class _FadedState extends State<_Faded> {
  final _cut = ValueNotifier<_Cut>((start: false, end: false));

  @override
  void dispose() {
    _cut.dispose();
    super.dispose();
  }

  bool _read(ScrollMetrics metrics) {
    _cut.value = (
      start: metrics.extentBefore > .5,
      end: metrics.extentAfter > .5,
    );
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (notification) => _read(notification.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (notification) => _read(notification.metrics),
          child: _CutScope(
            notifier: _cut,
            child: Stack(
              children: [
                widget.child,
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  // Above the line of the bar.
                  bottom: context.minimalTheme.hairline,
                  child: _Fade(fill: widget.fill, isStart: true),
                ),
              ],
            ),
          ),
        ),
      );
}

class _Fade extends StatelessWidget {
  const _Fade({required this.fill, required this.isStart});

  final Color fill;
  final bool isStart;

  @override
  Widget build(BuildContext context) {
    final cut = _CutScope.of(context);
    final clear = fill.withValues(alpha: 0);
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: (isStart ? cut.start : cut.end) ? 1 : 0,
        duration: MinimalMotion.of(context).fast,
        child: SizedBox(
          width: MinimalEdgeFade.extent,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: isStart ? [fill, clear] : [clear, fill],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// What stands after the last tab, in the middle of the bar's height.
class _Trailing extends StatelessWidget {
  const _Trailing({
    required this.height,
    required this.fill,
    required this.child,
  });

  final double height;
  final Color fill;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: -MinimalEdgeFade.extent,
          top: 0,
          bottom: context.minimalTheme.hairline,
          child: _Fade(fill: fill, isStart: false),
        ),
        if (child case final child?)
          Center(
            widthFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: MinimalSpacing.s4,
              ),
              child: child,
            ),
          )
        else
          const SizedBox.shrink(),
      ],
    ),
  );
}

// A tab: its name, with a grip before it and a close button after it where the
// mouse is. Neither takes room as it comes.
class _Tab extends StatelessWidget {
  const _Tab({
    required this.panel,
    required this.details,
    required this.style,
    required this.page,
  });

  final RawDockPanel panel;
  final RawDockTabDetails details;
  final MinimalStyle? style;
  final Color page;

  static const double _grip = 16;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final states = details.states;
    final isSelected = states.contains(WidgetState.selected);
    final isOver =
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed) ||
        states.ring;
    final so = RawStyleOf([style, t.components.dockView], states);
    final isRow = details.axis == Axis.horizontal;
    final ink =
        so.foregroundColor ??
        (isSelected || isOver || details.isFeedback
            ? t.foreground
            : t.mutedForeground);
    final height = _heightOf(context, [style, t.components.dockView]);
    final face = SizedBox(
      height: height,
      child: ListenableBuilder(
        listenable: RendererBinding.instance.mouseTracker,
        builder: (context, _) {
          // A finger hovers over nothing: the tab that is shown has them then.
          final hasMouse =
              RendererBinding.instance.mouseTracker.mouseIsConnected;
          final isShown = isOver || !hasMouse && isSelected;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Appears(
                isShown: details.canMove && isShown || details.isFeedback,
                child: SizedBox(
                  width: _grip,
                  child: MinimalGlyph(
                    RawGlyph.dragHandle,
                    size: 12,
                    color: t.mutedForeground,
                  ),
                ),
              ),
              Flexible(
                child: Padding(
                  padding:
                      so.paddingIn(context) ??
                      const EdgeInsetsDirectional.only(end: MinimalSpacing.s8),
                  child: _name(context, so, ink),
                ),
              ),
              if (details.canClose)
                _Appears(
                  isShown: isShown || isSelected || details.isFeedback,
                  child: _close(context),
                )
              else
                const SizedBox(width: MinimalSpacing.s8),
            ],
          );
        },
      ),
    );
    if (details.isFeedback) {
      return DecoratedBox(
        decoration: minimalFrame(
          t.shapes.small,
          fill: so.backgroundColor ?? t.card,
          side: minimalLineSide(t.borderStrong, t.borderWidth),
          shadows: so.lift(t, null) ?? t.shadowMd,
        ),
        child: face,
      );
    }
    final line = BorderSide(color: t.border, width: t.hairline);
    return MouseRegion(
      cursor:
          so.mouseCursor ??
          (details.canMove
              ? SystemMouseCursors.grab
              : SystemMouseCursors.basic),
      child: DecoratedBox(
        decoration: BoxDecoration(
          // Over the line of the bar, as the page that it belongs to.
          color: so.backgroundColor ?? (isSelected ? page : null),
          border: isRow
              ? BorderDirectional(end: line)
              : BorderDirectional(bottom: line),
        ),
        child: DecoratedBox(
          decoration: minimalStateLayer(t, const RoundedRectangleBorder(), {
            for (final state in states)
              if (!isSelected || state == WidgetState.focused) state,
          }, inside: true),
          child: Opacity(
            // Its place, while it goes along with the pointer.
            opacity: states.contains(WidgetState.dragged) ? 0.4 : 1,
            child: RotatedBox(quarterTurns: isRow ? 0 : 1, child: face),
          ),
        ),
      ),
    );
  }

  Widget _name(BuildContext context, RawStyleOf so, Color ink) {
    final t = context.minimalTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (panel.icon case final icon?) ...[
          // Upright, also where the name runs down.
          RotatedBox(
            quarterTurns: details.axis == Axis.horizontal ? 0 : -1,
            child: minimalGlyph(
              icon,
              size: MediaQuery.textScalerOf(context)
                  .scale(so.iconSize ?? MinimalIconSize.i16),
              color: so.iconColor ?? ink,
            ),
          ),
          const SizedBox(width: MinimalSpacing.s8),
        ],
        Flexible(
          child: minimalCapLabel(
            Text(
              panel.label,
              style: so.text(t.bodySmall.medium, ink),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  Widget _close(BuildContext context) {
    final t = context.minimalTheme;
    // Larger for a finger.
    final side = minimalTapTargetHeight(context) > 24 ? 36.0 : 24.0;
    return details.buildClose(
      (context, states, _) => MouseRegion(
        cursor: SystemMouseCursors.basic,
        child: SizedBox.square(
          dimension: side,
          child: Center(
            child: DecoratedBox(
              decoration: minimalStateLayer(t, t.shapes.mark, states),
              child: SizedBox.square(
                dimension: 20,
                child: Center(
                  child: MinimalGlyph(
                    RawGlyph.close,
                    size: 14,
                    color: states.contains(WidgetState.hovered)
                        ? t.foreground
                        : t.mutedForeground,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Something that comes and goes in its place. While it is away it takes no press.
class _Appears extends StatelessWidget {
  const _Appears({required this.isShown, required this.child});

  final bool isShown;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !isShown,
    child: AnimatedOpacity(
      opacity: isShown ? 1 : 0,
      duration: MinimalMotion.of(context).fast,
      curve: MinimalMotion.of(context).curve,
      child: child,
    ),
  );
}
