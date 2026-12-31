import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../parts/corners.dart';
import '../parts/face.dart';
import '../parts/shell_faces.dart';
import '../parts/state_face.dart';
import '../theme.dart';
import '../parts/end_glyph.dart';
import '../style.dart';
import '../parts/styled.dart';

/// A destination of a [LedgerNavBar], a [LedgerSideBar] or a [LedgerAppShell].
///
/// ```dart
/// LedgerNavItem(Icon(LucideIcons.chartPie), 'Spending', key: ValueKey('open-spending'))
/// ```
@immutable
class LedgerNavItem {
  /// A destination with [icon] and [label].
  const LedgerNavItem(this.icon, this.label, {this.selectedIcon, this.key})
    : actionLabel = null;

  /// The main action among the destinations, shown as a round button in the tab
  /// bar and as a button called [actionLabel] in the sidebar.
  ///
  /// ```dart
  /// LedgerNavItem.action(Icon(LucideIcons.arrowRightLeft), 'Move', actionLabel: 'Move money')
  /// ```
  const LedgerNavItem.action(
    this.icon,
    this.label, {
    required String this.actionLabel,
    this.key,
  }) : selectedIcon = null;

  /// Its icon, usually an `Icon`.
  final Widget icon;

  /// Its label.
  final String label;

  /// The icon while it is selected; null keeps [icon].
  final Widget? selectedIcon;

  /// The key of the widget that is pressed.
  final Key? key;

  /// What the button in the sidebar says when this is the main action.
  final String? actionLabel;
}

/// The main action of an app that isn't one of its destinations, such as adding
/// an entry.
///
/// Give it a [label]: a phone shows only the icon.
///
/// ```dart
/// LedgerShellAction(
///   icon: Icon(LucideIcons.plus),
///   label: 'Add an entry',
///   onPressed: (context) => Navigator.of(context).push(entryRoute()),
/// )
/// ```
@immutable
class LedgerShellAction {
  /// An action with [icon] and [onPressed].
  const LedgerShellAction({
    required this.icon,
    required this.onPressed,
    this.label,
    @Deprecated(
      'The action is always in the accent colour. This has no effect. '
      'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
    )
    this.accent = true,
    this.key,
  });

  /// Its icon.
  final Widget icon;

  /// Called when pressed, with a context below the app's navigator.
  final void Function(BuildContext context) onPressed;

  /// Its name for a screen reader, and its label in the sidebar.
  final String? label;

  /// Has no effect: the action is always in the accent colour.
  @Deprecated(
    'The action is always in the accent colour. This has no effect. '
    'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
  )
  final bool accent;

  /// The key of the widget that is pressed.
  final Key? key;
}

/// The tab bar at the bottom of a phone.
///
/// With five [items], the middle one is a round button for the main action,
/// unless [raised] is false. A [LedgerAppShell] has a tab bar already.
///
/// ```dart
/// LedgerNavBar(items: tabs, selectedIndex: 0, onDestinationSelected: select)
/// ```
class LedgerNavBar extends StatelessWidget {
  /// A tab bar of [items].
  const LedgerNavBar({
    required this.items,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.raised = true,
    this.action,
    this.accessory,
    this.style,
    super.key,
  });

  /// The destinations.
  final List<LedgerNavItem> items;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination that is pressed.
  final ValueChanged<int> onDestinationSelected;

  /// Whether the middle one of five destinations is a round button.
  final bool raised;

  /// The main action, as a round button in the middle.
  final LedgerShellAction? action;

  /// A widget that floats above the bar.
  final Widget? accessory;

  /// The index of the destination that is a round button; null for none.
  static int? discTab(int count, {required bool action, bool raised = true}) =>
      raised && !action && count == 5 ? 2 : null;

  /// The index at which an [action] is put among [count] destinations.
  static int discAction(int count) => count ~/ 2;

  /// Whether a bar with [count] destinations has a round button.
  static bool hasDisc(int count, {required bool action, bool raised = true}) =>
      action || discTab(count, action: false, raised: raised) != null;

