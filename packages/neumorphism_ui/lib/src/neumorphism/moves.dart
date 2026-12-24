// Moving between views and along a sequence, using moulded tabs and inset marks.
import 'package:flutter/foundation.dart';

import 'helpers/icon_slot.dart';

import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show OverflowBoxFit, RenderAbstractViewport;
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import 'controls.dart';
import 'component_themes.dart';
import 'helpers/cap_label.dart';
import 'helpers/cell_bank.dart';
import 'chrome_metrics.dart';
import 'frames.dart';
import 'helpers/part_layout.dart' show neumorphicOwnSize;
import 'localizations.dart';
import 'shapes.dart';
import 'tell.dart' show NeumorphicBadge, NeumorphicLinearProgressIndicator;
import 'theme.dart';
import 'styled.dart';
import 'helpers/reach.dart' show neumorphicAtEnd, NeumorphicTargetOutside;
import 'helpers/panel.dart';
import 'helpers/out_of_use.dart';
import 'helpers/moulded.dart';
import 'helpers/relief.dart';
import 'helpers/slot.dart';
import 'helpers/corners.dart';

/// View tabs with one Tab stop, logical arrow navigation and a pressed selection.
///
/// ```dart
/// NeumorphicTabBar(tabs: const [Text('Today'), Text('Week')], selectedIndex: index, onChanged: select)
/// ```
class NeumorphicTabBar extends StatefulWidget {
  /// Creates a [NeumorphicTabBar].
  const NeumorphicTabBar({
    super.key,
    required this.tabs,
    this.selectedIndex = 0,
    this.onChanged,
    this.semanticLabel,
    this.badges = const {},
    this.style,
  }) : assert(selectedIndex >= 0),
       assert(tabs.length == 0 || selectedIndex < tabs.length);

  /// Tab surfaces and labels, before segmentedButtonStyle.
  ///
  /// Reads only `fill`, `foreground`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The view labels, in display order: a [Text] is drawn in the tab's lettering and read by its text; any other
  /// widget is drawn as given and needs its own semantics.
  final List<Widget> tabs;

  /// The zero-based index of the selected item.
  final int selectedIndex;

  /// Reports a user-requested value change; update the supplied value to reflect it.
  final ValueChanged<int>? onChanged;

  /// The text identifying this item or control.
  final String? semanticLabel;

  /// A count after a tab's name, beside it, by the tab's index: what is new
  /// there, say. The tabs are measured with it, so a badged name never
  /// shortens, and a screen reader hears its label (else its count) after
  /// the tab's name.
  ///
  /// ```dart
  /// NeumorphicTabBar(tabs: const [Text('Details'), Text('Comments')], badges: {1: NeumorphicBadge(2, semanticLabel: '2 unread')}, selectedIndex: tab, onChanged: setTab)
  /// ```
  final Map<int, NeumorphicBadge> badges;
  @override
  State<NeumorphicTabBar> createState() => _NeumorphicTabBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<Widget>('tabs', tabs))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Map<int, NeumorphicBadge>>(
          'badges',
          badges,
          defaultValue: const <int, NeumorphicBadge>{},
        ),
      );
  }
}

