import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../knobs.dart' show civicSpringOf;
import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../parts/underline.dart';
import '../../theme.dart';

/// One tab of a [CivicTabBar]: its [label], most often a [Text], with an
/// [icon] before it.
@immutable
class CivicTab {
  /// A tab saying [label].
  const CivicTab({required this.label, this.icon, this.semanticLabel});

  /// Its name. A [Text] is set in the tab's lettering: in bold once chosen,
  /// underlined as a link while not; any other widget is laid out under the
  /// same style.
  final Widget label;

  /// A glyph before [label]: any widget.
  final Widget? icon;

  /// What a screen reader calls the tab; null: [label]'s words.
  final String? semanticLabel;

  @override
  bool operator ==(Object other) =>
      other is CivicTab &&
      other.label == label &&
      other.icon == icon &&
      other.semanticLabel == semanticLabel;

  @override
  int get hashCode => Object.hash(label, icon, semanticLabel);
}

/// A row of tabs with an underline beneath each unselected label and a solid
/// bar beneath the selected tab. When the row scrolls, chevrons show which
/// ends have more tabs. The chevrons follow the reading direction.
///
/// The arrow keys select a tab. Home and End select the first and last tabs.
/// Each tab announces its position to screen readers.
///
/// Reads [CivicStyle]'s foreground (a tab's name, by state: selected,
/// focused) and textStyle (the names): its `style:`, then
/// [CivicThemeData.tabStyle]; boxed ([CivicThemeData.tabForm]), its fill,
/// side and corners (or shape) too. The selected tab's edges and the focus
/// plate are the look's.
///
/// ```dart
/// CivicTabBar(
///   tabs: const [
///     CivicTab(label: Text('Details')),
///     CivicTab(label: Text('Documents')),
///     CivicTab(label: Text('History')),
///   ],
///   selectedIndex: tab,
///   onTap: (i) => setState(() => tab = i),
/// )
/// ```
class CivicTabBar extends StatefulWidget {
  /// A tab bar.
  const CivicTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTap,
    this.style,
  });

  /// The tabs.
  final List<CivicTab> tabs;

  /// The current tab.
  final int selectedIndex;

  /// Called with a tab's index when it is chosen (pressed, or reached with
  /// the arrow keys); null disables the bar.
  final ValueChanged<int>? onTap;

  /// Overrides for the tabs' look.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `shadows`.
  final CivicStyle? style;

  @override
  State<CivicTabBar> createState() => _CivicTabBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('tabs', tabs.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicTabBarState extends State<CivicTabBar>
    with TickerProviderStateMixin {
  late RawTabController _controller = _make();

  RawTabController _make() => RawTabController(
    motion: RawMotion.spring(
      dampingRatio: civicSpringOf(context.civicTheme.motion.state).dampingRatio,
      stiffness: civicSpringOf(context.civicTheme.motion.state).stiffness,
    ),
    length: widget.tabs.length,
    initialIndex: widget.tabs.isEmpty
        ? 0
        : widget.selectedIndex.clamp(0, widget.tabs.length - 1),
    vsync: this,
  )..addListener(_chosen);

  // The bar chose a tab (a press, or the arrows reaching it): the caller's
  // to keep.
  void _chosen() {
    final i = _controller.index;
    if (i != widget.selectedIndex) widget.onTap?.call(i);
  }

  @override
  void didUpdateWidget(CivicTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabs.length != widget.tabs.length) {
      _controller
        ..removeListener(_chosen)
        ..dispose();
      _controller = _make();
    } else if (widget.selectedIndex != _controller.index &&
        widget.selectedIndex >= 0 &&
        widget.selectedIndex < widget.tabs.length) {
      _controller.animateTo(widget.selectedIndex);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_chosen)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final room = MediaQuery.textScalerOf(context).scale(18).clamp(18.0, 28.0);
    final padding = CivicSpacing.s16 + t.density.paddingDelta;
    // Spend the space between names before introducing a scroll arrow: a
    // strip whose plain names fit with no less than [CivicSpacing.s8] beside
    // each shares out the width, else every tab keeps its padding.
    double paddingFor(double available) {
      final tabs = widget.tabs;
      if (tabs.isEmpty) return padding;
      final style = RawStyleOf([widget.style, t.tabStyle], const {});
      if (civicAsksSize(style) ||
          style.padding(Directionality.of(context)) != null) {
        return padding;
      }
      final words = context.civicText.body.merge(style.textStyle);
      var width = CivicSpacing.s4 * (tabs.length - 1);
      for (final tab in tabs) {
        final label = tab.label;
        if (tab.icon != null ||
            label is! Text ||
            label.data == null ||
            label.style != null ||
            label.textScaler != null) {
          return padding;
        }
        width += _boldWidth(context, label.data!, words);
      }
      final spare = (available - width) / (2 * tabs.length);
      return spare >= CivicSpacing.s8 && spare < padding ? spare : padding;
    }

    return LayoutBuilder(
      builder: (context, constraints) => _strip(
        context,
        room: room,
        horizontalPadding: constraints.hasBoundedWidth
            ? paddingFor(constraints.maxWidth)
            : padding,
      ),
    );
  }

  Widget _strip(
    BuildContext context, {
    required double room,
    required double horizontalPadding,
  }) {
    final t = context.civicTheme;
    final enabled = widget.onTap != null;
    final boxed = t.tabForm == CivicTabForm.boxed;
    return DecoratedBox(
      // Boxed tabs stand on no strip: each box is its own edge.
      decoration: BoxDecoration(
        border: boxed ? null : Border(bottom: BorderSide(color: t.rule)),
      ),
      child: _EdgeCue(
        room: room,
        child: RawTabBar(
          controller: _controller,
          isScrollable: true,
          scrollInsets: EdgeInsets.symmetric(horizontal: room),
          tabs: [
            for (final tab in widget.tabs)
              RawTab(
                label: tab.semanticLabel ?? civicTextOf(tab.label) ?? '',
                labelWidget: tab.label,
                icon: tab.icon,
                enabled: enabled,
              ),
          ],
          tabBuilder: (context, tab, details) => Padding(
            padding: EdgeInsetsDirectional.only(
              end: details.index < details.count - 1 ? CivicSpacing.s4 : 0,
            ),
            child: _Tab(
              label: tab.labelWidget ?? Text(tab.label),
              icon: tab.icon,
              states: details.states,
              selection: details.selection,
              horizontalPadding: horizontalPadding,
              style: widget.style,
            ),
          ),
        ),
      ),
    );
  }
}

