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
import 'mobile.dart';
import 'windows.dart';
import '../components/icon/icon.dart';
import '../icons.dart';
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
    this.badge,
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

  /// Shown on the icon. Unlike the rest, a screen reader hears it.
  final Widget? badge;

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
          // A phone's bar has no mark over the tab.
          if (selected && !fluent2OnMobile(t))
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
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    fluent2IconSlot(
                      (selected ? selectedIcon : null) ?? icon,
                      size: Fluent2ChromeMetrics.tabGlyph,
                      color: ink,
                      active: selected,
                    ),
                    if (badge case final badge?)
                      PositionedDirectional(
                        top: -Fluent2Spacing.xs,
                        end: -Fluent2Spacing.xs,
                        child: badge,
                      ),
                  ],
                ),
                // Whole, at the bar's shared scale; a hair over its
                // room (a font's rounding) is drawn smaller, not cut.
                ExcludeSemantics(
                  child: Padding(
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
                        style: Fluent2Mobile.tabLabel(
                          t,
                          selected: selected,
                        ).c(ink),
                      ),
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
    this.depth = 0,
    this.badge,
    this.open,
    this.holdsSelected = false,
    bool? marked,
  }) : marked = marked ?? selected;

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

  /// How many groups it is in.
  final int depth;

  /// Shown at the end, or with [collapsed] on the icon. Unlike the rest, a
  /// screen reader hears it.
  final Widget? badge;

  /// Whether the group that it is is open; null when it is no group.
  final bool? open;

  /// Whether the selected destination is in the group that it is.
  final bool holdsSelected;

  /// Whether the mark of the selected destination is on it.
  final bool marked;

  /// Its content in a row: [glyph], the label in [ink] and [style], and what
  /// stands at the end.
  Widget _row(
    Fluent2ThemeData t, {
    required Widget? glyph,
    required Color ink,
    required TextStyle style,
  }) {
    final onWindows = fluent2OnWindows(t);
    final group = open;
    return Row(
      children: [
        if (glyph != null)
          Padding(
            padding: EdgeInsetsDirectional.only(
              end: onWindows
                  ? Fluent2WinMetrics.paneItemGap
                  : Fluent2ChromeMetrics.paneItemGap,
            ),
            child: glyph,
          ),
        // A destination's name stays whole: one longer than the pane is drawn
        // smaller, never cut.
        Expanded(
          child: ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: fluent2CapCentred(
                fluent2Text(
                  content ?? Text(label),
                  maxLines: 1,
                  softWrap: false,
                  style: style.c(ink),
                ),
              ),
            ),
          ),
        ),
        if (trailing case final trailing?)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: Fluent2ChromeMetrics.paneItemGap,
            ),
            child: trailing,
          ),
        if (badge case final badge?)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: Fluent2ChromeMetrics.paneItemGap,
              end: group == null && onWindows ? Fluent2Spacing.xs : 0,
            ),
            child: badge,
          ),
        if (group != null)
          ExcludeSemantics(
            child: _PaneChevron(open: group, color: ink),
          ),
      ],
    );
  }

  /// [glyph] with the [badge] on it, for [collapsed].
  Widget _sign(Widget glyph) => Stack(
    alignment: Alignment.center,
    children: [
      glyph,
      if (badge case final badge?)
        PositionedDirectional(
          top: Fluent2Spacing.xxs,
          end: Fluent2Spacing.xxs,
          child: badge,
        ),
    ],
  );

  /// The space at the end of the row, which the arrow of a group on Windows
  /// has in its own column.
  double _end(Fluent2ThemeData t) => open != null && fluent2OnWindows(t)
      ? 0
      : Fluent2ChromeMetrics.paneItemEnd;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    if (fluent2OnWindows(t)) return _windows(context, t);
    final chosen = selected || marked;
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
        : chosen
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
        (chosen || holdsSelected) && !off
            ? t.colors.neutralForeground2BrandSelected
            : ink,
      ],
      (context, inks) {
        final [fill, ink, glyphInk] = inks;
        final filled = selected || holdsSelected;
        final glyph = fluent2IconSlot(
          (filled ? selectedIcon : null) ?? icon,
          size: Fluent2IconSize.i20,
          color: glyphInk,
          active:
              filled ||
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
              if (marked)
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
              if (collapsed)
                Positioned.fill(child: _sign(glyph))
              else
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start:
                        Fluent2ChromeMetrics.paneItemStart +
                        depth * Fluent2ChromeMetrics.paneIndent,
                    end: _end(t),
                  ),
                  child: _row(
                    t,
                    // Fluent's web shows no icon in a group.
                    glyph: depth == 0 ? glyph : null,
                    ink: ink,
                    style: chosen ? t.body1Strong : t.body1,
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
      // WinUI draws the selected one with the same icon.
      final glyph = fluent2IconSlot(
        (selected ? selectedIcon : null) ?? icon,
        size: Fluent2IconSize.i20,
        color: ink,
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
              if (marked)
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
              if (collapsed)
                Positioned.fill(child: _sign(glyph))
              else
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start:
                        Fluent2ChromeMetrics.paneItemStart +
                        depth * Fluent2WinMetrics.paneIndent,
                    end: _end(t),
                  ),
                  child: _row(t, glyph: glyph, ink: ink, style: t.body1),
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
      ..add(DiagnosticsProperty<bool>('collapsed', collapsed))
      ..add(IntProperty('depth', depth, defaultValue: 0))
      ..add(DiagnosticsProperty<bool>('open', open, defaultValue: null))
      ..add(
        FlagProperty(
          'holdsSelected',
          value: holdsSelected,
          ifTrue: 'holds the selected one',
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('marked', marked, defaultValue: selected),
      );
  }
}

/// The arrow of a group in the navigation pane.
class _PaneChevron extends StatelessWidget {
  const _PaneChevron({required this.open, required this.color});

  final bool open;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final onWindows = fluent2OnWindows(t);
    // On Windows it points down and turns up; on the web it points to the end
    // of the line and turns down.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final turns = !open
        ? 0.0
        : onWindows
        ? 0.5
        : rtl
        ? -0.25
        : 0.25;
    final arrow = AnimatedRotation(
      turns: turns,
      duration: Fluent2Motion.of(context, t.motion.normal),
      curve: t.motion.easyEase,
      child: Icon(
        onWindows ? Fluent2Icons.chevronDown16 : Fluent2Icons.chevronRight,
        size: onWindows ? Fluent2IconSize.i12 : Fluent2IconSize.i20,
        color: color,
      ),
    );
    return onWindows
        ? SizedBox(
            width: Fluent2WinMetrics.paneChevron,
            child: Center(child: arrow),
          )
        : arrow;
  }
}

/// Remembers where the mark on the selected item was, so that on Windows it
/// slides to the next one.
class Fluent2PaneTrack extends StatefulWidget {
  /// Remembers the mark in [child].
  const Fluent2PaneTrack({super.key, this.mark, required this.child});

  /// What decides where the mark is: when it changes, the mark moves.
  final Object? mark;

  /// The items.
  final Widget child;

  @override
  State<Fluent2PaneTrack> createState() => _PaneTrackState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Object>('mark', mark, defaultValue: null),
    );
  }
}

class _PaneTrackState extends State<Fluent2PaneTrack> {
  /// Where the mark was.
  Rect? last;

  /// The mark that shows.
  _WinPaneIndicatorState? _mark;

  // The items may have scrolled, or a group above the mark opened, since it was
  // drawn: where it is now is where the next one starts.
  @override
  void didUpdateWidget(Fluent2PaneTrack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mark != widget.mark) last = _mark?._mine() ?? last;
  }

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
    _track?._mark = this;
    if (first) _waiting = _track?.last != null && Fluent2Motion.on(context);
  }

  @override
  void dispose() {
    if (_track?._mark == this) _track?._mark = null;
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
