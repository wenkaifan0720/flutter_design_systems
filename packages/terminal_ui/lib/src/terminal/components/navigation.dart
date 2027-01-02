/// Navigation bars, tabs, top bars and the status line.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import '../primitives/digits.dart';
import '../primitives/style_slots.dart';
import '../primitives/words.dart';
import '../primitives/pointer.dart';
import '../primitives/shell_face.dart';
import '../primitives/control.dart';
import '../style.dart';
import '../theme.dart';
import 'button.dart';
import 'key_hint.dart';
import 'list_tile.dart';
import 'pane.dart';

/// A page of the app in a [TermNavigationBar], a [TermNavigationRail] or a
/// [TermSideBar].
@immutable
class TermNavigationDestination {
  /// A page called [label].
  const TermNavigationDestination({
    required this.label,
    this.glyph,
    this.shortcut,
    this.badge,
    this.semanticLabel,
  });

  /// Its label. A [Text] is cut with "…" where it doesn't fit.
  final Widget label;

  /// Its icon in a side bar or a rail; null shows the first letter in a rail.
  final Widget? glyph;

  /// The name for a screen reader; null reads the [label].
  final String? semanticLabel;

  /// The name as text.
  String get labelText => semanticLabel ?? termTextOf(label) ?? '';

  /// A shortcut that is shown beside it. It only shows it: set it up yourself.
  final SingleActivator? shortcut;

  /// A short text after the label, such as a number.
  final String? badge;
}

/// The background and the text of a tab or a page in a bar.
class _Inverse extends StatelessWidget {
  const _Inverse({
    required this.amount,
    required this.child,
    this.press = 0,
    this.cursor = 0,
    this.chosen = false,
    this.hovered = false,
    this.fill,
    this.ink,
    this.shape,
    this.side,
  });

  /// The outline that the style gives.
  final OutlinedBorder? shape;

  /// The border that the style gives.
  final BorderSide? side;

  final double amount;
  final double press;
  final double cursor;
  final bool chosen;
  final Widget child;
  final Color? fill;
  final Color? ink;