// Give the scroll hints their own space so they never cover a tab.
class _EdgeCue extends StatefulWidget {
  const _EdgeCue({required this.room, required this.child});

  final double room;
  final Widget child;

  @override
  State<_EdgeCue> createState() => _EdgeCueState();
}

class _EdgeCueState extends State<_EdgeCue> {
  bool _rooms = false;
  bool _before = false;
  bool _after = false;

  bool _metrics(ScrollMetrics metrics) {
    if (metrics.axis != Axis.horizontal || !metrics.hasContentDimensions) {
      return false;
    }
    final rooms = metrics.maxScrollExtent - metrics.minScrollExtent > 0.5;
    final before = rooms && metrics.extentBefore > 0.5;
    final after = rooms && metrics.extentAfter > 0.5;
    if (rooms != _rooms || before != _before || after != _after) {
      setState(() {
        _rooms = rooms;
        _before = before;
        _after = after;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final room = widget.room;
    Widget chevron(bool start, bool on) => PositionedDirectional(
      key: ValueKey<String>(start ? 'civic-tabs-before' : 'civic-tabs-after'),
      start: start ? 0 : null,
      end: start ? null : 0,
      top: 0,
      bottom: 0,
      width: room,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Center(
            child: CivicGlyph(
              // Pointing on: toward the start or the end, as read.
              start ? RawGlyph.chevronStart : RawGlyph.chevronEnd,
              size: room,
              color: on
                  ? t.textPrimary
                  : t.textPrimary.withValues(alpha: t.textPrimary.a * 0.3),
            ),
          ),
        ),
      ),
    );
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _metrics(n.metrics),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) => _metrics(n.metrics),
        child: Stack(
          children: [
            widget.child,
            if (_rooms) ...[chevron(true, _before), chevron(false, _after)],
          ],
        ),
      ),
    );
  }
}

