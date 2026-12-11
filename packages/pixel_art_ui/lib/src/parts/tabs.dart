import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';

/// One tab of a [PixelTabBar].
///
/// {@category Navigation}
@immutable
class PixelTab {
  /// A tab reading [label].
  const PixelTab({
    required this.label,
    this.enabled = true,
    this.statesController,
  });

  /// Its words: usually a [Text].
  final Widget label;

  /// Whether it can be chosen.
  final bool enabled;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;
}

/// A tab's face in [states]: raised in the tray with a bar of the fill
/// colour under its words when [selected], a dither when hovered or held.
/// For a tab bar of an app's own.
///
/// {@category Navigation}
class PixelTabSurface extends StatelessWidget {
  /// A tab face reading [label].
  const PixelTabSurface({
    super.key,
    required this.label,
    this.states = const {},
    this.selected = false,
    this.style,
  });

  /// Its words.
  final Widget label;

  /// The states it is drawn in.
  final Set<WidgetState> states;

  /// Whether it is the chosen tab.
  final bool selected;

  /// Overrides, over [PixelThemeData.tabStyle], as [PixelTabBar.style]
  /// reads them.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final disabled = states.contains(WidgetState.disabled);
    final hovered = states.contains(WidgetState.hovered);
    final pressed = states.contains(WidgetState.pressed);
    final look = PixelStyleOf(
      [style, theme.tabStyle],
      {...states, if (selected) WidgetState.selected},
    );
    final ink = disabled
        ? c.textFaint
        : look.words(selected ? c.text : c.textMuted);
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: 6, top: 2, right: 6, bottom: 3);
    final bar = look.ramp(c.fill);
    return PixelFocusMark(
      shown: states.contains(WidgetState.focused),
      child: PixelPaint(
        painter: (canvas) {
          final s = PixelShape.box(
            canvas.width,
            canvas.height,
            PixelCorners.small,
          );
          if (selected) {
            final face = c.isDark ? c.key.face : c.surface.light;
            canvas.shape(s, face);
            if (theme.effects.bevels) {
              final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
              canvas
                ..runs(light, c.isDark ? c.key.light : const Color(0xFFFFFFFF))
                ..runs(shade, c.isDark ? c.key.shade : c.well.band);
            }
            canvas
              ..runs(s.outline(), c.well.edge)
              ..rect(3, canvas.height - 3, canvas.width - 6, 1, bar.face);
          } else if (hovered || pressed) {
            canvas.ditherShape(
              s,
              pressed ? c.well.band : c.well.light,
              pressed ? 16 : 8,
            );
          }
          if (disabled) canvas.ditherShape(s, c.well.face, 8);
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            grid.art(room.left),
            grid.art(room.top),
            grid.art(room.right),
            grid.art(room.bottom),
          ),
          child: pixelLabel(
            label,
            style: look.text(theme.textTheme.label),
            color: ink,
            alignment: AlignmentDirectional.center,
          ),
        ),
      ),
    );
  }
}

/// A tab bar: tabs in a sunken tray; the chosen one stands raised in it with
/// a bar of the fill colour under its words. Arrow keys move along the tabs
/// and choose as they go.
///
/// ```dart
/// PixelTabBar(
///   tabs: const [PixelTab(label: Text('Today')), PixelTab(label: Text('Week'))],
///   selectedIndex: tab,
///   onChanged: (i) => setState(() => tab = i),
/// )
/// ```
///
/// {@category Navigation}
class PixelTabBar extends StatelessWidget {
  /// Tabs [tabs], [selectedIndex] chosen.
  const PixelTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The tabs.
  final List<PixelTab> tabs;

  /// The chosen tab.
  final int selectedIndex;

  /// Called with the tab chosen; null turns the bar off.
  final ValueChanged<int>? onChanged;

  /// Whether the tabs share the bar's width.
  final bool expand;

  /// What a screen reader calls the bar.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.tabStyle], for each tab in its states
  /// (chosen is `WidgetState.selected`): the bar under the chosen words
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), the words
  /// (`foregroundColor`, `textStyle`), the room inside (`padding`, 6, 2,
  /// 6, 3 art pixels of its own) and the cursor (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `padding`,
  /// `textStyle`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    final change = onChanged;
    Widget tab(int i) {
      final t = tabs[i];
      final on = change != null && t.enabled;
      return RawTabGroupTab<int>(
        value: i,
        enabled: on,
        statesController: t.statesController,
        mouseCursor: PixelStyleOf(
          [style, theme.tabStyle],
          {if (!on) WidgetState.disabled},
        ).cursor(on ? SystemMouseCursors.click : SystemMouseCursors.basic),
        builder: (context, states, _) => PixelTabSurface(
          label: t.label,
          states: states,
          selected: i == selectedIndex,
          style: style,
        ),
      );
    }

    return RawTabGroup<int>(
      groupValue: selectedIndex,
      onChanged: change == null ? null : (i) => change(i),
      semanticLabel: semanticLabel,
      child: PixelPaint(
        painter: (canvas) =>
            canvas.well(colors: theme.colors, effects: theme.effects),
        child: Padding(
          padding: EdgeInsets.all(grid.art(2)),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            children: [
              for (var i = 0; i < tabs.length; i++) ...[
                if (i > 0) const PixelGapX(1),
                if (expand) Expanded(child: tab(i)) else tab(i),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('selectedIndex', selectedIndex));
  }
}
