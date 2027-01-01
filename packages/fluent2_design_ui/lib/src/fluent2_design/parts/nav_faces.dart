/// How a tab of a [Fluent2NavigationBar] and an item of a
/// [Fluent2NavigationDrawer] look.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';
import '../components/nav_bar.dart';
import '../components/nav_pane.dart';
import '../components/pressable/pressable.dart';
import '../styled.dart';
import '../theme.dart';
import 'cap_label.dart';
import 'chosen.dart';
import 'windows.dart';
import '../components/icon/icon.dart';
import 'words.dart';
import '../parts/subtle.dart';

/// A tab of the tab bar on a phone.
class Fluent2TabSurface extends StatelessWidget {
  /// A tab with [icon] and [label].
  const Fluent2TabSurface({
    this.content,
    super.key,
    required this.icon,
    this.selectedIcon,
    required this.label,
    required this.selected,
    required this.scale,
    required this.states,
  });

  /// The icon.
  final Widget icon;

  /// The icon while selected; when null, [icon] is drawn filled.
  final Widget? selectedIcon;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? content;

  /// Whether it is the current destination.
  final bool selected;

  /// The text scale of all labels.
  final double scale;

  /// The current states.
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final press = states.press;
    final ink = selected
        ? t.colors.compoundBrandForeground1
        : press.pick(
            t.colors.neutralForeground3,
            t.colors.neutralForeground3Hover,
            t.colors.neutralForeground3Pressed,
          );
    return fluent2EasedColors([ink], (context, inks) {
      final [ink] = inks;
      return Stack(
        children: [
          if (selected)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: Fluent2ChromeMetrics.tabMarkWidth,
                  height: Fluent2ChromeMetrics.tabMarkHeight,
                  decoration: BoxDecoration(
                    color: t.colors.compoundBrandForeground1,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(Fluent2Radius.circular),
                    ),
                  ),
                ),
              ),
            ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: Fluent2ChromeMetrics.tabGap,
              children: [
                fluent2IconSlot(
                  (selected ? selectedIcon : null) ?? icon,
                  size: Fluent2ChromeMetrics.tabGlyph,
                  color: ink,
                  active: selected,
                ),
                // Whole, at the bar's shared scale; a hair over its
                // room (a font's rounding) is drawn smaller, not cut.
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Fluent2ChromeMetrics.tabLabelSide,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: fluent2Text(
                      content ?? Text(label),
                      maxLines: 1,
                      softWrap: false,
                      textAlign: TextAlign.center,
                      textScaler: TextScaler.linear(scale),
                      style: (selected ? t.caption1Strong : t.caption1).c(ink),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Widget>('content', content, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('icon', icon))
      ..add(fluent2WidgetProperty('selectedIcon', selectedIcon))
      ..add(StringProperty('label', label))
      ..add(DiagnosticsProperty<bool>('selected', selected))
      ..add(DoubleProperty('scale', scale))
      ..add(IterableProperty<WidgetState>('states', states));
  }
}

/// An item of the navigation pane, or with [collapsed] of the rail.
class Fluent2PaneItemSurface extends StatelessWidget {
  /// An item with [icon] and [label].
  const Fluent2PaneItemSurface({
    this.content,
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.states,
    this.selectedIcon,
    this.collapsed = false,
    this.trailing,
  });

  /// The icon.
  final Widget icon;

  /// The icon while selected; when null, [icon] is drawn filled.
  final Widget? selectedIcon;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? content;

  /// Whether it is the current destination.
  final bool selected;

  /// The current states.
  final Set<WidgetState> states;

  /// Whether it shows only its icon.
  final bool collapsed;

  /// Shown at the end, such as a count.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    if (fluent2OnWindows(t)) return _windows(context, t);
    final press = states.press;
    final fill = selected
        ? press.pick(
            fluent2SubtleStep(t, t.colors.subtleBackgroundSelected),
            // Fluent's own order: lighter under the pointer,
            // deeper under a press.
            fluent2SubtleStep(t, t.colors.subtleBackgroundHover),
            fluent2SubtleStep(t, t.colors.subtleBackgroundPressed),
          )
        : press.pick(
            t.colors.subtleBackground,
            fluent2SubtleStep(t, t.colors.subtleBackgroundHover),
            fluent2SubtleStep(t, t.colors.subtleBackgroundPressed),
          );
    // Disabled, the glyph and the words take the disabled ink.
    final off = press == Fluent2Press.disabled;
    final ink = off
        ? t.colors.neutralForegroundDisabled
        : selected
        ? fluent2RowInk(t.colors, press, chosen: true)
        : press.pick(
            t.colors.neutralForeground2,
            t.colors.neutralForeground2Hover,
            t.colors.neutralForeground2Pressed,
          );
    return fluent2EasedColors(
      [
        fill,
        ink,
        selected && !off ? t.colors.neutralForeground2BrandSelected : ink,
      ],
      (context, inks) {
        final [fill, ink, glyphInk] = inks;
        final glyph = fluent2IconSlot(
          (selected ? selectedIcon : null) ?? icon,
          size: Fluent2IconSize.i20,
          color: glyphInk,
          active:
              selected ||
              press == Fluent2Press.hover ||
              press == Fluent2Press.pressed,
        );
        return Container(
          height: Fluent2ChromeMetrics.paneItem,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(t.radiusMedium),
          ),
          // The glyph and the words stand in the item's middle (a stack
          // leaves a loose child at its top).
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              if (selected)
                PositionedDirectional(
                  start: 0,
                  top:
                      (Fluent2ChromeMetrics.paneItem -
                          Fluent2ChromeMetrics.paneIndicatorHeight) /
                      2,
                  child: Container(
                    width: Fluent2ChromeMetrics.paneIndicatorWidth,
                    height: Fluent2ChromeMetrics.paneIndicatorHeight,
                    decoration: BoxDecoration(
                      color: t.colors.compoundBrandForeground1,
                      borderRadius: BorderRadius.circular(
                        Fluent2Radius.circular,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: collapsed ? 0 : Fluent2ChromeMetrics.paneItemStart,
                  end: collapsed ? 0 : Fluent2ChromeMetrics.paneItemEnd,
                ),
                child: collapsed
                    ? Center(child: glyph)
                    : Row(
                        spacing: Fluent2ChromeMetrics.paneItemGap,
                        children: [
                          glyph,
                          // A destination's name stays whole: one
                          // longer than the pane is drawn smaller,
                          // never cut.
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: fluent2CapCentred(
                                fluent2Text(
                                  content ?? Text(label),
                                  maxLines: 1,
                                  softWrap: false,
                                  style: (selected ? t.body1Strong : t.body1).c(
                                    ink,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          ?trailing,
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// The item as Windows 11 draws it.
  Widget _windows(BuildContext context, Fluent2ThemeData t) {
    final w = Fluent2WinColors.of(t);
    final press = states.press;
    final off = press == Fluent2Press.disabled;
    final transparent = w.subtleFillColorTransparent;
    final fill = selected
        ? press.pick(
            w.subtleFillColorSecondary,
            w.subtleFillColorTertiary,
            w.subtleFillColorSecondary,
            transparent,
          )
        : press.pick(
            transparent,
            w.subtleFillColorSecondary,
            w.subtleFillColorTertiary,
            transparent,
          );
    final ink = off
        ? w.textFillColorDisabled
        : press == Fluent2Press.pressed
        ? w.textFillColorSecondary
        : w.textFillColorPrimary;
    return fluent2EasedColors([fill, ink], (context, inks) {
      final [fill, ink] = inks;
      final glyph = fluent2IconSlot(
        (selected ? selectedIcon : null) ?? icon,
        size: Fluent2IconSize.i20,
        color: ink,
        active: selected,
      );
      const room =
          (Fluent2ChromeMetrics.paneItem - Fluent2WinMetrics.paneItem) / 2;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: room),
        child: Container(
          height: Fluent2WinMetrics.paneItem,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(t.radiusMedium),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: AlignmentDirectional.centerStart,
            children: [
              if (selected)
                PositionedDirectional(
                  start: 0,
                  top:
                      (Fluent2WinMetrics.paneItem -
                          Fluent2WinMetrics.paneIndicator.height) /
                      2,
                  child: _WinPaneIndicator(
                    color: off
                        ? w.accentFillColorDisabled
                        : Fluent2WinAccent.of(t).fill,
                  ),
                ),
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: collapsed ? 0 : Fluent2ChromeMetrics.paneItemStart,
                  end: collapsed ? 0 : Fluent2ChromeMetrics.paneItemEnd,
                ),
                child: collapsed
                    ? Center(child: glyph)
                    : Row(
                        spacing: Fluent2ChromeMetrics.paneItemGap,
                        children: [
                          glyph,
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: fluent2CapCentred(
                                fluent2Text(
                                  content ?? Text(label),
                                  maxLines: 1,
                                  softWrap: false,
                                  style: t.body1.c(ink),
                                ),
                              ),
                            ),
                          ),
                          ?trailing,
                        ],
                      ),
              ),
            ],
          ),
        ),
      );
    });
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Widget>('content', content, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('icon', icon))
      ..add(fluent2WidgetProperty('selectedIcon', selectedIcon))
      ..add(StringProperty('label', label))
      ..add(DiagnosticsProperty<bool>('selected', selected))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(DiagnosticsProperty<bool>('collapsed', collapsed));
  }
}

/// Remembers where the mark on the selected item was, so that on Windows it
/// slides to the next one.
class Fluent2PaneTrack extends StatefulWidget {
  /// Remembers the mark in [child].
  const Fluent2PaneTrack({super.key, required this.child});

  /// The items.
  final Widget child;

  @override
  State<Fluent2PaneTrack> createState() => _PaneTrackState();
}

class _PaneTrackState extends State<Fluent2PaneTrack> {
  /// Where the mark was.
  Rect? last;

  @override
  Widget build(BuildContext context) =>
      _PaneTrackScope(state: this, child: widget.child);
}

class _PaneTrackScope extends InheritedWidget {
  const _PaneTrackScope({required this.state, required super.child});

  final _PaneTrackState state;

  @override
  bool updateShouldNotify(_PaneTrackScope oldWidget) => false;
}

/// The mark on the selected item on Windows, which slides from the last item to
/// this one.
class _WinPaneIndicator extends StatefulWidget {
  const _WinPaneIndicator({required this.color});

  final Color color;

  @override
  State<_WinPaneIndicator> createState() => _WinPaneIndicatorState();
}

class _WinPaneIndicatorState extends State<_WinPaneIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: Fluent2WinMetrics.paneSelection,
  );

  /// The distance from the last mark to this one.
  double _from = 0;

  /// Whether it is hidden until it knows where to start.
  bool _waiting = false;

  _PaneTrackState? _track;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final first = _track == null;
    _track = context.getInheritedWidgetOfExactType<_PaneTrackScope>()?.state;
    if (first) _waiting = _track?.last != null && Fluent2Motion.on(context);
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  Rect? _mine() {
    final box = context.findRenderObject() as RenderBox?;
    final ground = _track?.context.findRenderObject() as RenderBox?;
    if (box == null || ground == null || !box.attached || !box.hasSize) {
      return null;
    }
    return box.localToGlobal(Offset.zero, ancestor: ground) & box.size;
  }

  void _begin() {
    if (!mounted) return;
    final was = _track?.last;
    final mine = _mine();
    if (mine != null) _track?.last = mine;
    final from = was == null || mine == null ? 0.0 : was.top - mine.top;
    setState(() {
      _waiting = false;
      _from = from;
    });
    if (from.abs() >= 1 && Fluent2Motion.on(context)) _run.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _waiting) return;
      final mine = _mine();
      if (mine != null) _track?.last = mine;
    });
    const size = Fluent2WinMetrics.paneIndicator;
    return AnimatedBuilder(
      animation: _run,
      builder: (context, _) {
        var top = 0.0;
        var bottom = size.height;
        if (_run.isAnimating) {
          const split = 1 / 3;
          final t = _run.value;
          final fromTop = _from;
          final fromBottom = _from + size.height;
          // The old one above: the bottom edge leads; below: the top.
          final down = _from < 0;
          if (t < split) {
            final s = Fluent2WinMetrics.paneStretch.transform(t / split);
            if (down) {
              top = fromTop;
              bottom = lerpDouble(fromBottom, size.height, s)!;
            } else {
              bottom = fromBottom;
              top = lerpDouble(fromTop, 0, s)!;
            }
          } else {
            final s = Fluent2WinMetrics.paneContract.transform(
              (t - split) / (1 - split),
            );
            if (down) {
              top = lerpDouble(fromTop, 0, s)!;
            } else {
              bottom = lerpDouble(fromBottom, size.height, s)!;
            }
          }
        }
        return CustomPaint(
          size: size,
          painter: _WinPill(
            color: _waiting ? const Color(0x00000000) : widget.color,
            top: top,
            bottom: bottom,
          ),
        );
      },
    );
  }
}

class _WinPill extends CustomPainter {
  const _WinPill({
    required this.color,
    required this.top,
    required this.bottom,
  });

  final Color color;
  final double top;
  final double bottom;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    canvas.drawRRect(
      RRect.fromLTRBR(
        0,
        top,
        size.width,
        bottom,
        const Radius.circular(Fluent2WinMetrics.paneIndicatorCorner),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_WinPill old) =>
      old.color != color || old.top != top || old.bottom != bottom;
}