class _NeumorphicTabBarState extends State<NeumorphicTabBar>
    with TickerProviderStateMixin {
  // Null with no tabs: the bar is empty.
  late RawTabController? _controller = _make();

  RawTabController? _make() => widget.tabs.isEmpty
      ? null
      : (RawTabController(
          length: widget.tabs.length,
          initialIndex: widget.selectedIndex,
          vsync: this,
        )..addListener(_chosen));

  @override
  void didUpdateWidget(NeumorphicTabBar old) {
    super.didUpdateWidget(old);
    final controller = _controller;
    if (widget.tabs.length != (controller?.length ?? 0)) {
      controller?.removeListener(_chosen);
      _controller = _make();
      // The bar still holds the old one until it rebuilds.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => controller?.dispose(),
      );
    } else if (controller != null && controller.index != widget.selectedIndex) {
      controller.index = widget.selectedIndex;
    }
  }

  @override
  void dispose() {
    _controller
      ?..removeListener(_chosen)
      ..dispose();
    super.dispose();
  }

  // The bar chose a tab (a press, an arrow): the page hears it; a page that keeps its own choice puts the bar back.
  void _chosen() {
    final i = _controller!.index;
    if (i == widget.selectedIndex) return;
    widget.onChanged?.call(i);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = _controller;
      if (mounted &&
          controller != null &&
          controller.index != widget.selectedIndex) {
        controller.index = widget.selectedIndex;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return const SizedBox.shrink();
    final t = NeumorphicTheme.of(context);
    final dir = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final off = widget.onChanged == null;
    final padding = t.density.padding(
      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
    // One weight in both states: a chosen label never reflows or moves.
    TextStyle words(bool selected) => t.textTheme.body.copyWith(
      color: selected ? t.colors.pigmentTextOnTint : t.colors.text,
      fontWeight: FontWeight.w600,
    );
    // A cell's least width, and the width that shows every label whole, which the cells take where the column has it.
    var least = 64.0, own = 64.0;
    for (final (i, tab) in widget.tabs.indexed) {
      final painter = TextPainter(
        text: TextSpan(text: neumorphicStringOf(tab) ?? '', style: words(true)),
        textDirection: dir,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      // A badge stands after the name, its gap and plate kept whole.
      final badge = widget.badges[i]?.plateSize(context).width ?? 0;
      final around =
          padding.horizontal + 2 + (badge == 0 ? 0 : _badgeGap + badge);
      least = math.max(least, math.min(painter.width, 240) + around);
      own = math.max(own, painter.width + around);
      painter.dispose();
    }
    final numbers = NeumorphicLocalizations.of(context);
    // A tab's name, and after it what its badge says: its label, else its
    // count.
    String spoken(int i) {
      final name = neumorphicStringOf(widget.tabs[i]) ?? '';
      final badge = widget.badges[i];
      if (badge == null || badge.count <= 0) return name;
      return '$name, ${badge.semanticLabel ?? numbers.formatNumber(badge.count)}';
    }

    final semanticLabel =
        widget.semanticLabel ?? NeumorphicLocalizations.of(context).tabs;
    // The bar's own outline and a tab's size, from a style: the tabs nest in the one, each takes the other.
    final barLook = neumorphicStyleOf([
      widget.style,
      t.segmentedButtonStyle,
    ], NeumorphicStatesScope.of(context));
    // A tab a style sizes keeps its words in the middle of that size: the density's vertical air is for a bar that
    // sets its own height, and under a given one it squeezed the words and cut them at the cell's foot.
    final wordsPadding = neumorphicGivenSize(barLook) == null
        ? padding
        : padding.copyWith(top: 0, bottom: 0);
    // A tab's face: its cell pressed in when chosen, the keyboard's lift, its words centred by their capitals.
    Widget face(int i, Set<WidgetState> states) => Builder(
      builder: (context) {
        final selected = i == widget.selectedIndex;
        final cell = NeumorphicCellScope.of(context);
        // Chosen is the page's choice, which the bar's follows.
        final look = neumorphicStyleOf(
          [widget.style, t.segmentedButtonStyle],
          {
            for (final state in states)
              if (state != WidgetState.selected) state,
            if (selected) WidgetState.selected,
          },
        );
        return NeumorphicTapSurface(
          states: states,
          style: widget.style,
          themeStyle: t.segmentedButtonStyle,
          shape: cell.border,
          focusReach: .5,
          pressRelief: !selected,
          // A tab's face is its cell, marked for ui_core's checks: read from its pixels, the chosen tab's well
          // reached into the bank's cast above it, and its words read 19 px under the well's middle under compact.
          child: NeumorphicCellSurface(
            child: _faceWords(
              context,
              look,
              selected,
              off,
              wordsPadding,
              words,
              i,
            ),
          ),
        );
      },
    );
    return NeumorphicCellBank(
      shape: barLook.shape,
      cell: neumorphicGivenSize(barLook),
      // Out of use the whole bar goes quiet: its groove and the chosen tab with the words.
      group: (bank) => NeumorphicOutOfUse(off: off, child: bank),
      selected: widget.selectedIndex,
      minCellWidth: least,
      scroll: true,
      naturalWidth: widget.tabs.length * own,
      contentHeight: (cellWidth) {
        final painter = TextPainter(
          text: TextSpan(text: 'Ag', style: words(true)),
          textDirection: dir,
          textScaler: scaler,
        )..layout();
        final h = painter.height + padding.vertical;
        painter.dispose();
        return h;
      },
      count: widget.tabs.length,
      // ui_core's bar lays the tabs in the bank's cells and drives them: one tab stop on the chosen tab, the arrows
      // along it (mirrored right to left, wrapping), Home and End, each tab heard as a tab with its place.
      strip: (cell) => RawTabBar(
        controller: controller,
        semanticLabel: semanticLabel,
        tabs: [
          for (var i = 0; i < widget.tabs.length; i++)
            RawTab(label: spoken(i), enabled: !off),
        ],
        tabBuilder: (context, tab, details) => cell(
          details.index,
          _KeptInView(
            focused:
                details.index != widget.selectedIndex &&
                details.states.contains(WidgetState.focused),
            child: face(details.index, {
              ...details.states,
              if (off) WidgetState.disabled,
            }),
          ),
        ),
      ),
    );
  }

  Widget _faceWords(
    BuildContext context,
    RawStyleOf look,
    bool selected,
    bool off,
    EdgeInsets padding,
    TextStyle Function(bool selected) words,
    int i,
  ) {
    Widget face = NeumorphicOutOfUse(
      off: off,
      child: Padding(
        padding: look.padding(Directionality.of(context)) ?? padding,
        // Centred by its capitals, as every label of the look is.
        child: Center(
          child: () {
            final name = neumorphicLabel(
              neumorphicText(
                widget.tabs[i],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: words(selected)
                    .merge(look.textStyle)
                    .copyWith(color: look.foregroundColor),
              ),
            );
            final badge = widget.badges[i];
            if (badge == null || badge.count <= 0) return name;
            // The tab's name says the count; the plate only shows it.
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: name),
                const SizedBox(width: _badgeGap),
                // Its own height, standing into the tab's air above and
                // below the line: the face leaves its words a line's.
                OverflowBox(
                  maxHeight: double.infinity,
                  fit: OverflowBoxFit.deferToChild,
                  child: ExcludeSemantics(child: badge),
                ),
              ],
            );
          }(),
        ),
      ),
    );
    final side = look.side;
    if (look.backgroundColor != null || side != null) {
      final cell = NeumorphicCellScope.of(context).border;
      face = DecoratedBox(
        decoration: ShapeDecoration(
          color: look.backgroundColor,
          shape: side == null ? cell : cell.copyWith(side: side),
        ),
        child: face,
      );
    }
    return face;
  }
}

// The room between a tab's name and its badge.
const double _badgeGap = 6;

// A tab the keys reach and the page does not choose is kept wholly in view where the bar scrolls: the bank's faded
// scroll shows only its chosen tab. Only that scroll moves, and the least way (ui_core's `_reveal`): the page around
// the bar stays where it is.
class _KeptInView extends StatefulWidget {
  const _KeptInView({required this.focused, required this.child});

  final bool focused;
  final Widget child;

  @override
  State<_KeptInView> createState() => _KeptInViewState();
}