  /// The height of one destination at the text size of [context].
  static double columnIn(
    BuildContext context, {
    required bool disc,
    int lines = 1,
    TextScaler? scaler,
  }) {
    final tab = context.ledgerTheme.tab;
    final line =
        (scaler ?? MediaQuery.textScalerOf(context)).scale(tab.fontSize!) *
        tab.height! *
        lines;
    return (disc
            ? LedgerChromeMetrics.disc +
                  LedgerChromeMetrics.tabGap -
                  LedgerChromeMetrics.discSink
            : LedgerChromeMetrics.tabGlyph + LedgerChromeMetrics.tabGap) +
        line +
        (LedgerChromeMetrics.tabGap - LedgerChromeMetrics.tickLift) +
        LedgerChromeMetrics.tick;
  }

  /// The height of a bar with [count] destinations, over a device's bottom
  /// inset of [inset].
  ///
  /// [labels] and [width] are needed to count a second line of a label at a
  /// large text size.
  static double bandIn(
    BuildContext context, {
    required double inset,
    required int count,
    required bool action,
    bool raised = true,
    List<String> labels = const [],
    double? width,
  }) {
    final disc = hasDisc(count, action: action, raised: raised);
    final cells = count + (action ? 1 : 0);
    final names = labels.isEmpty || cells == 0
        ? null
        : _names(
            context,
            labels,
            ((width ?? MediaQuery.widthOf(context)) -
                    2 * LedgerChromeMetrics.tabBarSide) /
                cells,
          );
    final column = names == null || names.lines == 1
        ? columnIn(context, disc: disc)
        : columnIn(
            context,
            disc: disc,
            lines: names.lines,
            scaler: names.scaler,
          );
    return math.max(heightIn(inset), _rule + column);
  }

  /// The height of the bar at the normal text size, over a device's bottom
  /// inset of [inset].
  static double heightIn(double inset) =>
      LedgerChromeMetrics.tabBarHeight -
      LedgerChromeMetrics.tabBarFoot +
      math.max(LedgerChromeMetrics.tabBarFoot, inset);

  /// The line above the bar.
  static const double _rule = 1;

