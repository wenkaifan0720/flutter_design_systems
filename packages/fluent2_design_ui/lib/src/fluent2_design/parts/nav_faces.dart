/// The surfaces of Fluent 2's navigation destinations, each drawn for a press's
/// states: the phone tab bar's tab and the nav pane's item (its glyph alone
/// when folded to a rail). The standalone [Fluent2NavigationBar] and
/// [Fluent2NavigationDrawer] and the app shell draw their destinations with
/// them, so the three look alike. Not exported.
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
import 'well.dart';
import 'windows.dart';
import '../components/icon/icon.dart';
import 'words.dart';

/// A phone tab bar's tab in [states]: its [icon] over its [label] at the
/// bar's shared [scale], the brand's mark along the top while [selected].
typedef Fluent2TabSurface = Fluent2TabFace;

/// The same as [Fluent2TabSurface], under its old name.
@Deprecated(
  'Use Fluent2TabSurface. This was deprecated in fluent2_design_ui 4.1.0.',
)
class Fluent2TabFace extends StatelessWidget {
  /// The tab showing [icon] over [label].
  const Fluent2TabFace({
    this.content,
    super.key,
    required this.icon,
    this.selectedIcon,
    required this.label,
    required this.selected,
    required this.scale,
    required this.states,
  });

  /// Its glyph.
  final Widget icon;

  /// Its glyph while [selected]; the filled [icon] when null.
  final Widget? selectedIcon;

  /// Its name.
  final String label;

  /// Drawn in place of [label] (an app's own widget); [label] still names
  /// it.
  final Widget? content;

  /// Whether it is the current one.
  final bool selected;

  /// The text scale the bar's labels share.
  final double scale;

  /// The press's states.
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

/// A nav pane's item in [states]: 40 tall, its glyph 20 and 16 before its
/// [label], a subtle fill under the pointer and while [selected], the
/// selection indicator at its start; [collapsed], the glyph alone.
typedef Fluent2PaneItemSurface = Fluent2PaneItemFace;

/// The same as [Fluent2PaneItemSurface], under its old name.
@Deprecated(
  'Use Fluent2PaneItemSurface. This was deprecated in fluent2_design_ui 4.1.0.',
)
class Fluent2PaneItemFace extends StatelessWidget {
  /// The item showing [icon] and [label].
  const Fluent2PaneItemFace({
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

  /// The glyph.
  final Widget icon;

  /// The glyph while selected; null wears [icon]'s filled twin.
  final Widget? selectedIcon;

  /// The text.
  final String label;

  /// Drawn in place of [label] (an app's own widget); [label] still names
  /// it.
  final Widget? content;

  /// Whether it is the current destination.
  final bool selected;

  /// The press's states.
  final Set<WidgetState> states;

  /// Whether the pane is a rail, the item its glyph alone.
  final bool collapsed;

  /// What stands at the item's end (a count).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    if (fluent2OnWindows(t)) return _windows(context, t);
    final press = states.press;
    final fill = selected
        ? press.pick(
            fluent2Step(t, t.colors.subtleBackgroundSelected),
            fluent2Step(t, t.colors.subtleBackgroundHover),
            fluent2Step(t, t.colors.subtleBackgroundPressed),
          )
        : press.pick(
            t.colors.subtleBackground,
            fluent2Step(t, t.colors.subtleBackgroundHover),
            fluent2Step(t, t.colors.subtleBackgroundPressed),
          );
    // Disabled, the glyph and the words take the disabled ink.
    final off = press == Fluent2Press.disabled;
    final ink = off
        ? t.colors.neutralForegroundDisabled
        : selected
        ? t.colors.neutralForeground1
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

  /// NavigationViewItem: 36 tall in a 40 row, the subtle fills under the
  /// pointer and while [selected] (`NavigationViewItemBackground*`), the
  /// words in the first text colour (the second pressed) and regular weight, and
  /// the accent indicator (3 by 16, its corner 2) at its start, sliding
  /// from the item chosen before ([Fluent2PaneTrack]).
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

/// Where a pane's selection indicator stood last, so on Windows the next
/// one slides from there (NavigationView's selection moving between items).
/// Plumbing of the nav pane and the shell's pane and rail.
class Fluent2PaneTrack extends StatefulWidget {
  /// A track round the pane's items in [child].
  const Fluent2PaneTrack({super.key, required this.child});

  /// The pane's column.
  final Widget child;

  @override
  State<Fluent2PaneTrack> createState() => _PaneTrackState();
}

class _PaneTrackState extends State<Fluent2PaneTrack> {
  /// The chosen item's indicator in the track's box, at its last layout.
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

/// The Windows selection indicator: 3 by 16 in [color], its corner 2. Shown
/// on a newly chosen item, it runs from where the last one stood
/// (`PlayIndicatorAnimations`, 600 ms): its leading edge reaches the new
/// item in the first third (0.9,0.1,1,0.2), its trailing edge follows in
/// the rest (0.1,0.9,0.2,1). At once under Reduce Motion.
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

  /// The last indicator's top from this one's, while it runs.
  double _from = 0;

  /// Hidden for the frame before it knows where to run from.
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