class _KeptInViewState extends State<_KeptInView> {
  @override
  void didUpdateWidget(_KeptInView old) {
    super.didUpdateWidget(old);
    if (widget.focused && !old.focused) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reveal();
      });
    }
  }

  void _reveal() {
    final tab = context.findRenderObject();
    final strip = Scrollable.maybeOf(context, axis: Axis.horizontal);
    if (tab == null || !tab.attached || strip == null) return;
    final viewport = RenderAbstractViewport.maybeOf(tab);
    if (viewport == null) return;
    final position = strip.position;
    final start = viewport.getOffsetToReveal(tab, 0).offset;
    final end = viewport.getOffsetToReveal(tab, 1).offset;
    final to = position.pixels
        .clamp(math.min(start, end), math.max(start, end))
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    if ((to - position.pixels).abs() < .5) return;
    final motion = NeumorphicMotion.of(context);
    if (motion.move == Duration.zero) {
      position.jumpTo(to);
    } else {
      position.animateTo(to, duration: motion.move, curve: motion.standard);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Where a carousel's slides are, in slides, for the dots under it (ui_core's `controls.position`).
class _DotsFollow extends InheritedWidget {
  const _DotsFollow({required this.position, required super.child});
  final ValueListenable<double> position;

  @override
  bool updateShouldNotify(_DotsFollow old) => old.position != position;
}

/// How near [at] (in pages, wrapping round [count]) is to page [i]: 1 on it, 0 a page or more away.
double _nearness(double at, int i, int count) {
  var d = (at - i).abs();
  if (count > 0) d = math.min(d, count - d);
  return (1 - d).clamp(0.0, 1.0);
}

/// One page mark: a small well in the wall, and on the current page a pill of the pigment pressed into it. Under a
/// carousel ([follow]) the pill follows the slides as the finger moves them.
class _Dot extends StatelessWidget {
  const _Dot({
    super.key,
    required this.page,
    required this.selected,
    required this.count,
    this.follow,
    this.style,
  });
  final int page, count;

  /// The dots' style: its fill the current page's pill, its size a dot's, its relief the wells'.
  final NeumorphicStyle? style;
  final bool selected;
  final ValueListenable<double>? follow;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final flat = NeumorphicFlatScope.of(context);
    final look = neumorphicStyleOf(
      [style, t.paginationStyle],
      {if (selected) WidgetState.selected},
    );
    final dot = neumorphicSizeOf(look, const Size(8, 8));
    final relief = neumorphicElevation(t, look);
    // Its own size in any parent: a stretching row handed a bare sized paint the row's height.
    Widget mark(double near) => neumorphicOwnSize(
      width: dot.width + 1.5 * dot.height * near,
      height: dot.height,
      alignment: AlignmentDirectional.center,
      child: CustomPaint(
        painter: _DotWell(
          near,
          t.colors,
          relief,
          flat,
          t.highContrast,
          tone: look.backgroundColor,
        ),
      ),
    );
    if (follow case final follow?) {
      return ValueListenableBuilder<double>(
        valueListenable: follow,
        builder: (context, at, _) => mark(_nearness(at, page, count)),
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(end: selected ? 1 : 0),
      duration: NeumorphicMotion.of(context).state,
      curve: NeumorphicMotion.of(context).standard,
      builder: (context, near, _) => mark(near),
    );
  }
}

class _DotWell extends CustomPainter {
  const _DotWell(
    this.near,
    this.c,
    this.elevation,
    this.flat,
    this.edge, {
    this.tone,
  });
  final double near;

  /// The current page's pill; null: the pigment.
  final Color? tone;
  final NeumorphicColors c;
  final NeumorphicReliefDepth elevation;
  final bool flat, edge;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    // Kept as an outline: a well this small is softened a little otherwise as a
    // box, and its picture is a small one.
    final well = Path()
      ..addRRect(
        RRect.fromRectAndRadius(box, Radius.circular(size.height / 2)),
      );
    // An idle dot's floor is shaded toward the quiet ink, enough that a well this small reads at 3:1 on the ground
    // by day and by night: at less it all but vanishes, by night most of all.
    final floor = Color.lerp(c.background, c.textTertiary, .7)!;
    final pill = tone ?? c.pigment;
    final face = Color.lerp(floor, pill, near)!;
    neumorphicPaintPressed(
      canvas,
      well,
      c,
      light: (const Offset(-1, -1), 1.5),
      dark: (const Offset(1, 1), 1.5),
      surface: LinearGradient(colors: [face, face]).createShader(box),
      tone: near > .5 ? pill : null,
      flat: flat,
      elevation: elevation,
    );
    if (edge || flat) {
      canvas.drawPath(
        well,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = edge ? neumorphicEdgeWidth : 1
          ..color = edge ? c.edge : c.quiet,
      );
    }
  }

  @override
  bool shouldRepaint(_DotWell o) =>
      o.near != near ||
      o.c != c ||
      o.elevation != elevation ||
      o.flat != flat ||
      o.edge != edge ||
      o.tone != tone;
}

/// Page marks with padded targets when they can be pressed. Long runs wrap.
///
/// ```dart
/// NeumorphicPageDots(count: 4, selectedIndex: page, semanticLabel: 'Introduction', onChanged: jump)
/// ```
class NeumorphicPageDots extends StatelessWidget {
  /// Creates a [NeumorphicPageDots].
  const NeumorphicPageDots({
    super.key,
    this.style,
    required this.count,
    required this.selectedIndex,
    required this.semanticLabel,
    this.onChanged,
    this.individualTargets = true,
  }) : assert(count >= 0),
       assert(selectedIndex >= 0),
       assert(count == 0 || selectedIndex < count);

  /// The number of pages represented by the dots.
  final int count;

  /// The zero-based index of the selected item.
  final int selectedIndex;

  /// The text identifying this item or control.
  final String semanticLabel;