  /// Whether a mouse is over it.
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final ground = fill ?? theme.foreground;
    final words = ink ?? (hovered && !chosen ? theme.accent : theme.foreground);
    return CustomPaint(
      painter: _CellFill(
        shape: shape,
        side: side,
        direction: Directionality.of(context),
        // The press: the words' ink at 30% over the whole cell, under the
        // inverse of a choice.
        tint: chosen || press <= 0
            ? null
            : words.withValues(alpha: words.a * 0.3 * press.clamp(0, 1)),
        color: chosen ? termCursorFill(theme, ground, cursor) : ground,
        amount: amount,
      ),
      child: TermCursorCells(
        focus: cursor,
        hollow: chosen,
        child: DefaultTextStyle.merge(
          style: TextStyle(
            color: termCursorTextColor(
              theme,
              termInverseTextColor(theme, words, amount, fill: ground),
              cursor,
              hollow: chosen,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _CellFill extends CustomPainter {
  const _CellFill({
    required this.color,
    required this.amount,
    this.tint,
    this.shape,
    this.side,
    this.direction = TextDirection.ltr,
  });

  final Color color;
  final double amount;
  final Color? tint;
  final OutlinedBorder? shape;
  final BorderSide? side;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final outline = shape;
    if (outline != null) {
      canvas
        ..save()
        ..clipPath(outline.getOuterPath(rect, textDirection: direction));
    }
    if (tint case final tint?) {
      canvas.drawRect(rect, Paint()..color = tint);
    }
    // The whole cell at once, as a terminal switches inverse video: never a
    // fill rising over the words.
    final a = amount.clamp(0.0, 1.0);
    if (a > 0) {
      canvas.drawRect(
        rect,
        Paint()..color = color.withValues(alpha: color.a * a),
      );
    }
    if (outline != null) canvas.restore();
    final line = side;
    if (line != null && line.style != BorderStyle.none && line.width > 0) {
      (outline ?? const RoundedRectangleBorder())
          .copyWith(side: line)
          .paint(canvas, rect, textDirection: direction);
    }
  }

  @override
  bool shouldRepaint(_CellFill old) =>
      old.color != color ||
      old.amount != amount ||
      old.tint != tint ||
      old.shape != shape ||
      old.side != side ||
      old.direction != direction;
}

/// Tabs for the sections of a page. You show the open section yourself.
///
/// Their numbers stand for a shortcut, such as Alt and 1, which you set up
/// yourself.
///
/// ```dart
/// TermTabBar(
///   tabs: const [Text('steps'), Text('log'), Text('env')],
///   selectedIndex: tab,
///   onTap: (index) => setState(() => tab = index),
/// )
/// ```
class TermTabBar extends StatefulWidget {
  /// A row of [tabs].
  const TermTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTap,
    this.showNumbers = true,
    this.style,
  });

  /// Its style, over [TermComponentThemes.tabBar]. `backgroundColor` is that of
  /// the open tab.
  ///
  /// Doesn't use `sideColor`. Also uses `iconSize` and `tapTargetSize`.
  final TermStyle? style;

  /// The labels of the tabs.
  final List<Widget> tabs;

  /// The open tab.
  final int selectedIndex;

  /// Called with the tab that is pressed; null disables them.
  final ValueChanged<int>? onTap;

  /// Whether each tab has its number.
  final bool showNumbers;

  @override
  State<TermTabBar> createState() => _TermTabBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Widget>('tabs', tabs))
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

class _TermTabBarState extends State<TermTabBar> with TickerProviderStateMixin {
  late RawTabController _controller = _make();

  RawTabController _make() => RawTabController(
    motion: RawMotion.spring(
      dampingRatio: context.termTheme.motion.move.dampingRatio,
      stiffness: context.termTheme.motion.move.stiffness,
    ),
    length: widget.tabs.length,
    initialIndex: widget.selectedIndex,
    vsync: this,
  )..addListener(_chosen);

  @override
  void didUpdateWidget(TermTabBar old) {
    super.didUpdateWidget(old);
    if (widget.tabs.length != _controller.length) {
      final gone = _controller..removeListener(_chosen);
      _controller = _make();
      WidgetsBinding.instance.addPostFrameCallback((_) => gone.dispose());
    } else if (_controller.index != widget.selectedIndex) {
      _controller.index = widget.selectedIndex;
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_chosen)
      ..dispose();
    super.dispose();
  }

  // The bar chose a tab (a press, an arrow): the app hears it; an app that
  // keeps its own choice puts the bar back.
  void _chosen() {
    final i = _controller.index;
    if (i == widget.selectedIndex) return;
    widget.onTap?.call(i);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller.index != widget.selectedIndex) {
        _controller.index = widget.selectedIndex;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final enabled = widget.onTap != null;
    final style = widget.style;
    return _MarkedScroll(
      child: RawTabBar(
        mouseCursor: termStateCursor([
          widget.style,
          TermTheme.of(context).components.tabBar,
        ]),
        controller: _controller,
        isScrollable: true,
        scrollInsets: EdgeInsets.symmetric(horizontal: grid.cols(2)),
        tabs: [
          for (final label in widget.tabs)
            RawTab(label: termTextOf(label) ?? '', enabled: enabled),
        ],
        tabBuilder: (context, tab, details) {
          final i = details.index;
          final states = details.states;
          final own = RawStyleOf([style, theme.components.tabBar], states);
          final sized = termSizes(own);
          final chosen = i == _controller.index ? 1.0 : 0.0;
          final face = TermTapTarget(
            size: own.tapTargetSize,
            child: TermStateSprings(
              pressed: states.contains(WidgetState.pressed),
              focused: states.contains(WidgetState.focused),
              builder: (context, press, focus) => _Inverse(
                // The keyboard's focus is the cursor over the tab; the keys
                // choose as they move, so it stands on the chosen tab,
                // hollow: its inverse cleared, its end cells in the accent.
                // A choice is inverse video, and a terminal switches it at
                // once: no fill grows over the words.
                amount: chosen,
                press: press,
                cursor: focus,
                chosen: i == _controller.index,
                hovered: termHovered(states),
                fill: own.backgroundColor,
                ink: own.foregroundColor,
                shape: termOutlineOf(own),
                side: termSideGiven(own),
                child: termSized(
                  own,
                  alignment: AlignmentDirectional.center,
                  SizedBox(
                    height: sized ? null : grid.lineHeight,
                    child: Padding(
                      padding:
                          own.padding(Directionality.of(context)) ??
                          EdgeInsetsDirectional.symmetric(horizontal: cw),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.showNumbers) ...[
                            Text(
                              termDigits(
                                RawWidgetsLocalizations.of(context),
                                i + 1,
                              ),
                              style: theme.textStyle
                                  .merge(own.textStyle)
                                  .copyWith(
                                    color: termCursorTextColor(
                                      theme,
                                      Color.lerp(
                                        theme.accent,
                                        theme.background,
                                        chosen,
                                      )!,
                                      focus,
                                      hollow: i == _controller.index,
                                    ),
                                  ),
                            ),
                            SizedBox(width: cw),
                          ],
                          Flexible(
                            child: Builder(
                              builder: (context) => termLabel(
                                context,
                                widget.tabs[i],
                                maxLines: 1,
                                softWrap: false,
                                textDirection: RawTabBar.labelDirectionOf(
                                  context,
                                  tab.label,
                                ),
                                overflow: TextOverflow.ellipsis,
                                style: DefaultTextStyle.of(context).style
                                    .merge(own.textStyle),
                                iconSize: own.iconSize,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          // A cell of ground between tabs, as between words.
          return i == 0
              ? face
              : Padding(
                  padding: EdgeInsetsDirectional.only(start: cw),
                  child: face,
                );
        },
      ),
    );
  }
}

/// The bar at the top of a page, with a title and buttons.
///
/// A [TermScreen] has one by itself.
///
/// ```dart
/// TermTopBar(
///   title: Text('slipway'),
///   subtitle: Text('atlas-api › runs'),
///   actions: [TermIconButton(glyph: Text('/'), semanticLabel: 'Search', onPressed: () {})],
/// )
/// ```
class TermTopBar extends StatelessWidget {
  /// A bar with [title].
  const TermTopBar({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.style,
  });

  /// Its style, over [TermComponentThemes.topBar]. `sideColor` is the colour of
  /// the line below it.
  ///
  /// Doesn't use `side`, `shape`, `borderRadius` and `corners`.
  final TermStyle? style;

  /// What is before the title, usually a back button.
  final Widget? leading;

  /// The title.
  final Widget title;

  /// A second text after the title, such as a path. It is left out where there
  /// isn't room.
  final Widget? subtitle;

  /// The buttons at its end.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final height = grid.ceil(RawTapTargets.of(context).sizeOn()).height;
    final own = RawStyleOf([style, theme.components.topBar], const {});
    final titleStyle = theme.boldStyle
        .merge(own.textStyle)
        .copyWith(color: own.foregroundColor ?? theme.accent);
    final bar = CustomPaint(
      painter: _GroundWithRule(
        ground: own.backgroundColor ?? theme.surface,
        rule: own.sideColor ?? theme.rule,
        stroke: termStrokeWidth(theme, grid),
      ),
      child: SizedBox(
        // A finger's floor in whole lines, or the app's size.
        height: termControlSize(
          own,
          Size(0, height < grid.lineHeight ? grid.lineHeight : height),
        ).height,
        child: Padding(
          padding:
              (own.padding(Directionality.of(context)) ??
                      EdgeInsetsDirectional.symmetric(horizontal: cw))
                  .add(_ScreenColumn.insetOf(context)),
          child: Row(
            children: [
              if (leading != null) ...[leading!, SizedBox(width: cw)],
              if (subtitle == null)
                // As wide as its words, and cut where the actions begin.
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Semantics(
                      container: true,
                      header: true,
                      child: termLabel(
                        context,
                        title,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle,
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) {
                      // A path keeps its end, where you are: its last
                      // steps whole after the title while they fit. The
                      // title wins the line: with no step beside it, it
                      // stands alone and the path is heard with it.
                      final words = termTextOf(subtitle!);
                      final titleWords = termTextOf(title);
                      // A widget title or subtitle: the two side by side,
                      // the subtitle clipped at the line's end.
                      if (words == null || titleWords == null) {
                        return Row(
                          children: [
                            Semantics(
                              container: true,
                              header: true,
                              child: termLabel(
                                context,
                                title,
                                maxLines: 1,
                                softWrap: false,
                                style: titleStyle,
                              ),
                            ),
                            SizedBox(width: cw),
                            Expanded(
                              child: termLabel(
                                context,
                                subtitle!,
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.clip,
                                style: theme.dimStyle.merge(own.textStyle),
                              ),
                            ),
                          ],
                        );
                      }
                      final steps = words.split(' › ');
                      final room = c.maxWidth + 0.5;
                      final titled = grid.widthOf(titleWords) + cw;
                      final tails = [
                        for (var k = 0; k < steps.length; k++)
                          k == 0 ? words : '…${steps.sublist(k).join(' › ')}',
                      ];
                      String? shown;
                      for (final tail in tails) {
                        if (titled + grid.widthOf(tail) <= room) {
                          shown = tail;
                          break;
                        }
                      }
                      if (shown == null) {
                        return Semantics(
                          container: true,
                          header: true,
                          label: '$titleWords, $words',
                          excludeSemantics: true,
                          child: termLabel(
                            context,
                            title,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: titleStyle,
                          ),
                        );
                      }
                      // Each step isolated, so a right-to-left app reads
                      // the steps from its start in their order whatever
                      // their words (a number, a Latin name): `runs ‹ #1481
                      // ‹ change` from the right, as every screen shows it;
                      // a cut stays at the reading start.
                      final cut = shown.startsWith('…');
                      final path = Text(
                        (cut ? '…' : '') +
                            (cut ? shown.substring(1) : shown)
                                .split(' › ')
                                .map((s) => '\u2068$s\u2069')
                                .join(' › '),
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.clip,
                        style: theme.dimStyle.merge(own.textStyle),
                      );
                      return Row(
                        children: [
                          Semantics(
                            container: true,
                            header: true,
                            child: termLabel(
                              context,
                              title,
                              maxLines: 1,
                              softWrap: false,
                              style: titleStyle,
                            ),
                          ),
                          SizedBox(width: cw),
                          Expanded(
                            child: Semantics(
                              label: words,
                              excludeSemantics: true,
                              child: path,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              for (final action in actions) ...[SizedBox(width: cw), action],
            ],
          ),
        ),
      ),
    );
    // Its background runs on under a phone's status bar.
    final under = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: under == 0
          ? const Color(0x00000000)
          : own.backgroundColor ?? theme.surface,
      child: Padding(
        padding: EdgeInsets.only(top: under),
        child: termSized(own, bar),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      );
  }
}

// What a [TermScreen] leaves free on either side of its column, told to the
// title line over it, so that its words and buttons stand on the same one.
class _ScreenColumn extends InheritedWidget {
  const _ScreenColumn({required this.inset, required super.child});

  final EdgeInsetsDirectional inset;

  static EdgeInsetsDirectional insetOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ScreenColumn>()?.inset ??
      EdgeInsetsDirectional.zero;

  @override
  bool updateShouldNotify(_ScreenColumn old) => old.inset != inset;
}

/// A page: a [TermTopBar] and a [body] that scrolls below it.
///
/// Use it as the page of a [TermScaffold] or of a route; a route that can go
/// back has a back button. For a form, set [maxCols] to [formCols].
///
/// ```dart
/// TermScreen(
///   title: Text('Middlemarch'),
///   subtitle: Text('books'),
///   maxCols: TermScreen.formCols,
///   body: TermDescriptionList(
///     items: [('author', 'George Eliot'), ('status', 'reading')],
///   ),
/// )
/// ```
class TermScreen extends StatelessWidget {
  /// A good [maxCols] for a form, 72.
  static const int formCols = 72;

  /// A page with [title] and [body].
  const TermScreen({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.actions = const [],
    this.maxCols,
    this.alignment = Alignment.topCenter,
    required this.body,
  });

  /// The title.
  final Widget title;

  /// A second text after the title, such as a path.
  final Widget? subtitle;

  /// What is before the title; null shows a back button where one can go back.
  final Widget? leading;

  /// Whether there is a back button where one can go back.
  final bool automaticallyImplyLeading;

  /// The buttons at the end of the top bar.
  final List<Widget> actions;

  /// The greatest width of the page's content, in cells; null takes the whole
  /// width.
  final int? maxCols;

  /// Where the content is on a wider window, for a page with [maxCols].
  final AlignmentGeometry alignment;

  /// The content.
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    var lead = leading;
    if (lead == null && automaticallyImplyLeading) {
      final route = ModalRoute.of(context);
      if (route != null && route.canPop && !route.isFirst) {
        final rtl = Directionality.of(context) == TextDirection.rtl;
        lead = TermIconButton(
          glyph: Text(
            rtl ? context.termGlyphs.forward : context.termGlyphs.back,
          ),
          semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip
              .toLowerCase(),
          onPressed: () => Navigator.of(context).maybePop(),
        );
      }
    }
    final cap = maxCols;
    // The title line, and the body `before` the column and as wide as that.
    Widget screen({double before = 0, double after = 0}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ScreenColumn(
          inset: EdgeInsetsDirectional.only(start: before, end: after),
          child: TermTopBar(
            leading: lead,
            title: title,
            subtitle: subtitle,
            actions: actions,
          ),
        ),
        Expanded(
          // The bar has kept clear of the status bar.
          child: Builder(
            builder: (context) => MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: SingleChildScrollView(
                padding: EdgeInsetsDirectional.fromSTEB(
                  grid.cellWidth + before,
                  grid.lineHeight / 2,
                  grid.cellWidth + after,
                  grid.lineHeight / 2,
                ),
                child: cap == null
                    ? body
                    : Align(
                        alignment: AlignmentDirectional.topStart,
                        child: body,
                      ),
              ),
            ),
          ),
        ),
      ],
    );
    return RawStatusBarScrollToTop(
      child: RawAboveKeyboard(
        child: cap == null
            ? screen()
            : LayoutBuilder(
                builder: (context, room) {
                  final cell = grid.cellWidth;
                  final free = room.maxWidth - grid.cols(cap + 2);
                  if (free <= 0) return screen();
                  final direction = Directionality.of(context);
                  final x = alignment.resolve(direction).x;
                  final share =
                      (1 + (direction == TextDirection.ltr ? x : -x)) / 2;
                  // Whole cells before it keep the column on the grid.
                  final before = (free * share / cell).floor() * cell;
                  return screen(before: before, after: free - before);
                },
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(IntProperty('maxCols', maxCols, defaultValue: null));
  }
}

class _GroundWithRule extends CustomPainter {
  const _GroundWithRule({
    required this.ground,
    required this.rule,
    required this.stroke,
    this.top = false,
  });

  final Color ground;
  final Color rule;
  final double stroke;
  final bool top;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    final y = top ? stroke / 2 : size.height - stroke / 2;
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width, y),
      Paint()
        ..color = rule
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_GroundWithRule old) =>
      old.ground != ground ||
      old.rule != rule ||
      old.stroke != stroke ||
      old.top != top;
}

/// The app's pages in a bar at the bottom of a phone.
///
/// A [TermScaffold] shows it by itself.
///
/// ```dart
/// TermNavigationBar(
///   destinations: const [
///     TermNavigationDestination(label: Text('home')),
///     TermNavigationDestination(label: Text('runs')),
///   ],
///   selectedIndex: 0,
///   onDestinationSelected: (index) {},
/// )
/// ```
class TermNavigationBar extends StatelessWidget {
  /// A bar with [destinations].
  const TermNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The pages.
  final List<TermNavigationDestination> destinations;

  /// The open page.
  final int selectedIndex;

  /// Called with the page that is pressed.
  final ValueChanged<int>? onDestinationSelected;

  /// Its style, over [TermComponentThemes.navigationBar]. `backgroundColor` is
  /// that of the open page, `sideColor` that of the line above the bar.
  ///
  /// Doesn't use `alignment`. Also uses `iconSize`.
  final TermStyle? style;

  // The names grow with the reader's text to 1.3 times their size, as
  // Material's NavigationBar's labels do, so a phone's line keeps them.
  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: Builder(builder: _bar),
  );

  Widget _bar(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final height = grid.ceil(RawTapTargets.of(context).sizeOn()).height;
    final bar = RawStyleOf([style, theme.components.navigationBar], const {});
    // A name in a box the app made taller: in the middle of it.
    Widget centred(Widget name) => termSizes(bar)
        ? Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            child: name,
          )
        : name;
    // The bar's height: a finger's floor in whole lines, or the app's.
    final lines = termControlSize(
      bar,
      Size(0, height < grid.lineHeight ? grid.lineHeight : height),
    ).height;
    Widget face(
      int i,
      String text,
      Set<WidgetState> states, {
      int? lead,
      bool padded = true,
    }) => TermStateSprings(
      pressed: states.contains(WidgetState.pressed),
      focused: states.contains(WidgetState.focused),
      builder: (context, press, focus) => _OnCell(
        lead: lead == null ? null : grid.cols(lead),
        // The keyboard's focus: the cursor over the window, hollow
        // on the current one.
        child: _Inverse(
          // A choice is inverse video, and a terminal switches it at once.
          amount: i == selectedIndex ? 1 : 0,
          press: press,
          cursor: focus,
          chosen: i == selectedIndex,
          hovered: termHovered(states),
          fill: RawStyleOf([
            style,
            theme.components.navigationBar,
          ], states).backgroundColor,
          ink: RawStyleOf([
            style,
            theme.components.navigationBar,
          ], states).foregroundColor,
          shape: termOutlineOf(bar),
          side: termSideGiven(bar),
          child: SizedBox(
            height: termControlSize(bar, Size(0, grid.lineHeight)).height,
            child: Padding(
              padding: padded
                  ? bar.padding(Directionality.of(context)) ??
                        EdgeInsetsDirectional.symmetric(
                          horizontal: grid.cellWidth,
                        )
                  : EdgeInsets.zero,
              child: centred(
                DefaultTextStyle.merge(
                  style: bar.textStyle,
                  child: ExcludeSemantics(
                    child: termTextOf(destinations[i].label) != null
                        ? Text(
                            text,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.clip,
                          )
                        // A widget name: laid out as given, between the
                        // window's number (where it shows) and the mark.
                        : ClipRect(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  RegExp(r'^[^\s:]+:')
                                          .firstMatch(text)
                                          ?.group(0) ??
                                      '',
                                ),
                                Flexible(
                                  child: Builder(
                                    builder: (context) => termLabel(
                                      context,
                                      destinations[i].label,
                                      style: DefaultTextStyle.of(context).style,
                                      iconSize: bar.iconSize,
                                    ),
                                  ),
                                ),
                                Text(text.substring(text.length - 1)),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // In TermScaffold's shell, its destinations stand in the windows'
    // places: the shell presses them and gives them their keys.
    final shell = TermShellDestinations.maybeOf(context);
    Widget item(int i, String text, {int? lead, bool padded = true}) =>
        shell != null
        ? TermShellDestinationBuilder(
            builder: (context, states) =>
                face(i, text, states, lead: lead, padded: padded),
            child: shell[i],
          )
        : RawNavigationItem(
            index: i,
            child: RawButton(
              onPressed: onDestinationSelected == null
                  ? null
                  : () => onDestinationSelected!(i),
              selected: i == selectedIndex,
              semanticSelected: i == selectedIndex,
              semanticLabel: destinations[i].labelText,
              mouseCursor: termMouseCursor([
                style,
                TermTheme.of(context).components.navigationBar,
              ], enabled: onDestinationSelected != null),
              builder: (context, states, _) =>
                  face(i, text, states, lead: lead, padded: padded),
            ),
          );
    return RawNavigationGroup(
      mode: RawNavigationMode.bar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: CustomPaint(
        painter: _GroundWithRule(
          ground: theme.surface,
          rule: bar.sideColor ?? theme.rule,
          stroke: termStrokeWidth(theme, grid),
          top: true,
        ),
        child: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, c) {
              final n = destinations.length;
              // A window's number in the reader's digits, as its dates are.
              final l = RawWidgetsLocalizations.of(context);
              String number(int i) => termDigits(l, i + 1);
              String mark(int i) => i == selectedIndex ? '*' : ' ';
              // A window as a multiplexer lists it, its number and its name
              // (`1:home`); where the line can't hold them all so, its name
              // alone (`home`).
              // A widget name stands in its words' place: an icon's two cells
              // and the words a screen reader hears, kept whole.
              String nameOf(TermNavigationDestination d) =>
                  termTextOf(d.label) ?? '  ${d.semanticLabel ?? ''}';
              final numbered = [
                for (var i = 0; i < n; i++)
                  '${number(i)}:${nameOf(destinations[i])}',
              ];
              final named = [for (final d in destinations) nameOf(d)];
              // A slot's name with the current one's mark and a cell either
              // side, so a slot keeps its width whichever is current.
              List<double> wideOf(List<String> names) => [
                for (final name in names) grid.widthOf('$name*') + grid.cols(2),
              ];
              final cells = c.maxWidth.isFinite
                  ? grid.colsIn(c.maxWidth)
                  : null;
              // [spare] cells shared between the two ends and the names, so
              // every name starts on the character grid: as many between each
              // two names, as near an even share as leaves a cell at each end,
              // and what is left to the ends, the start's half the larger (the
              // last name's mark cell already stands blank at the end). So the
              // names keep one beat along the line, where an odd cell between
              // two of them read as a gap of its own, and the first never
              // stands against the screen's edge while there is a cell to
              // spare. Gap g stands before name g; gap n is the end's.
              List<int> gapsFor(int spare) {
                final even = (spare + n) ~/ (n + 1);
                final between = n < 2
                    ? 0
                    : math.min(even, math.max(0, spare - 2) ~/ (n - 1));
                final ends = spare - between * (n - 1);
                return [
                  ends - ends ~/ 2,
                  for (var g = 1; g < n; g++) between,
                  ends ~/ 2,
                ];
              }

              // A face of [text] and [pad] blank cells centred in a slot [slot]
              // cells wide, to half a cell, so it starts on the character grid.
              int lead(String text, int slot, {int pad = 2}) =>
                  (slot - grid.colsIn(grid.widthOf(text) + grid.cols(pad))) ~/
                  2;
              Widget? whole(List<String> names) {
                final wide = wideOf(names);
                // Equal cells, as Material's NavigationBar shares its width:
                // each name in the middle of an equal slot of whole cells (to
                // half a cell, so it starts on the character grid), the odd
                // cells at the two ends, so the names stand evenly along the
                // line whatever their lengths.
                if (cells != null && n > 0) {
                  final each = cells ~/ n;
                  if (wide.every((w) => w <= grid.cols(each) + 0.01)) {
                    final spare = cells - each * n;
                    return Row(
                      children: [
                        SizedBox(width: grid.cols(spare ~/ 2)),
                        for (var i = 0; i < n; i++)
                          SizedBox(
                            width: grid.cols(each),
                            height: lines,
                            child: item(
                              i,
                              '${names[i]}${mark(i)}',
                              lead: (each - grid.colsIn(wide[i])) ~/ 2,
                            ),
                          ),
                      ],
                    );
                  }
                }
                // Else from the start, a cell or more off each of the screen's
                // edges, so the current one's block never meets one.
                final sum = wide.fold(0.0, (a, w) => a + w);
                if (cells != null && sum + grid.cols(2) > c.maxWidth + 0.01) {
                  return null;
                }
                final gaps = gapsFor(
                  cells == null ? 0 : grid.colsIn(c.maxWidth - sum),
                );
                return Row(
                  children: [
                    for (var i = 0; i < n; i++) ...[
                      SizedBox(width: grid.cols(gaps[i])),
                      SizedBox(
                        width: wide[i],
                        height: lines,
                        child: item(i, '${names[i]}${mark(i)}'),
                      ),
                    ],
                  ],
                );
              }

              final fits = whole(numbered);
              if (fits != null) return fits;
              // Where the numbers and names don't fit, the names stand alone,
              // whole where the line holds them: each with a cell either side
              // (and the line a cell off each screen edge), else with the cell
              // after it alone and one at the line's start,
              // so the current one's block loses its blank edges but every
              // name still stands a cell from the next and from the screen's
              // edge. Where they still don't fit, the longest are cut first, to
              // one width of whole cells, and the cells left over go to the cut
              // names nearest whole. A cut one ends in "…" after a whole
              // letter. Every slot stays a finger's width where the line has
              // room, and the line stays one line, as Material's NavigationBar
              // never takes two.
              final line = cells!;
              final finger = grid.colsIn(
                grid.ceil(RawTapTargets.of(context).sizeOn()).width,
              );
              List<int> wantFor(int pad) => [
                for (final name in named)
                  math.max(grid.colsIn(grid.widthOf('$name*')) + pad, finger),
              ];
              var pad = 2;
              var want = wantFor(pad);
              var room = line;
              if (want.fold(0, (a, w) => a + w) + 2 > room) {
                pad = 1;
                want = wantFor(pad);
                room = line - 1;
              }
              int total(int cap) =>
                  want.fold(0, (a, w) => a + math.min(w, cap));
              var cap = want.fold(0, math.max);
              while (cap > 0 && total(cap) > room) {
                cap--;
              }
              final take = [for (final w in want) math.min(w, cap)];
              var left = room - total(cap);
              final cut = [
                for (var i = 0; i < n; i++)
                  if (want[i] > cap) i,
              ]..sort((a, b) => want[a] != want[b] ? want[a] - want[b] : a - b);
              for (final i in cut) {
                if (left == 0) break;
                take[i]++;
                left--;
              }
              final gaps = gapsFor(left);
              if (pad == 1) gaps[0]++;
              return Row(
                children: [
                  for (var i = 0; i < n; i++) ...[
                    SizedBox(width: grid.cols(gaps[i])),
                    SizedBox(
                      width: grid.cols(take[i]),
                      height: lines,
                      child: Builder(
                        builder: (context) {
                          final text =
                              '${_cutTo(grid, named[i], take[i] - 1 - pad)}'
                              '${mark(i)}';
                          return item(
                            i,
                            text,
                            padded: pad == 2,
                            lead: lead(text, take[i], pad: pad),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              );
            },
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

// [name] in at most [cells] cells of [grid]: whole where it fits, else its
// first letters and "…", cut after a whole character (never inside one, nor
// after a space).
String _cutTo(TermGrid grid, String name, int cells) {
  final room = grid.cols(cells) + 0.01;
  if (grid.widthOf(name) <= room) return name;
  if (cells < 1) return '';
  var kept = '';
  for (final letter in name.characters.toList()) {
    if (grid.widthOf('$kept$letter…') > room) break;
    kept += letter;
  }
  return '${kept.trimRight()}…';
}

/// The app's pages in a pane at the side of a wide window.
///
/// A [TermScaffold] shows it by itself.
///
/// ```dart
/// TermSideBar(
///   title: Text('slipway'),
///   destinations: destinations,
///   selectedIndex: 0,
///   onDestinationSelected: (index) {},
/// )
/// ```
class TermSideBar extends StatelessWidget {
  /// A side bar with [destinations].
  const TermSideBar({
    super.key,
    this.title,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.children = const [],
    this.style,
  });

  /// Its style, over [TermComponentThemes.sideBar]. `backgroundColor` is that
  /// of the open page, `sideColor` that of the frame.
  ///
  /// Doesn't use `alignment`. Also uses `iconSize` and `shadows`.
  final TermStyle? style;

  /// The title in the frame.
  final Widget? title;

  /// The pages.
  final List<TermNavigationDestination> destinations;

  /// The open page.
  final int selectedIndex;

  /// Called with the page that is pressed.
  final ValueChanged<int>? onDestinationSelected;

  /// What is below the pages, such as a list of projects.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final layered = TermStyle.layered([style, theme.components.sideBar]);
    // In TermScaffold's shell, its destinations stand in the rows' places:
    // the shell presses them and gives them their keys; each row paints in
    // the shell's states.
    final shell = TermShellDestinations.maybeOf(context);
    // 26 cells wide, as the scaffold stands it, and always a strip of the
    // page left to press on; a parent that sets a width wins.
    final grid = theme.grid;
    final cells = math.min(
      26,
      grid.colsIn(math.max(0, MediaQuery.widthOf(context) - 56)),
    );
    Widget row(int i, {required bool pressable}) => TermListTile(
      leading: destinations[i].glyph == null
          ? null
          : ExcludeSemantics(child: destinations[i].glyph!),
      title: destinations[i].label,
      trailing: destinations[i].shortcut != null && termKeysShown(context)
          ? TermKey.of(destinations[i].shortcut!)
          : destinations[i].badge == null
          ? null
          : Text(destinations[i].badge!, style: theme.dimStyle),
      selected: i == selectedIndex,
      // Each row: the bar's fill and ink, its padding, words and size.
      style: TermStyle(
        backgroundColor: layered.backgroundColor,
        foregroundColor: layered.foregroundColor,
        padding: layered.padding,
        textStyle: layered.textStyle,
        iconSize: layered.iconSize,
        mouseCursor: layered.mouseCursor,
        minimumSize: layered.minimumSize,
        maximumSize: layered.maximumSize,
        fixedSize: layered.fixedSize,
      ),
      onTap: !pressable || onDestinationSelected == null
          ? null
          : () => onDestinationSelected!(i),
    );
    return RawNavigationGroup(
      mode: RawNavigationMode.sidebar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: RawNavigationSafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: grid.cols(cells)),
          child: TermPane(
            title: title,
            padding: EdgeInsets.zero,
            // The frame: the bar's line, outline and shadows.
            style: TermStyle(
              sideColor: layered.sideColor,
              side: layered.side,
              shape: layered.shape,
              borderRadius: layered.borderRadius,
              corners: layered.corners,
              shadows: layered.shadows,
            ),
            // Places past the bottom of a short window scroll; the frame stays.
            child: SingleChildScrollView(
              primary: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < destinations.length; i++)
                    if (shell != null)
                      TermShellDestinationBuilder(
                        builder: (context, states) => TermPressableStates(
                          states: states,
                          child: row(i, pressable: false),
                        ),
                        child: shell[i],
                      )
                    else
                      RawNavigationItem(
                        index: i,
                        child: row(i, pressable: true),
                      ),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// A text in a [TermStatusLine].
@immutable
class TermStatusSegment {
  /// A segment that says [text].
  const TermStatusSegment(this.text, {this.color, this.semanticLabel});

  /// Its text.
  final String text;

  /// Its colour; null takes that of secondary text.
  final Color? color;

  /// The name for a screen reader; null reads the [text].
  final String? semanticLabel;
}

/// The line at the bottom of a page, with what is going on and the shortcuts.
///
/// ```dart
/// const TermStatusLine(
///   mode: Text('RUNS'),
///   segments: [TermStatusSegment('atlas-api'), TermStatusSegment('\u{E0A0} main')],
///   keys: [(keys: '^K', label: 'palette')],
/// )
/// ```
class TermStatusLine extends StatelessWidget {
  /// A status line.
  const TermStatusLine({
    super.key,
    this.mode,
    this.segments = const [],
    this.keys = const [],
    this.style,
  });

  /// Its style, over [TermComponentThemes.statusLine].
  ///
  /// Doesn't use `sideColor`, `side`, `shape`, `borderRadius`, `corners` and
  /// `mouseCursor`.
  final TermStyle? style;

  /// A short text on the accent colour at its start, such as the name of the
  /// page.
  final Widget? mode;

  /// What is going on, such as the project and the branch.
  final List<TermStatusSegment> segments;

  /// The shortcuts and what they do, at its end.
  final List<({String keys, String label})> keys;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final own = RawStyleOf([style, theme.components.statusLine], const {});
    final line = ColoredBox(
      color: own.backgroundColor ?? theme.surface,
      child: SizedBox(
        height: termControlSize(own, Size(0, grid.lineHeight)).height,
        child: Row(
          children: [
            if (mode != null)
              ColoredBox(
                color: theme.accent,
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(horizontal: cw),
                  child: termLabel(
                    context,
                    mode!,
                    maxLines: 1,
                    softWrap: false,
                    style: theme.boldStyle
                        .merge(own.textStyle)
                        .copyWith(color: theme.onAccent),
                  ),
                ),
              ),
            // The segments that fit, whole, from the first: on a short
            // line the last ones go, as a multiplexer drops its right side,
            // rather than one cut through a character.
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) {
                  var room = c.maxWidth;
                  final shown = <TermStatusSegment>[];
                  for (final segment in segments) {
                    final w = cw + grid.widthOf(segment.text);
                    if (w > room + 0.5) break;
                    room -= w;
                    shown.add(segment);
                  }
                  // Measured on cells; where a face draws a glyph wider
                  // than its cell (a fallback for the branch mark), the
                  // line's end cuts it rather than overflowing.
                  return UnconstrainedBox(
                    alignment: AlignmentDirectional.centerStart,
                    constrainedAxis: Axis.vertical,
                    clipBehavior: Clip.hardEdge,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final segment in shown) ...[
                          SizedBox(width: cw),
                          Semantics(
                            label: segment.semanticLabel,
                            excludeSemantics: segment.semanticLabel != null,
                            child: Text(
                              segment.text,
                              maxLines: 1,
                              softWrap: false,
                              style: theme.textStyle
                                  .merge(own.textStyle)
                                  .copyWith(
                                    color:
                                        segment.color ??
                                        own.foregroundColor ??
                                        theme.dim,
                                  ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            if (termKeysShown(context))
              for (final key in keys) ...[
                SizedBox(width: cw),
                Text(
                  key.keys,
                  maxLines: 1,
                  softWrap: false,
                  textDirection: TextDirection.ltr,
                  style: theme.boldStyle.merge(own.textStyle),
                ),
                SizedBox(width: cw),
                Text(
                  key.label,
                  maxLines: 1,
                  softWrap: false,
                  style: theme.dimStyle.merge(own.textStyle),
                ),
              ],
            SizedBox(width: cw),
          ],
        ),
      ),
    );
    final inset = own.padding(Directionality.of(context));
    return termSized(
      own,
      inset == null
          ? line
          : ColoredBox(
              color: own.backgroundColor ?? theme.surface,
              child: Padding(padding: inset, child: line),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Widget>('mode', mode, defaultValue: null),
    );
  }
}

/// Marks a row that scrolls sideways with "‹" or "›" where there is more.
class _MarkedScroll extends StatefulWidget {
  const _MarkedScroll({required this.child});

  final Widget child;

  @override
  State<_MarkedScroll> createState() => _MarkedScrollState();
}

class _MarkedScrollState extends State<_MarkedScroll> {
  bool _before = false;
  bool _after = false;

  bool _seen(ScrollMetrics m) {
    // A scroll can end while the strip is laid out, as when its tabs go in the
    // middle of a fling: no build may be asked for then, and the notice of its
    // new size, which follows, says the same.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      return false;
    }
    final before = m.extentBefore > 0.5;
    final after = m.extentAfter > 0.5;
    if (before != _before || after != _after) {
      setState(() {
        _before = before;
        _after = after;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    Widget mark(String glyph) => ExcludeSemantics(
      child: ColoredBox(
        color: theme.background,
        child: SizedBox(
          width: grid.cols(2),
          child: Center(
            child: termLabel(context, Text(glyph), style: theme.dimStyle),
          ),
        ),
      ),
    );
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _seen(n.metrics),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) => _seen(n.metrics),
        child: Stack(
          children: [
            widget.child,
            if (_before)
              PositionedDirectional(
                start: 0,
                top: 0,
                bottom: 0,
                child: mark(context.termGlyphs.chevronStart),
              ),
            if (_after)
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                child: mark(context.termGlyphs.chevronEnd),
              ),
          ],
        ),
      ),
    );
  }
}

// [child] in the middle of the slot, or, given [lead], that far in from its
// start, so it starts on a whole cell.
class _OnCell extends StatelessWidget {
  const _OnCell({required this.lead, required this.child});

  final double? lead;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final lead = this.lead;
    if (lead == null) return Center(child: child);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: lead),
        child: child,
      ),
    );
  }
}