  /// The text size of the labels, and on how many lines they are.
  static ({TextScaler scaler, int lines}) _names(
    BuildContext context,
    List<String> labels,
    double column,
  ) {
    final scaler = MediaQuery.textScalerOf(context);
    if (!column.isFinite || column <= 0) return (scaler: scaler, lines: 1);
    final style = context.ledgerTheme.tab;
    final room = column - scaler.scale(_Tab._nameGap);
    if (room <= 0) return (scaler: scaler, lines: 1);
    double width(String words) {
      final painter = TextPainter(
        text: TextSpan(text: words, style: style),
        textScaler: scaler,
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      return w;
    }

    var whole = 0.0;
    var broken = 0.0;
    for (final label in labels) {
      final w = width(label);
      whole = math.max(whole, w);
      final words = label.split(' ').where((w) => w.isNotEmpty).toList();
      broken = math.max(
        broken,
        w <= room || words.length < 2 ? w : words.map(width).reduce(math.max),
      );
    }
    if (whole <= room) return (scaler: scaler, lines: 1);
    if (broken < whole) {
      // A hair under the room, so a word set at the shrunk size never
      // breaks within itself.
      final fit = broken <= room ? 1.0 : (room - _wordSlack) / broken;
      return (scaler: fit >= 1 ? scaler : _ShrunkScaler(scaler, fit), lines: 2);
    }
    return (scaler: _ShrunkScaler(scaler, room / whole), lines: 1);
  }

  static const double _wordSlack = 1;

  /// Its style, over [LedgerComponentThemes.navBar].
  ///
  /// Doesn't use `overlayColor`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerNavItem>('items', items))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(FlagProperty('raised', value: raised, ifFalse: 'none raised'))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        DiagnosticsProperty<LedgerShellAction>(
          'action',
          action,
          defaultValue: null,
        ),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final inset = MediaQuery.paddingOf(context).bottom;
    final act = action;
    final disc = discTab(items.length, action: act != null, raised: raised);
    // Under [LedgerAppShell] ui_core's shell presses the tabs (one
    // tab stop, the arrows along them, a tab bar to a screen reader) and
    // the bar paints them.
    final built = LedgerShellDestinations.maybeOf(context);
    final so = LedgerStyleOf([style, t.components.navBar], const {});
    // A destination's key stands on what takes its press: the tab's own, or
    // the shell's press round the face it paints.
    _Tab tab(int i, {Set<WidgetState>? states}) => _Tab(
      key: states == null ? items[i].key : null,
      icon: i == selectedIndex
          ? (items[i].selectedIcon ?? items[i].icon)
          : items[i].icon,
      label: items[i].label,
      selected: i == selectedIndex,
      disc: i == disc,
      states: states,
      onTap: states != null ? null : () => onDestinationSelected(i),
      style: style,
    );
    final cells = <Widget>[
      for (var i = 0; i < items.length; i++)
        if (built != null && i < built.length)
          KeyedSubtree(key: items[i].key, child: built[i])
        else
          RawNavigationItem(index: i, child: tab(i)),
    ];
    if (act != null) {
      final press = _Tab(
        key: act.key,
        icon: act.icon,
        label: act.label ?? '',
        selected: false,
        disc: true,
        onTap: () => act.onPressed(context),
        style: style,
      );
      cells.insert(
        discAction(items.length),
        // ui_core's tab bar holds tabs alone: the frame speaks the act
        // beside it.
        built == null ? press : ExcludeSemantics(child: press),
      );
    }
    final ground = DecoratedBox(
      decoration: RawBoxDecoration(
        color: so.backgroundColor ?? t.tabBarFill,
        borderRadius: ledgerGivesCorners(so)
            ? ledgerRadius(t, so, RawCorner.none)
            : null,
        border: Border(
          top: so.side ?? BorderSide(color: so.sideColor ?? t.border),
        ),
        boxShadow: so.lift(null),
      ),
    );
    final height = heightIn(inset);
    final foot = math.max(LedgerChromeMetrics.tabBarFoot, inset);
    // Ledger's grid hangs its one row from under the rule: the row is
    // as tall as its tallest column (the disc's 76) and never shorter than
    // the room over the foot (61), and every column stands at the row's
    // foot. The disc's column so fills the bar from the rule, and the row
    // runs 15 into the 22 foot, the tabs ending 7 over the bar's foot. The
    // bar grows only where a larger text scale makes the row taller than
    // all of it.
    final bar = Stack(
      children: [
        Positioned.fill(child: ground),
        ConstrainedBox(
          constraints: so.sized(BoxConstraints(minHeight: height)),
          child: Padding(
            padding:
                so.padding(Directionality.of(context)) ??
                const EdgeInsets.fromLTRB(
                  LedgerChromeMetrics.tabBarSide,
                  _rule,
                  LedgerChromeMetrics.tabBarSide,
                  0,
                ),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: height - _rule - foot),
                // A name wider than its column at a large text size sets
                // smaller on its one line rather than lose its end; every
                // name sets at the size the widest needs, so the bar's
                // names stay one size (each shrinking to its own column
                // read as five sizes of type).
                child: LayoutBuilder(
                  builder: (context, row) {
                    final names = _names(context, [
                      for (final item in items) item.label,
                      ?act?.label,
                    ], row.maxWidth / cells.length);
                    return MediaQuery(
                      data: MediaQuery.of(context)
                          .copyWith(textScaler: names.scaler),
                      child: _NameLines(
                        lines: names.lines,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (final cell in cells) Expanded(child: cell),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LedgerChromeMetrics.accessoryGap,
      children: [
        ?accessory,
        if (built != null)
          bar
        else
          RawNavigationGroup(
            mode: RawNavigationMode.bar,
            selectedIndex: selectedIndex,
            count: items.length,
            child: bar,
          ),
      ],
    );
    if (built != null) {
      // ui_core's tab bar holds the tabs alone.
      return LedgerDestinationFaces(
        paint: (context, i, states) => tab(i, states: states),
        child: column,
      );
    }
    return Semantics(container: true, explicitChildNodes: true, child: column);
  }
}

/// A destination of the tab bar.
class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.disc,
    this.onTap,
    this.states,
    this.style,
    super.key,
  });

  final Widget icon;
  final String label;
  final bool selected;
  final bool disc;

  // The bar's style, over `components.navBar`: the tab's ink, words and
  // glyph.
  final LedgerStyle? style;

  /// Called when pressed; null where a [LedgerAppShell] handles the press.
  final VoidCallback? onTap;

  /// The states given by a [LedgerAppShell].
  final Set<WidgetState>? states;

  // The least room between two tabs' names.
  static const double _nameGap = 4;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf(
      [style, t.components.navBar],
      {...?states, if (selected) WidgetState.selected},
    );
    final ink =
        so.foregroundColor ??
        (selected || disc ? t.textPrimary : t.textTertiary);
    final glyph = so.iconSize ?? LedgerChromeMetrics.tabGlyph;
    final Widget? mark;
    if (disc) {
      const d = LedgerChromeMetrics.disc;
      mark = Padding(
        // The disc stands 2 into the gap under it.
        padding: const EdgeInsets.only(
          bottom: LedgerChromeMetrics.tabGap - LedgerChromeMetrics.discSink,
        ),
        child: Container(
          width: d,
          height: d,
          decoration: RawBoxDecoration(
            shape: BoxShape.circle,
            color: t.accent,
            // The paper ring round the disc, over any drop a theme gives it
            // (Ledger's own give none), as CSS draws its first shadow
            // topmost (a BoxDecoration paints its last).
            boxShadow: [
              ...t.discShadow,
              BoxShadow(
                color: t.discRing,
                spreadRadius: LedgerChromeMetrics.discRing,
              ),
            ],
          ),
          child: ledgerIcon(context, icon, size: glyph, color: t.onAccent),
        ),
      );
    } else {
      mark = null;
    }
    // The chosen tab's ink and its green tick land at once, in the frame its
    // page does: a selection never trails the page it names.
    final face = LedgerSurface(
      duration: Duration.zero,
      style: LedgerSurfaceStyle(
        foregroundColor: ink,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? t.accent : null,
        ),
      ),
      builder: (context, s, _) => Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          mark ??
              Padding(
                padding: const EdgeInsets.only(
                  bottom: LedgerChromeMetrics.tabGap,
                ),
                child: ledgerIcon(
                  context,
                  icon,
                  size: glyph,
                  color: s.foregroundColor,
                ),
              ),
          // A name wider than its column at a large text size breaks
          // between its words ([_NameLines]) or sets smaller on its one
          // line rather than lose its end, never closer than [_nameGap] to
          // its neighbour's (a gap that grows with the words, as a word
          // space does).
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.textScalerOf(context).scale(_nameGap) / 2,
            ),
            child: _NameLines.of(context) > 1
                ? RawWholeLetters(
                    child: Text(
                      label,
                      maxLines: _NameLines.of(context),
                      textAlign: TextAlign.center,
                      style: so.textStyleIn(t.tab, s.foregroundColor),
                    ),
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      textAlign: TextAlign.center,
                      style: so.textStyleIn(t.tab, s.foregroundColor),
                    ),
                  ),
          ),
          // The tick stands 2 up into the 6 under the name.
          const SizedBox(
            height: LedgerChromeMetrics.tabGap - LedgerChromeMetrics.tickLift,
          ),
          Container(
            width: LedgerChromeMetrics.tick,
            height: LedgerChromeMetrics.tick,
            decoration: s.decoration,
          ),
        ],
      ),
    );
    // A mouse lays nothing round a place's name, but the disc is a button.
    // Held, a tab's glyph and name deepen and its paper takes the ink; the
    // disc's green deepens as the primary act's does, its name under it
    // left on the bar's paper.
    final shell = states;
    if (shell != null) {
      return LedgerStateSurface(
        states: disc ? shell : shell.difference({WidgetState.hovered}),
        borderRadius: ledgerStep(t, RawCorner.small),
        showsOverlay: !disc,
        child: face,
      );
    }
    return RawButton(
      onPressed: onTap,
      semanticSelected: selected,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, child) => LedgerStateSurface(
        states: disc ? states : states.difference({WidgetState.hovered}),
        borderRadius: ledgerStep(t, RawCorner.small),
        showsOverlay: !disc,
        child: child!,
      ),
      child: face,
    );
  }
}

/// How many lines a label can have.
class _NameLines extends InheritedWidget {
  const _NameLines({required this.lines, required super.child});

  final int lines;

  static int of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NameLines>()?.lines ?? 1;

  @override
  bool updateShouldNotify(_NameLines old) => old.lines != lines;
}

/// [base], multiplied by [factor].
@immutable
class _ShrunkScaler extends TextScaler {
  const _ShrunkScaler(this.base, this.factor);

  final TextScaler base;
  final double factor;

  @override
  double scale(double fontSize) => base.scale(fontSize) * factor;

  @override
  // ignore: deprecated_member_use, TextScaler requires it.
  double get textScaleFactor => base.textScaleFactor * factor;

  @override
  bool operator ==(Object other) =>
      other is _ShrunkScaler && other.base == base && other.factor == factor;

  @override
  int get hashCode => Object.hash(base, factor);
}