  /// Reports a user-requested value change; update the supplied value to reflect it.
  final ValueChanged<int>? onChanged;

  /// Whether each page has its own target. False presents one compact,
  /// adjustable target: tap either side of the current mark or use arrows.
  final bool individualTargets;

  /// The part's own style, over the theme's [NeumorphicThemeData.paginationStyle].
  ///
  /// Reads only `fill`, `minimumSize`, `maximumSize`, `fixedSize`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    if (!individualTargets) return _AdjustablePageDots(dots: this);
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.paginationStyle,
    ], NeumorphicStatesScope.of(context));
    final words = NeumorphicLocalizations.of(context);
    final target =
        look.tapTargetSize ?? NeumorphicChromeMetrics.targetOf(context);
    final rest = neumorphicSizeOf(
      neumorphicStyleOf([style, t.paginationStyle], const {}),
      const Size(8, 8),
    );
    final follow = context
        .dependOnInheritedWidgetOfExactType<_DotsFollow>()
        ?.position;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            NeumorphicTap(
              selected: i == selectedIndex,
              semanticLabel: '$semanticLabel, ${words.pageOf(i + 1, count)}',
              round: true,
              focusInset: 9,
              onPressed: onChanged == null ? null : () => onChanged!(i),
              // Each slot is its dot's length and the target's room round
              // a dot, so the gaps either side of the current page's pill
              // are the others' and the row is centred on its dots. The
              // slot grows with the pill.
              child: SizedBox(
                height: target.height,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: math.max(0, target.width - rest.width) / 2,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: _Dot(
                      page: i,
                      selected: i == selectedIndex,
                      count: count,
                      follow: follow,
                      style: style,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<bool>(
          'individualTargets',
          individualTargets,
          defaultValue: true,
        ),
      );
  }
}

class _AdjustablePageDots extends StatefulWidget {
  const _AdjustablePageDots({required this.dots});
  final NeumorphicPageDots dots;

  @override
  State<_AdjustablePageDots> createState() => _AdjustablePageDotsState();
}

class _AdjustablePageDotsState extends State<_AdjustablePageDots> {
  late List<GlobalKey> _marks;
  NeumorphicPageDots get dots => widget.dots;

  @override
  void initState() {
    super.initState();
    _marks = List.generate(dots.count, (_) => GlobalKey());
  }