// A tab's face: its words, the bar under the chosen one ([selection] of the
// way there) and the focus plate.
class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.icon,
    required this.states,
    required this.selection,
    required this.horizontalPadding,
    required this.style,
  });

  final Widget label;
  final Widget? icon;
  final Set<WidgetState> states;
  final double selection;
  final double horizontalPadding;
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final selected = states.contains(WidgetState.selected);
    final so = RawStyleOf([style, t.tabStyle], states);
    final base = text.body.merge(so.textStyle);
    final name = _named(
      Directionality(
        textDirection: RawTabBar.labelDirectionOf(context, civicTextOf(label)),
        child: civicText(
          label,
          null,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      icon,
      so.iconSize,
    );
    final boxed = t.tabForm == CivicTabForm.boxed;
    // An app's outline for an underlined tab's face (its hover and focus).
    final outline = !boxed && civicGivesOutline(so)
        ? civicShape(t, so, RawCorner.none)
        : null;
    final least = t.controlHeight + 4;
    final face = CivicSpringValue(
      value: states.contains(WidgetState.focused) ? 1 : 0,
      role: CivicMotionRole.focus,
      effects: true,
      builder: (context, focus, _) {
        final rest =
            so.foregroundColor ??
            (boxed
                ? Color.lerp(t.action, t.onAction, selection)!
                : selected
                ? t.textPrimary
                : t.action);
        final ink = Color.lerp(rest, t.onFocus, focus)!;
        return CustomPaint(
          painter: CivicSurfacePainter(
            fill: civicPointerFill(
              t.focus.withValues(alpha: 0),
              t.action,
              states,
            ),
            edgeColor: t.onFocus,
            edgeHeight: 0,
            press: 0,
            focus: focus,
            focusColor: t.focus,
            barColor: t.focusBar,
            side: boxed ? null : (civicSignalSide(t, so) ?? so.side),
            shape: outline,
            textDirection: Directionality.of(context),
          ),
          foregroundPainter: boxed
              ? null
              : _Under(amount: selection * (1 - focus), color: t.action),
          child: ConstrainedBox(
            constraints: civicAsksSize(so)
                ? civicAskedBox(so, own: Size(0, least))
                : BoxConstraints(minHeight: least),
            child: Padding(
              padding:
                  so.padding(Directionality.of(context)) ??
                  EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: CivicSpacing.s12 + t.density.heightDelta / 2,
                  ).clamp(EdgeInsets.zero, EdgeInsetsGeometry.infinity),
              // The label's bold room, chosen or not: a tab keeps its width
              // as it is chosen (ui_core's strip does not lay the tabs out
              // again as one is), and the tabs beside it stand still.
              child: _BoldRoom(
                words: icon == null ? civicTextOf(label) : null,
                name: name,
                style: base,
                // Across the room, at the tab's top as before: a label's
                // underline never lifts or drops it as the choice moves.
                child: Align(
                  alignment: Alignment.topCenter,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: CivicUnderlined(
                    style: base.copyWith(
                      color: ink,
                      // Boxed: every name in bold, a sign's panel, and no
                      // link line (the box says it is a control).
                      fontWeight: selected || boxed
                          ? FontWeight.w700
                          : FontWeight.w400,
                      decoration: selected || boxed
                          ? TextDecoration.none
                          : TextDecoration.underline,
                      // The theme's link line: its style, its weight beside
                      // Civic's own and, when it shows only under a pointer,
                      // under a hovered tab alone.
                      decorationColor: t.underline.colorAt(
                        ink.withValues(alpha: ink.a * (1 - focus)),
                        states.contains(WidgetState.hovered) ? 1 : 0,
                      ),
                      decorationStyle: t.underline.style,
                      decorationThickness:
                          t.underline.thickness /
                          const CivicUnderline().thickness,
                    ),
                    child: name,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    if (!boxed) {
      return civicCast(
        so.shadows,
        outline ?? const RoundedRectangleBorder(),
        face,
      );
    }
    // A box: the chosen one filled in the action colour as it is chosen,
    // the others on the page in the action's edge.
    final side =
        civicSignalSide(t, so) ??
        so.side ??
        BorderSide(
          color: Color.lerp(t.border, t.action, selection)!,
          width: CivicMetrics.edge,
        );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color:
            so.backgroundColor ?? Color.lerp(t.background, t.action, selection),
        shape: civicShape(t, so, RawCorner.small, side: side),
        shadows: so.shadows,
      ),
      child: face,
    );
  }
}

// A tab's name, after its glyph when it has one, [size] (an app's) or 20.
Widget _named(Widget label, Widget? icon, double? size) => icon == null
    ? label
    : Row(
        mainAxisSize: MainAxisSize.min,
        spacing: CivicSpacing.s8,
        children: [
          IconTheme.merge(
            data: IconThemeData(size: size ?? 20, applyTextScaling: true),
            child: icon,
          ),
          Flexible(child: label),
        ],
      );

// The room [child] takes in bold, chosen or not: the width [words] stand in
// bold, or, for any other name, a hidden bold copy of [name] beside it.
class _BoldRoom extends StatelessWidget {
  const _BoldRoom({
    required this.words,
    required this.name,
    required this.style,
    required this.child,
  });

  final String? words;
  final Widget name;
  final TextStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final said = words;
    if (said != null) {
      return ConstrainedBox(
        constraints: BoxConstraints(minWidth: _boldWidth(context, said, style)),
        child: child,
      );
    }
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Visibility.maintain(
          visible: false,
          child: DefaultTextStyle.merge(
            style: style.copyWith(fontWeight: FontWeight.w700),
            child: name,
          ),
        ),
        child,
      ],
    );
  }
}

// How wide [label] stands in bold, at the reader's text size.
double _boldWidth(BuildContext context, String label, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(
      text: label,
      style: style.copyWith(fontWeight: FontWeight.w700),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width.ceilToDouble();
}

class _Under extends CustomPainter {
  _Under({required this.amount, required this.color});

  final double amount;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final a = amount.clamp(0.0, 1.0);
    if (a <= 0) return;
    canvas.drawRect(
      Rect.fromLTWH(
        0,
        size.height - CivicMetrics.bar,
        size.width,
        CivicMetrics.bar,
      ),
      Paint()..color = color.withValues(alpha: color.a * a),
    );
  }

  @override
  bool shouldRepaint(_Under old) => old.amount != amount || old.color != color;
}