  @override
  void didUpdateWidget(_AdjustablePageDots oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dots.count == dots.count) return;
    final previous = _marks;
    _marks = List.generate(
      dots.count,
      (i) => i < previous.length ? previous[i] : GlobalKey(),
    );
  }

  void _move(int delta) {
    final next = dots.selectedIndex + delta;
    if (next >= 0 && next < dots.count) dots.onChanged?.call(next);
  }

  void _tapped(TapUpDetails details) {
    if (dots.count == 0) return;
    final box = _marks[dots.selectedIndex].currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final center = box.localToGlobal(box.size.center(Offset.zero)).dx;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final after = rtl
        ? details.globalPosition.dx < center
        : details.globalPosition.dx > center;
    _move(after ? 1 : -1);
  }

  @override
  Widget build(BuildContext context) {
    if (dots.count == 0) return const SizedBox.shrink();
    final words = NeumorphicLocalizations.of(context);
    final follow = context
        .dependOnInheritedWidgetOfExactType<_DotsFollow>()
        ?.position;
    final enabled = dots.onChanged != null;
    final increase = enabled && dots.selectedIndex + 1 < dots.count;
    final decrease = enabled && dots.selectedIndex > 0;
    return Align(
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        container: true,
        label: dots.semanticLabel,
        value: words.pageOf(dots.selectedIndex + 1, dots.count),
        onIncrease: increase ? () => _move(1) : null,
        onDecrease: decrease ? () => _move(-1) : null,
        increasedValue: increase
            ? words.pageOf(dots.selectedIndex + 2, dots.count)
            : null,
        decreasedValue: decrease
            ? words.pageOf(dots.selectedIndex, dots.count)
            : null,
        child: ExcludeSemantics(
          child: NeumorphicTap(
            onPressed: enabled ? () => _move(1) : null,
            button: false,
            onKeyEvent: (node, event) {
              if (!enabled || event is! KeyDownEvent) {
                return KeyEventResult.ignored;
              }
              final key = event.logicalKey;
              if (key != LogicalKeyboardKey.arrowLeft &&
                  key != LogicalKeyboardKey.arrowRight) {
                return KeyEventResult.ignored;
              }
              final rtl = Directionality.of(context) == TextDirection.rtl;
              final forward = (key == LogicalKeyboardKey.arrowRight) != rtl;
              _move(forward ? 1 : -1);
              return KeyEventResult.handled;
            },
            child: GestureDetector(
              excludeFromSemantics: true,
              behavior: HitTestBehavior.opaque,
              onTapUp: enabled ? _tapped : null,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: NeumorphicChromeMetrics.targetOf(context).width,
                  minHeight: NeumorphicChromeMetrics.targetOf(context).height,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      for (var i = 0; i < dots.count; i++)
                        _Dot(
                          // Keep each mark's animation state at its page.
                          key: _marks[i],
                          page: i,
                          selected: i == dots.selectedIndex,
                          count: dots.count,
                          follow: follow,
                          style: dots.style,
                        ),
                    ],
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

/// A named step and a segmented progress line. The text carries the exact position.
///
/// ```dart
/// NeumorphicStepProgress(count: 4, currentStep: 1, name: Text('Choose a space'))
/// ```
class NeumorphicStepProgress extends StatelessWidget {
  /// Creates a [NeumorphicStepProgress].
  const NeumorphicStepProgress({
    super.key,
    this.style,
    required this.count,
    required this.currentStep,
    required this.name,
    this.phase,
  }) : assert(count > 0),
       assert(currentStep >= 0 && currentStep <= count);

  /// The total number of steps.
  final int count;

  /// The zero-based index of the current step.
  final int currentStep;

  /// The name displayed for this item.
  final Widget name;

  /// Optional text naming the current phase.
  final Widget? phase;

  /// The part's own style, over the theme's [NeumorphicThemeData.progressIndicatorStyle].
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final words = NeumorphicLocalizations.of(context);
    final look = neumorphicStyleOf([
      style,
      t.progressIndicatorStyle,
    ], NeumorphicStatesScope.of(context));
    final position = words.stepOf(
      currentStep == count ? count : currentStep + 1,
      count,
    );
    return Semantics(
      container: true,
      label: neumorphicStringOf(name),
      value: [position, ?neumorphicStringOf(phase)].join(', '),
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            neumorphicText(
              name,
              style: t.textTheme.title
                  .merge(look.textStyle)
                  .copyWith(color: look.foregroundColor),
            ),
            const SizedBox(height: 4),
            neumorphicText(
              phase ?? Text(position),
              style: t.textTheme.caption
                  .merge(look.textStyle)
                  .copyWith(color: look.foregroundColor),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, box) {
                final gap = box.hasBoundedWidth
                    ? (box.maxWidth / count / 5).clamp(0.0, 4.0)
                    : 4.0;
                return Row(
                  children: [
                    for (var i = 0; i < count; i++) ...[
                      if (i > 0) SizedBox(width: gap),
                      // Each step is a progress groove, filled with the pigment once reached: ink bars would be ink
                      // as a body (law 5).
                      Expanded(
                        child: NeumorphicLinearProgressIndicator(
                          value: i <= currentStep ? 1 : 0,
                          label: name,
                          quiet: true,
                          style: style,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('currentStep', currentStep))
      ..add(DiagnosticsProperty<Widget>('name', name))
      ..add(DiagnosticsProperty<Widget>('phase', phase, defaultValue: null));
  }
}

/// The pages a pagination shows in [slots] places: every page when they fit, otherwise the first, the last and the
/// pages around [current], with null for each gap.
List<int?> _pageWindow(int current, int count, int slots) {
  final n = slots.isOdd ? slots : slots - 1;
  if (count <= n) return [for (var i = 0; i < count; i++) i];
  final side = (n - 5) ~/ 2;
  if (current <= n - 4) {
    return [for (var i = 0; i < n - 2; i++) i, null, count - 1];
  }
  if (current >= count - (n - 3)) {
    return [0, null, for (var i = count - (n - 2); i < count; i++) i];
  }
  return [
    0,
    null,
    for (var i = current - side; i <= current + side; i++) i,
    null,
    count - 1,
  ];
}

/// Pages of a long list: moulded page cells between a step back and a step on, the current page pressed in. The
/// first and last page always show; gaps are ellipses. Too narrow for five cells, it reads 'Page 3 of 9' between
/// the steps.
///
/// ```dart
/// NeumorphicPagination(count: 12, page: page, onChanged: (next) => setState(() => page = next))
/// ```
class NeumorphicPagination extends StatelessWidget {
  /// Creates a [NeumorphicPagination].
  const NeumorphicPagination({
    super.key,
    this.style,
    required this.count,
    required this.page,
    this.onChanged,
  }) : assert(count > 0),
       assert(page >= 0 && page < count);

  /// How many pages there are.
  final int count;

  /// The zero-based current page.
  final int page;

  /// Reports the page asked for; update [page] to show it. Null disables every cell.
  final ValueChanged<int>? onChanged;

  /// The part's own style, over the theme's [NeumorphicThemeData.paginationStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final words = NeumorphicLocalizations.of(context);
    final look = neumorphicStyleOf([
      style,
      t.paginationStyle,
    ], NeumorphicStatesScope.of(context));
    // A key's face: the control's height with its corner's content-safe inset round it, as any shaped face is drawn.
    // Its target is a finger's at least, and never so tight that two faces touch: one gap of 8 at the least. The face
    // stands in its target a whole number of pixels from each side, so its words are drawn where they are laid out
    // (a compact face of 39.02 centred in 48 would stand 4.49 down, and its digits draw 0.6 px high).
    final face =
        neumorphicSizeOf(look, Size.square(t.density.height(40))).shortestSide +
        t.shapes
            .corner(t.shapes.control)
            .dimensions
            .resolve(Directionality.of(context))
            .horizontal;
    final cell =
        face +
        2 *
            math.max(
              4,
              (((look.tapTargetSize ??
                                  NeumorphicChromeMetrics.targetOf(context))
                              .width -
                          face) /
                      2)
                  .ceil(),
            );
    void go(int to) {
      if (to != page) onChanged?.call(to);
    }

    // The steps are keys of the pages' own face, size and target: one key in the row, so one size and one gap. Back
    // points to the start of the line and on to its end, whichever way the words read.
    Widget step(
      Widget glyph,
      String label,
      VoidCallback? onPressed,
      AlignmentDirectional stand,
    ) => _PageKey(
      label: label,
      face: face,
      target: cell,
      stand: stand,
      onPressed: onPressed,
      style: style,
      child: neumorphicIconSlot(
        glyph,
        size: look.iconSize ?? (face * .46).clamp(18, 28).toDouble(),
        color: look.foregroundColor ?? t.colors.text,
      ),
    );
    Widget back(AlignmentDirectional stand) => step(
      neumorphicGlyph(context, RawGlyph.chevronStart),
      words.previousPage,
      onChanged == null || page == 0 ? null : () => go(page - 1),
      stand,
    );
    Widget on(AlignmentDirectional stand) => step(
      neumorphicGlyph(context, RawGlyph.chevronEnd),
      words.nextPage,
      onChanged == null || page == count - 1 ? null : () => go(page + 1),
      stand,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final room = box.hasBoundedWidth
              ? box.maxWidth - 2 * cell
              : double.infinity;
          final slots = room.isInfinite ? 9 : (room / cell).floor();
          if (slots < 5) {
            // The steps end the row, their faces on its edges, the page between them in words.
            return Row(
              children: [
                back(AlignmentDirectional.centerStart),
                Expanded(
                  child: Text(
                    words.pageOf(page + 1, count),
                    style: t.textTheme.caption.tabular
                        .merge(look.textStyle)
                        .copyWith(color: look.foregroundColor),
                    textAlign: TextAlign.center,
                  ),
                ),
                on(AlignmentDirectional.centerEnd),
              ],
            );
          }
          final shown = _pageWindow(page, count, math.min(slots, 9));
          // Every key a cell of one width, its face in the middle: the same gap between any two faces, steps and pages
          // alike, at every width.
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              back(AlignmentDirectional.center),
              for (final p in shown)
                if (p == null)
                  SizedBox(
                    width: cell,
                    child: Text(
                      '…',
                      style: t.textTheme.caption
                          .merge(look.textStyle)
                          .copyWith(color: look.foregroundColor),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  _PageKey(
                    label: words.pageOf(p + 1, count),
                    selected: p == page,
                    group: true,
                    face: face,
                    target: cell,
                    style: style,
                    onPressed: onChanged == null ? null : () => go(p),
                    // The page in the app's digits, as its spoken name is.
                    child: Text(
                      RawWidgetsLocalizations.of(context).formatDecimal(p + 1),
                      style: t.textTheme.caption.tabular
                          .copyWith(
                            color: p == page
                                ? t.colors.text
                                : t.colors.textSecondary,
                            fontWeight: p == page
                                ? FontWeight.w700
                                : FontWeight.w600,
                          )
                          .merge(look.textStyle)
                          .copyWith(color: look.foregroundColor),
                    ),
                  ),
              on(AlignmentDirectional.center),
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('page', page))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged));
  }
}

/// One key of a [NeumorphicPagination], a page or a step: one surface, one size and one target for every key in the row.
/// The current page is pressed in. A press takes a key down toward the wall, its text a pixel down, but never to
/// flush (a surface with no relief left reads as out of use) nor into a well, and lets it back when it is let go: a key
/// held under a finger never reads as a second current page. Keyboard focus
/// lifts the surface (a deeper shadow, no line); the pointer over it changes nothing.
class _PageKey extends StatefulWidget {
  const _PageKey({
    required this.label,
    required this.face,
    required this.target,
    required this.child,
    this.selected = false,
    this.group = false,
    this.stand = AlignmentDirectional.center,
    this.onPressed,
    this.style,
  });
  final String label;
  final double face, target;

  /// The row's style: the key's surface takes its fill, edge, shape and relief.
  final NeumorphicStyle? style;
  final Widget child;
  final bool selected;

  /// A page: one choice of the row's, announced as chosen or not. A step is a plain button.
  final bool group;

  /// Where the surface stands in its target: in the middle, or on the row's edge when the key ends a row.
  final AlignmentDirectional stand;
  final VoidCallback? onPressed;

  @override
  State<_PageKey> createState() => _PageKeyState();
}

class _PageKeyState extends State<_PageKey> {
  bool _down = false;

  @override
  void didUpdateWidget(_PageKey old) {
    super.didUpdateWidget(old);
    if (widget.onPressed == null) _down = false;
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final motion = NeumorphicMotion.of(context);
    final look = neumorphicStyleOf(
      [widget.style, t.paginationStyle],
      {if (widget.selected) WidgetState.selected},
    );
    final shape = neumorphicCut(
      context,
      look,
      t.shapes.corner(t.shapes.control),
    );
    final face = neumorphicSurfaceStyle([widget.style, t.paginationStyle]);
    return NeumorphicTap(
      shape: shape,
      onPressed: widget.onPressed,
      semanticLabel: widget.label,
      selected: widget.group ? widget.selected : null,
      inMutuallyExclusiveGroup: widget.group,
      focusSize: Size.square(widget.face),
      surfaceAlignment: widget.stand,
      // The face draws its own press (down toward the wall), so the tap's paired inset never rings it.
      pressRelief: false,
      onDown: (down) => setState(() => _down = down),
      child: SizedBox.square(
        dimension: widget.target,
        child: Align(
          alignment: widget.stand,
          child: NeumorphicOutOfUse(
            off: widget.onPressed == null && !widget.selected,
            child: TweenAnimationBuilder<double>(
              // .5 is flush; .35 leaves the key a third of its lift, a key still, gone down.
              tween: Tween(end: _down && !widget.selected ? .35 : 0),
              duration: motion.press,
              curve: motion.enter,
              child: SizedBox.square(
                dimension: widget.face,
                child: Center(child: widget.child),
              ),
              builder: (context, depression, child) => NeumorphicSurface(
                cast: widget.selected
                    ? NeumorphicSurfaceLevel.groove
                    : NeumorphicSurfaceLevel.part,
                // The corner by its radius, not as a shape: the face is already its whole size, and a shape would
                // pad it by the corner's inset again, past the lift that keyboard focus draws round it.
                radius: t.shapes.control,
                style: face,
                states: {if (widget.selected) WidgetState.selected},
                // A press that chooses the page goes on from there into the well: the surface sinks from the deeper
                // of the two, so the face never pops up between.
                depression: depression,
                outlined: true,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One step of a [NeumorphicBreadcrumb] trail.
@immutable
class NeumorphicCrumb {
  /// Creates a [NeumorphicCrumb].
  const NeumorphicCrumb({required this.label, this.onPressed});

  /// The place's name.
  final Widget label;

  /// Goes to the place; the last crumb, the current place, takes none.
  final VoidCallback? onPressed;
}

/// Where a record sits: its ancestors as underlined links, each followed by a chevron, then the current place in
/// the text colour, not a link. Long trails wrap.
///
/// ```dart
/// NeumorphicBreadcrumb(crumbs: [NeumorphicCrumb(label: Text('Home'), onPressed: home), NeumorphicCrumb(label: Text('Rooms'), onPressed: rooms), NeumorphicCrumb(label: Text('Kitchen'))])
/// ```
class NeumorphicBreadcrumb extends StatelessWidget {
  /// Creates a [NeumorphicBreadcrumb].
  const NeumorphicBreadcrumb({super.key, this.style, required this.crumbs})
    : assert(crumbs.length > 0);

  /// The trail, outermost first; the last is the current place.
  final List<NeumorphicCrumb> crumbs;

  /// The part's own style, over the theme's [NeumorphicThemeData.breadcrumbStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.breadcrumbStyle,
    ], NeumorphicStatesScope.of(context));
    final floor =
        look.tapTargetSize ?? NeumorphicChromeMetrics.targetOf(context);
    // The links take the trail's style over their own.
    final link = NeumorphicStyle.layered([style, t.breadcrumbStyle]);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: NeumorphicLocalizations.of(context).breadcrumbs,
      // A chip group: each link's target takes the room between the words, so the crumbs and their chevrons stand 4
      // apart as drawn, and a trail that wraps starts each line at its start edge.
      child: RawChipGroup(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          for (final (i, crumb) in crumbs.indexed) ...[
            if (i < crumbs.length - 1) ...[
              RawTapTargetPadding(
                minSize: floor,
                child: NeumorphicTargetOutside(
                  child: NeumorphicLink(
                    onPressed: crumb.onPressed,
                    style: link,
                    child: crumb.label,
                  ),
                ),
              ),
              ExcludeSemantics(
                child: neumorphicGlyph(
                  context,
                  RawGlyph.chevronEnd,
                  size: look.iconSize ?? 16,
                  color: look.foregroundColor ?? t.colors.textTertiary,
                ),
              ),
            ] else
              // The place you are on. Its words are its face, in a slot as tall as its links' targets, so a trail that
              // wraps keeps one rhythm and one start when the place takes a line of its own.
              RawTapTargetPadding(
                minSize: Size(0, floor.height),
                child: neumorphicText(
                  crumb.label,
                  style: t.textTheme.caption
                      .copyWith(
                        color: t.colors.text,
                        fontWeight: FontWeight.w700,
                      )
                      .merge(look.textStyle)
                      .copyWith(color: look.foregroundColor),
                ),
              ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties.add(IterableProperty<NeumorphicCrumb>('crumbs', crumbs));
  }
}

/// The carousel's frame: a slide at rest with the space its cast takes all round, in the slab's shape grown by that
/// reach, concentric with the slide.
class _SlideFrame extends CustomClipper<Path> {
  const _SlideFrame(this.shape, this.reach);

  final OutlinedBorder shape;
  final double reach;

  // One shape, not a band with its cast's room added above and below: the band's corners and the cast's met in a step,
  // which cut the slide's shadow square at its lower corner.
  @override
  Path getClip(Size size) =>
      NeumorphicShapes.outset(shape, reach).getOuterPath(Offset.zero & size);

  @override
  bool shouldReclip(_SlideFrame old) =>
      old.shape != shape || old.reach != reach;
}

/// A carousel's step key. Out of use at either end it keeps its moulding, shallow and quiet, so the pair still reads
/// as a pair.
class _StepKey extends StatelessWidget {
  const _StepKey(this.icon, {required this.label, this.onPressed});
  final Widget icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) =>
      NeumorphicIconButton(icon, semanticLabel: label, onPressed: onPressed);
}

/// A paged strip of cards or pictures, one in view at a time with its whole cast, with page dots under it and, at
/// wide widths, a step back and on beside it ([stepsBesideDots] stands them either side of the dots instead, at any
/// width). Reduced motion jumps instead of sliding.
///
/// ```dart
/// NeumorphicCarouselView(semanticLabel: 'Rooms', height: 220, children: [for (final room in rooms) NeumorphicPictureCard(title: Text(room))])
/// ```
class NeumorphicCarouselView extends StatefulWidget {
  /// Creates a [NeumorphicCarouselView].
  const NeumorphicCarouselView({
    super.key,
    this.style,
    required this.semanticLabel,
    required this.children,
    this.height = 220,
    this.initialPage = 0,
    this.controller,
    this.onChanged,
    this.focusNode,
    this.autofocus = false,
    this.stepsBesideDots = false,
  }) : assert(initialPage >= 0),
       assert(height > 0);

  /// The item in view when the strip first shows. The current item stands in the middle, so the first one leaves the
  /// strip's start empty; a middle one shows a neighbour on each side.
  final int initialPage;

  /// The strip's keyboard focus; its own when null.
  final FocusNode? focusNode;

  /// Whether the strip takes focus when it first shows.
  final bool autofocus;

  /// Stands the step back and on either side of the dots, at any width, with
  /// the strip across the whole width: for a strip a pointer turns where it
  /// is narrow, as in a dialog on a desktop, which has no swipe. When false
  /// the steps stand beside the strip from 600 wide, and a narrower strip has
  /// none.
  final bool stepsBesideDots;

  /// The accessible name of the strip and its dots.
  final String semanticLabel;

  /// The items, one to a page.
  final List<Widget> children;

  /// The items' height.
  final double height;

  /// Drives the carousel from outside, as a [PageController] drives a
  /// [PageView]: an app's own pager turns it ([RawCarouselController.nextPage],
  /// [RawCarouselController.animateToPage]) and reads the slide in view from
  /// [RawCarouselController.page], which a swipe moves too. The carousel starts
  /// on the controller's page, so leave [initialPage] at 0 with one. The caller
  /// disposes it, as a [PageController]. ui_core's [RawCarouselController]
  /// shows a carousel with a pager of an app's own.
  ///
  /// ```dart
  /// NeumorphicCarouselView(
  ///   controller: pager,
  ///   semanticLabel: 'Photos',
  ///   children: const [Text('One'), Text('Two'), Text('Three')],
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Reports the item that settled in view.
  final ValueChanged<int>? onChanged;

  /// The part's own style, over the theme's [NeumorphicThemeData.carouselStyle].
  ///
  /// Reads only `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `iconSize`.
  final NeumorphicStyle? style;
  @override
  State<NeumorphicCarouselView> createState() => _NeumorphicCarouselState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RawCarouselController>(
        'controller',
        controller,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IntProperty('initialPage', initialPage, defaultValue: 0))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('height', height, defaultValue: 220))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(
        FlagProperty(
          'stepsBesideDots',
          value: stepsBesideDots,
          ifTrue: 'steps beside the dots',
        ),
      );
  }
}

class _NeumorphicCarouselState extends State<NeumorphicCarouselView> {
  /// How far a slide's relief reaches above and below it: the strip stands that much taller, so its clip never cuts
  /// the cast.
  static const double _reach = 18;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final words = NeumorphicLocalizations.of(context);
    final count = widget.children.length;
    final look = neumorphicStyleOf([widget.style, t.carouselStyle], const {});
    final region = neumorphicCut(context, look, t.shapes.corner(t.shapes.slab));
    // A style's fixed, least or most height is the strip's.
    final height = neumorphicSizeConstraints(look)
        .constrainHeight(widget.height);
    final room =
        look.padding(Directionality.of(context)) ??
        const EdgeInsets.all(_reach);
    return RawCarousel(
      itemCount: count,
      // One slide in view at rest, its whole cast inside the frame. Slides beside it showing a share of themselves
      // would be cut by the frame, cast and all, and the cut casts draw the frame's outline as a raised tray under the
      // slides (a bump under bumps); the arrows, the dots and a swipe say there are more.
      viewportFraction: 1,
      initialPage: widget.initialPage,
      semanticLabel: widget.semanticLabel,
      slideLabel: (i, n) => words.pageOf(i + 1, n),
      motion: RawMotion.timed(
        duration: t.motion.move,
        curve: Curves.easeInOutCubic,
      ),
      // The frame below clips in the slab's shape; the viewport adds no square cut of its own.
      clipBehavior: Clip.none,
      onPageChanged: widget.onChanged,
      controller: widget.controller,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      // Each slide stands in the frame as on a face (NeumorphicSeat): a card casts as a part does, within the reach.
      // The reach is the slide's room inside its page, so a swipe turns past half the slide, as the other looks'.
      slidePadding: room,
      itemBuilder: (context, i) =>
          NeumorphicSeat(on: NeumorphicDraw.slab, child: widget.children[i]),
      layoutBuilder: (context, viewport, controls) {
        final side = look.side;
        final frame = CustomPaint(
          foregroundPainter: controls.focused
              ? neumorphicFocusLift(t, region)
              : null,
          child: SizedBox(
            height: height - 8 + _reach * 2,
            // The frame holds the slab's shape: a slide passing its edge is cut round, as its own corners are, never
            // square. Its cast above and below keeps the strip's full height.
            child: ClipPath(
              clipper: _SlideFrame(region, _reach),
              child: viewport,
            ),
          ),
        );
        // A style's side outlines the slide's face, inside the room for its cast.
        final strip = side == null
            ? frame
            : Stack(
                children: [
                  frame,
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Padding(
                        padding: const EdgeInsets.all(_reach),
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            shape: region.copyWith(side: side),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
        return LayoutBuilder(
          builder: (context, box) {
            final wide =
                !widget.stepsBesideDots &&
                box.hasBoundedWidth &&
                box.maxWidth >= 600;
            Widget step({required bool back}) => _StepKey(
              neumorphicGlyph(
                context,
                back ? RawGlyph.chevronStart : RawGlyph.chevronEnd,
                size: look.iconSize,
              ),
              label: back ? words.previous : words.next,
              onPressed: back ? controls.previous : controls.next,
            );
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide)
                  Row(
                    children: [
                      step(back: true),
                      const SizedBox(width: 8),
                      Expanded(child: strip),
                      const SizedBox(width: 8),
                      neumorphicAtEnd(step(back: false)),
                    ],
                  )
                else
                  // On a phone the slide stands on the page's keylines, as every card does: the room for its cast
                  // reaches into the gutter, where any card's cast falls.
                  SizedBox(
                    height: height - 8 + _reach * 2,
                    child: OverflowBox(
                      minWidth: box.maxWidth + _reach * 2,
                      maxWidth: box.maxWidth + _reach * 2,
                      child: strip,
                    ),
                  ),
                if (count > 1) ...[
                  const SizedBox(height: 4),
                  () {
                    final dots = _DotsFollow(
                      position: controls.position,
                      // Close together, as one adjustable control: the slides themselves are the large target.
                      child: NeumorphicPageDots(
                        count: count,
                        selectedIndex: controls.page,
                        semanticLabel: widget.semanticLabel,
                        onChanged: controls.goToPage,
                        individualTargets: false,
                      ),
                    );
                    if (!widget.stepsBesideDots) return dots;
                    return Row(
                      children: [
                        step(back: true),
                        Expanded(child: Center(child: dots)),
                        neumorphicAtEnd(step(back: false)),
                      ],
                    );
                  }(),
                ],
              ],
            );
          },
        );
      },
    );
  }
}
