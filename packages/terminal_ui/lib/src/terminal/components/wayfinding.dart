/// Where you are and how to move on: a path, pages, page dots, a run of
/// steps, a menubar, a rail of numbered destinations, and the shell that
/// picks the bar, the rail or the side pane by the screen's width.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/digits.dart';
import '../primitives/menu_marks.dart';
import '../primitives/shell_face.dart';
import '../primitives/control.dart';
import '../primitives/menu.dart';
import '../primitives/style_slots.dart';
import '../primitives/words.dart';
import '../primitives/pointer.dart';
import '../style.dart';
import '../theme.dart';
import '../localizations.dart';
import 'button.dart';
import 'key_hint.dart';
import 'navigation.dart';
import 'pane.dart';

/// One step of a [TermBreadcrumb]: its text, and where pressing it goes
/// (null for the last, where you are).
typedef TermCrumb = ({String label, VoidCallback? onPressed});

/// Where you are, as a path: `~ / atlas-api / runs / #1482`, a cell either
/// side of each `/`, each step back a link, the last one bold, where you
/// are. It reads left to right in any
/// app, as a path does.
///
/// ```dart
/// TermBreadcrumb(crumbs: [
///   (label: '~', onPressed: goHome),
///   (label: 'atlas-api', onPressed: openProject),
///   (label: '#1482', onPressed: null),
/// ])
/// ```
class TermBreadcrumb extends StatelessWidget {
  /// A path through [crumbs].
  const TermBreadcrumb({super.key, required this.crumbs, this.style});

  /// The steps, from the root.
  final List<TermCrumb> crumbs;

  /// Overrides, over the theme's [TermComponentThemes.breadcrumb]:
  /// `foreground` (the steps back) and `edge` (the `/` between them).
  ///
  /// Reads only `foreground`, `edge`, `textStyle`, `mouseCursor` and
  /// `tapTargetSize`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final rest = RawStyleOf([style, theme.components.breadcrumb], const {});
    return Semantics(
      container: true,
      label: TermLocalizations.of(context).breadcrumbLabel,
      explicitChildNodes: true,
      child: Directionality(
        textDirection: TextDirection.ltr,
        // A cell either side of each '/': a short crumb's target, wider
        // than its words, takes the cells round it rather than pushing one
        // neighbour away.
        child: RawChipGroup(
          spacing: context.termGrid.cellWidth,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (i, crumb) in crumbs.indexed) ...[
              if (i > 0)
                ExcludeSemantics(
                  child: Text(
                    '/',
                    style: theme.textStyle
                        .merge(rest.textStyle)
                        .copyWith(color: rest.sideColor ?? theme.rule),
                  ),
                ),
              if (i == crumbs.length - 1 || crumb.onPressed == null)
                Semantics(
                  label: crumb.label,
                  excludeSemantics: true,
                  child: Text(
                    crumb.label,
                    style: theme.boldStyle.merge(rest.textStyle),
                  ),
                )
              else
                TermTapTarget(
                  size: rest.tapTargetSize,
                  child: RawButton(
                    onPressed: crumb.onPressed,
                    role: RawButtonRole.link,
                    semanticLabel: crumb.label,
                    excludeSemantics: true,
                    mouseCursor: termMouseCursor([
                      style,
                      TermTheme.of(context).components.breadcrumb,
                    ], enabled: crumb.onPressed != null),
                    builder: (context, states, _) {
                      final own = RawStyleOf([
                        style,
                        theme.components.breadcrumb,
                      ], states);
                      // A press: the crumb in inverse video. The keyboard's
                      // focus: the cursor behind it, half a cell past it.
                      final lit = states.contains(WidgetState.pressed);
                      final focused =
                          !lit && states.contains(WidgetState.focused);
                      final ink = own.foregroundColor ?? theme.accent;
                      // A crumb's words are the accent's already: under the
                      // pointer they take the text's own colour, underlined
                      // as a link's are.
                      final over = termHovered(states) && !lit && !focused;
                      final words = lit
                          ? theme.background
                          : focused
                          ? theme.onAccent
                          : over
                          ? own.foregroundColor ?? theme.foreground
                          : ink;
                      return TermCursorSpan(
                        focus: focused ? 1 : 0,
                        child: ColoredBox(
                          color: lit ? ink : const Color(0x00000000),
                          child: Text(
                            crumb.label,
                            style: theme.textStyle
                                .merge(rest.textStyle)
                                .copyWith(
                                  color: words,
                                  decoration: over
                                      ? TextDecoration.underline
                                      : null,
                                  decorationColor: words,
                                ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('crumbs', crumbs.length));
  }
}

/// Pages, as a pager prints them: `‹  1 … 4 [5] 6 … 21  ›`, the page you
/// are on in inverse video, a gap for the pages between; where the line is
/// short, `‹ 5/21 ›`. A screen reader hears each page's number and which is
/// current.
///
/// ```dart
/// TermPagination(page: 5, pageCount: 21, onChanged: (p) => setState(() => page = p))
/// ```
class TermPagination extends StatelessWidget {
  /// Pages 1 to [pageCount], on [page].
  const TermPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onChanged,
    this.style,
  }) : assert(pageCount >= 1),
       assert(page >= 1 && page <= pageCount);

  /// The page you are on, from 1.
  final int page;

  /// How many pages.
  final int pageCount;

  /// Called with the page chosen; null disables it.
  final ValueChanged<int>? onChanged;

  /// Overrides, over the theme's [TermComponentThemes.pagination]: `fill`
  /// (the current page) and `foreground` (the numbers).
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle`, `iconSize`, `mouseCursor` and `tapTargetSize`.
  final TermStyle? style;

  List<int?> _shown() {
    final out = <int?>[];
    int? last;
    for (var p = 1; p <= pageCount; p++) {
      final keep = p == 1 || p == pageCount || (p - page).abs() <= 1;
      if (!keep) continue;
      if (last != null && p - last > 1) out.add(null);
      out.add(p);
      last = p;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final words = TermLocalizations.of(context);
    final grid = context.termGrid;
    final go = onChanged;
    final prev = go != null && page > 1 ? () => go(page - 1) : null;
    final next = go != null && page < pageCount ? () => go(page + 1) : null;
    final rest = RawStyleOf([style, theme.components.pagination], const {});
    return LayoutBuilder(
      builder: (context, c) {
        // Every page a target a finger can hit (or a pointer's line): when
        // the row of them would not fit, the count stands in for them.
        final floor = termMinTapTargetSize(context).width;
        double slot(int? p) => p == null
            ? grid.cols(3)
            : math.max(floor, grid.cols('$p'.length + 3));
        final needed =
            2 * math.max(floor, grid.cols(3)) +
            _shown().fold(0.0, (sum, p) => sum + slot(p));
        final narrow = c.maxWidth.isFinite && needed > c.maxWidth;
        return Semantics(
          container: true,
          label: words.paginationLabel,
          explicitChildNodes: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TermIconButton(
                // To the start, as it reads: right to left, the end glyph.
                glyph: Text(
                  Directionality.of(context) == TextDirection.rtl
                      ? context.termGlyphs.chevronEnd
                      : context.termGlyphs.chevronStart,
                ),
                semanticLabel: words.previousPageLabel,
                onPressed: prev,
              ),
              if (narrow)
                Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: grid.cellWidth,
                  ),
                  child: Text(
                    '$page/$pageCount',
                    semanticsLabel: words.pagePositionLabel(page, pageCount),
                  ),
                )
              else
                for (final p in _shown())
                  if (p == null)
                    SizedBox(
                      width: grid.cols(3),
                      height: grid.lineHeight,
                      child: Center(
                        child: ExcludeSemantics(
                          child: Text(
                            context.termGlyphs.more,
                            style: theme.dimStyle.merge(rest.textStyle),
                          ),
                        ),
                      ),
                    )
                  else
                    TermTapTarget(
                      size: rest.tapTargetSize,
                      child: RawButton(
                        onPressed: go == null
                            ? null
                            : p == page
                            ? () {}
                            : () => go(p),
                        selected: p == page,
                        semanticSelected: p == page,
                        semanticLabel: words.pageLabel(p),
                        excludeSemantics: true,
                        // The page open now is a key among the others, not
                        // one turned off: a screen reader hears it as the
                        // current page, it takes focus and the click as they
                        // do, and a press on it keeps the page where it is.
                        mouseCursor: termMouseCursor([
                          style,
                          TermTheme.of(context).components.pagination,
                        ], enabled: go != null),
                        builder: (context, states, _) {
                          final own = RawStyleOf([
                            style,
                            theme.components.pagination,
                          ], states);
                          return TermStateSprings(
                            pressed: states.contains(WidgetState.pressed),
                            focused: states.contains(WidgetState.focused),
                            builder: (context, press, focus) => termShaped(
                              own,
                              Directionality.of(context),
                              TermCellLabel(
                                label: Text('$p'),
                                on: p == page,
                                enabled: go != null,
                                press: press,
                                focus: focus,
                                fill: own.backgroundColor,
                                // Under the pointer a page's number takes
                                // the accent.
                                foreground:
                                    own.foregroundColor ??
                                    (termHovered(states) && p != page
                                        ? theme.accent
                                        : null),
                                style: own,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
              TermIconButton(
                glyph: Text(
                  Directionality.of(context) == TextDirection.rtl
                      ? context.termGlyphs.chevronStart
                      : context.termGlyphs.chevronEnd,
                ),
                semanticLabel: words.nextPageLabel,
                onPressed: next,
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('page', page))
      ..add(IntProperty('pageCount', pageCount));
  }
}

/// Where you are in a short run of pages: `○ ○ ● ○ ○`, a cell each, the
/// current one solid in the accent. With [onChanged] each dot is a target.
///
/// ```dart
/// TermPageDots(count: 5, index: 2)
/// ```
class TermPageDots extends StatelessWidget {
  /// [count] dots, [index] current.
  const TermPageDots({
    super.key,
    required this.count,
    required this.index,
    this.onChanged,
    this.style,
  });

  /// How many pages.
  final int count;

  /// The current page, from 0.
  final int index;

  /// Called with a dot pressed; null: the dots only show.
  final ValueChanged<int>? onChanged;

  /// Overrides, over the theme's [TermComponentThemes.pagination]: `fill`
  /// (the current dot) and `foreground` (the others).
  ///
  /// Reads only `fill`, `foreground`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `mouseCursor` and `tapTargetSize`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final words = TermLocalizations.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.pagination], const {});
    // A dot: pressed, its cell in inverse video; under the keyboard's
    // focus, the cursor over it, half a cell past it each side.
    Widget dot(int i, [Set<WidgetState> states = const {}]) {
      // Under the pointer a dot not shown takes the accent; the shown one
      // has it.
      final ink = i == index
          ? own.backgroundColor ?? theme.accent
          : own.foregroundColor ?? termHoverTextColor(theme, theme.dim, states);
      final box = termControlSize(own, Size(grid.cols(2), grid.lineHeight));
      return SizedBox(
        width: box.width,
        height: box.height,
        child: Center(
          child: TermStateSprings(
            pressed: states.contains(WidgetState.pressed),
            focused: states.contains(WidgetState.focused),
            builder: (context, press, focus) => TermCursorSpan(
              focus: focus * (1 - press),
              child: ColoredBox(
                color: ink.withValues(alpha: ink.a * press),
                child: Text(
                  // The others a ring as wide as the shown page's disc: a
                  // dot of a cell's width is a speck.
                  i == index
                      ? context.termGlyphs.filled
                      : context.termGlyphs.hollow,
                  style: theme.textStyle
                      .merge(own.textStyle)
                      .copyWith(
                        color: Color.lerp(
                          termCursorTextColor(theme, ink, focus * (1 - press)),
                          theme.background,
                          press,
                        ),
                      ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: words.pagePositionLabel(index + 1, count),
      excludeSemantics: onChanged == null,
      container: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            if (onChanged == null)
              ExcludeSemantics(child: dot(i))
            else
              TermTapTarget(
                size: own.tapTargetSize,
                child: RawButton(
                  onPressed: () => onChanged!(i),
                  selected: i == index,
                  // The shown page reads selected, the others not, as the
                  // pagination's pages do.
                  semanticSelected: i == index,
                  semanticLabel: words.pageLabel(i + 1),
                  excludeSemantics: true,
                  mouseCursor: termMouseCursor([
                    style,
                    TermTheme.of(context).components.pagination,
                  ]),
                  builder: (context, states, _) => dot(i, states),
                ),
              ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('index', index));
  }
}

/// How a step of [TermSteps] stands.
enum TermStepState {
  /// Not reached: `○`, dim.
  upcoming,

  /// Where you are: `●` in the accent.
  current,

  /// Done: `✓` in green.
  done,

  /// Failed: `✗` in red.
  failed,
}

/// A run of steps, as a wizard or a pipeline shows them:
/// `✓ source ── ✓ build ── ● test ── ○ deploy`, each with its mark so it
/// reads without colour; on a narrow screen, one under another.
///
/// ```dart
/// TermSteps(steps: const [
///   (label: 'source', state: TermStepState.done),
///   (label: 'test', state: TermStepState.current),
///   (label: 'deploy', state: TermStepState.upcoming),
/// ])
/// ```
class TermSteps extends StatelessWidget {
  /// The [steps], in order.
  const TermSteps({super.key, required this.steps, this.style});

  /// Each step's text and state.
  final List<({String label, TermStepState state})> steps;

  /// Overrides, over the theme's [TermComponentThemes.steps]: `fill` (the
  /// current step's mark), `foreground` (the text) and `edge` (the rule
  /// between steps).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment` and `textStyle`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.steps], const {});
    final rule = own.sideColor ?? theme.rule;
    Widget step(int i) {
      final s = steps[i];
      final (mark, ink) = switch (s.state) {
        TermStepState.upcoming => (context.termGlyphs.hollow, theme.dim),
        TermStepState.current => (
          context.termGlyphs.filled,
          own.backgroundColor ?? theme.accent,
        ),
        TermStepState.done => (context.termGlyphs.check, theme.success),
        TermStepState.failed => (context.termGlyphs.cross, theme.danger),
      };
      final words = TermLocalizations.of(context);
      final said = switch (s.state) {
        TermStepState.upcoming => words.stepUpcomingLabel,
        TermStepState.current => words.stepCurrentLabel,
        TermStepState.done => words.stepDoneLabel,
        TermStepState.failed => words.stepFailedLabel,
      };
      return Semantics(
        label: words.stepLabel(i + 1, steps.length, s.label, said),
        excludeSemantics: true,
        child: termSized(
          own,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                mark,
                style: theme.boldStyle
                    .merge(own.textStyle)
                    .copyWith(color: ink),
              ),
              SizedBox(width: grid.cellWidth),
              Text(
                s.label,
                style:
                    (s.state == TermStepState.current
                            ? theme.boldStyle
                            : theme.textStyle)
                        .merge(own.textStyle)
                        .copyWith(
                          color: s.state == TermStepState.upcoming
                              ? theme.dim
                              : own.foregroundColor ?? theme.foreground,
                        ),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, c) {
        var cols = 0;
        for (final s in steps) {
          cols += 2 + s.label.length + 4;
        }
        final fits = !c.maxWidth.isFinite || grid.cols(cols) <= c.maxWidth;
        if (!fits) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0)
                  ExcludeSemantics(
                    child: Text(
                      '│',
                      style: theme.textStyle.copyWith(color: rule),
                    ),
                  ),
                step(i),
              ],
            ],
          );
        }
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              if (i > 0)
                ExcludeSemantics(
                  child: Text(
                    ' ── ',
                    style: theme.textStyle.copyWith(color: rule),
                  ),
                ),
              step(i),
            ],
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('steps', steps.length));
  }
}

// A row of a menu ui_core opens (a menubar's, a context menu's): a submenu
// marked `›`, its key dim at the end, a check before a checked one.
Widget _menuRow(
  BuildContext context,
  RawMenuEntry entry,
  Set<WidgetState> states, {
  TermStyle? style,
}) => TermMenuRow(
  style: style,
  label: Text(
    entry.isSubmenu
        ? '${entry.label} ${context.termGlyphs.chevronEnd}'
        : entry.label,
  ),
  states: states,
  trailing: termKeysShown(context) ? entry.shortcut : null,
  checked: entry.checked,
  danger: entry.isDestructiveAction,
);

// A rule across a menu, on a line of its own.
Widget _menuDivider(BuildContext context) {
  final theme = TermTheme.of(context);
  final grid = context.termGrid;
  return SizedBox(
    height: grid.lineHeight,
    child: Center(
      child: Container(height: termStrokeWidth(theme, grid), color: theme.rule),
    ),
  );
}

// A menu's raised pane, revealed from its top line.
Widget _menuPlate(
  BuildContext context,
  RawPopoverInfo info,
  List<Widget> items, {
  TermStyle? style,
}) => TermMenuReveal(
  info: info,
  child: ConstrainedBox(
    constraints: BoxConstraints(minWidth: context.termGrid.cols(24)),
    child: TermPane(
      raised: true,
      focused: true,
      // An app's outline, line and shadows for the menu; its rows take the
      // rest.
      style: termSurfaceOf(
        TermStyle.layered([style, TermTheme.of(context).components.menu]),
      ),
      // A cell inside the frame each side, so a lit row's bar stands clear
      // of the frame's sides as of its top and bottom lines.
      padding: context.termGrid.cells(1),
      // A letter takes the keys to the next item it starts: ui_core's menu
      // does that. One row current, shown once the keys or the pointer
      // move.
      child: TermMenuMarks(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items,
          ),
        ),
      ),
    ),
  ),
);

/// A menu over [child] that opens where it is asked for: at the pointer on
/// a right click or a long press, at the focused widget on Shift+F10 or the
/// Menu key, and from a screen reader's "Show menu". Its rows are a
/// [TermMenuBar] menu's: [menuChildren] are commands, submenus (`›`),
/// checks and rules, each command's key dim at the end.
///
/// The behaviour is ui_core's `RawContextMenu`: the arrows walk the
/// rows and into submenus, a letter goes to the next row it starts, Return
/// picks, Escape closes; one is open at a time, and on the web the
/// browser's own menu stays shut over [child]. Terminal paints the rows and
/// the raised pane.
///
/// ```dart
/// TermContextMenu(
///   menuChildren: [
///     RawMenuEntry(label: 'rerun', shortcut: 'r', onPressed: rerun),
///     RawMenuEntry(label: 'copy link', onPressed: copy),
///   ],
///   child: const Text('run #1482'),
/// )
/// ```
class TermContextMenu extends StatelessWidget {
  /// A menu of [menuChildren] over [child].
  const TermContextMenu({
    super.key,
    required this.menuChildren,
    required this.child,
    this.semanticLabel,
    this.regionLabel,
    this.mergeSemantics = false,
    this.style,
  });

  /// The menu's rows.
  final List<RawMenuEntry> menuChildren;

  /// The region it opens over.
  final Widget child;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// What a screen reader calls the region the menu opens over, for a
  /// [child] of several parts each heard inside it; null: the words of the
  /// parts in it. Not used with [mergeSemantics].
  final String? regionLabel;

  /// Whether [child] and the menu's "Show menu" are heard as one node, the
  /// child's words and actions with the menu's: for a child that is one
  /// thing (a message, a file's tile). False by default.
  final bool mergeSemantics;

  /// Overrides, over the theme's [TermComponentThemes.contextMenu] and then
  /// [TermComponentThemes.menu]: the rows' `fill` (the highlighted row) and
  /// `foreground`, and the raised pane's outline, line and shadows.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `mouseCursor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    TermMenuMarks.watchInput();
    final layered = TermStyle.layered([
      style,
      TermTheme.of(context).components.contextMenu,
    ]);
    return RawContextMenu(
      motion: RawMotion.spring(
        dampingRatio: context.termTheme.motion.reveal.dampingRatio,
        stiffness: context.termTheme.motion.reveal.stiffness,
      ),
      mouseCursor: termStateCursor([
        style,
        TermTheme.of(context).components.contextMenu,
      ]),
      menuChildren: menuChildren,
      semanticLabel: semanticLabel,
      regionLabel: regionLabel,
      mergeSemantics: mergeSemantics,
      itemBuilder: (context, entry, level, states) =>
          _menuRow(context, entry, states, style: layered),
      dividerBuilder: _menuDivider,
      surfaceBuilder: (context, info, items) =>
          _menuPlate(context, info, items, style: layered),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('regionLabel', regionLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'mergeSemantics',
          value: mergeSemantics,
          ifTrue: 'one node with its child',
        ),
      );
    properties.add(IntProperty('menuChildren', menuChildren.length));
  }
}

/// A menubar, as a full-screen terminal program draws one: the menus'
/// names along the top line, the open one in inverse video, each menu a
/// raised pane revealed in place under its name; the arrows move along and
/// into them, Escape closes.
///
/// ```dart
/// TermMenuBar(menus: [
///   RawMenuEntry(label: 'run', children: [
///     RawMenuEntry(label: 'rerun', shortcut: 'R', onPressed: rerun),
///   ]),
/// ])
/// ```
class TermMenuBar extends StatelessWidget {
  /// A menubar of [menus].
  const TermMenuBar({super.key, required this.menus, this.style});

  /// The menus, each with its items as children.
  final List<RawMenuEntry> menus;

  /// Overrides for the menus' names, over the theme's
  /// [TermComponentThemes.menuBar]: `fill` (an open or lit name) and
  /// `foreground` (the names). The menus' rows read
  /// [TermComponentThemes.menu].
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `mouseCursor` and `tapTargetSize`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    TermMenuMarks.watchInput();
    return RawMenuBar(
      mouseCursor: termStateCursor([
        style,
        TermTheme.of(context).components.menuBar,
      ]),
      menus: menus,
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          return _menuRow(context, entry, states);
        }
        final own = RawStyleOf([style, theme.components.menuBar], states);
        // The open menu's name in inverse video, and a name held under a
        // finger or the pointer, as a held destination is lit: the press
        // shows before the menu opens on lift. The keyboard's focus the
        // cursor over it (on the open one, hollow).
        final lit =
            states.contains(WidgetState.selected) ||
            (entry.enabled && states.contains(WidgetState.pressed));
        final cursor = entry.enabled && states.contains(WidgetState.focused)
            ? 1.0
            : 0.0;
        final ink = own.foregroundColor ?? theme.foreground;
        final bar = own.backgroundColor ?? ink;
        // A menu's name is one line; what a tap reaches is the floor, so
        // under a finger the bar is two lines with the names in its middle.
        return TermTapTarget(
          size: own.tapTargetSize,
          child: termBackground(
            own,
            lit
                ? bar.withValues(alpha: bar.a * (1 - cursor))
                : const Color(0x00000000),
            TermCursorCells(
              focus: cursor,
              hollow: lit,
              child: SizedBox(
                height: termControlSize(own, Size(0, grid.lineHeight)).height,
                child: Padding(
                  padding:
                      own.padding(Directionality.of(context)) ??
                      EdgeInsetsDirectional.symmetric(
                        horizontal: grid.cellWidth,
                      ),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      entry.label,
                      style: theme.textStyle
                          .merge(own.textStyle)
                          .copyWith(
                            color: !entry.enabled
                                ? theme.rule
                                : termCursorTextColor(
                                    theme,
                                    // Under the pointer a closed menu's
                                    // name takes the accent.
                                    lit
                                        ? theme.background
                                        : own.foregroundColor ??
                                              termHoverTextColor(
                                                theme,
                                                theme.foreground,
                                                states,
                                              ),
                                    cursor,
                                    hollow: lit,
                                  ),
                          ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      dividerBuilder: _menuDivider,
      surfaceBuilder: _menuPlate,
      barBuilder: (context, items) => ColoredBox(
        color: theme.surface,
        child: Row(children: items),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('menus', menus.length));
  }
}

/// A rail of destinations down the screen's edge, for a tablet: each a
/// glyph over its number, the current one in inverse video, a rule beside
/// the rail.
///
/// ```dart
/// TermNavigationRail(
///   destinations: destinations,
///   selectedIndex: 0,
///   onDestinationSelected: (i) {},
/// )
/// ```
class TermNavigationRail extends StatelessWidget {
  /// A rail over [destinations].
  const TermNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// Where it goes.
  final List<TermNavigationDestination> destinations;

  /// The current one.
  final int selectedIndex;

  /// Called with the destination pressed.
  final ValueChanged<int>? onDestinationSelected;

  /// Overrides, over the theme's [TermComponentThemes.sideBar]: `fill` (the
  /// current item), `foreground` (the glyphs) and `edge` (the rule beside
  /// the rail).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize` and `mouseCursor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final rest = RawStyleOf([style, theme.components.sideBar], const {});
    Widget face(int i, Set<WidgetState> states) {
      final own = RawStyleOf([style, theme.components.sideBar], states);
      final on = i == selectedIndex;
      final lit = on || states.contains(WidgetState.pressed);
      final ink = own.foregroundColor ?? theme.foreground;
      // Under the pointer the words of an item not chosen take the accent.
      final rest = lit
          ? ink
          : own.foregroundColor ??
                termHoverTextColor(theme, theme.foreground, states);
      final d = destinations[i];
      return TermStateSprings(
        pressed: states.contains(WidgetState.pressed),
        focused: states.contains(WidgetState.focused),
        builder: (context, press, focus) {
          // The keyboard's focus: the cursor over the item; on the current
          // item's inverse, hollow.
          final bar = own.backgroundColor ?? ink;
          final words = termCursorTextColor(
            theme,
            lit ? theme.background : rest,
            focus,
            hollow: lit,
          );
          return termFill(
            termOutlineOf(own),
            lit
                ? bar.withValues(alpha: bar.a * (1 - focus))
                : const Color(0x00000000),
            TermCursorCells(
              focus: focus,
              hollow: lit,
              // Two lines, or the app's size; an app's words grow it to hold
              // them.
              child: ConstrainedBox(
                constraints: own.textStyle == null
                    ? BoxConstraints.tightFor(
                        height: termControlSize(
                          own,
                          Size(0, grid.lines(2)),
                        ).height,
                      )
                    : BoxConstraints(
                        minHeight: termControlSize(
                          own,
                          Size(0, grid.lines(2)),
                        ).height,
                      ),
                child: Column(
                  mainAxisSize: own.textStyle == null
                      ? MainAxisSize.max
                      : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    termLabel(
                      context,
                      d.glyph ??
                          Text(
                            d.labelText.isEmpty
                                ? '·'
                                : d.labelText.characters.first,
                          ),
                      style: theme.boldStyle
                          .merge(own.textStyle)
                          .copyWith(color: words),
                      iconSize: own.iconSize,
                    ),
                    Text(
                      termDigits(RawWidgetsLocalizations.of(context), i + 1),
                      style: theme.textStyle
                          .merge(own.textStyle)
                          .copyWith(
                            color: lit
                                ? words
                                : termCursorTextColor(theme, theme.dim, focus),
                          ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    // In TermScaffold's shell, its destinations stand in the items'
    // places: the shell presses them and gives them their keys.
    final shell = TermShellDestinations.maybeOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          end: BorderSide(
            color: termSideGiven(rest)?.color ?? rest.sideColor ?? theme.rule,
            width: termSideOf(
              rest,
              theme.rule,
              termStrokeWidth(theme, grid),
            ).width,
          ),
        ),
      ),
      child: SizedBox(
        // The rail's width: seven cells, or its items' size.
        width: termControlSize(rest, Size(grid.cols(7), 0)).width,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          // Each item the rail's width: its fill and its reach.
          child: _RailColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < destinations.length; i++)
                if (shell != null)
                  TermShellDestinationBuilder(
                    builder: (context, states) => face(i, states),
                    child: shell[i],
                  )
                else
                  RawButton(
                    onPressed: onDestinationSelected == null
                        ? null
                        : () => onDestinationSelected!(i),
                    selected: i == selectedIndex,
                    semanticSelected: i == selectedIndex,
                    semanticLabel: destinations[i].labelText,
                    excludeSemantics: true,
                    mouseCursor: termMouseCursor([
                      style,
                      TermTheme.of(context).components.sideBar,
                    ], enabled: onDestinationSelected != null),
                    builder: (context, states, _) => face(i, states),
                  ),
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

// A rail's destinations down its height; where they don't fit it (larger
// text on a short screen), they scroll.
class _RailColumn extends StatelessWidget {
  const _RailColumn({required this.crossAxisAlignment, required this.children});

  final CrossAxisAlignment crossAxisAlignment;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final column = Column(
        crossAxisAlignment: crossAxisAlignment,
        children: children,
      );
      if (!box.hasBoundedHeight) return column;
      return SingleChildScrollView(child: column);
    },
  );
}

/// An app's shell that fits its screen: the [topBar] over the [body] and
/// the [statusLine] under it; the destinations as a [TermNavigationBar] at
/// a phone's foot, a [TermNavigationRail] beside a tablet's body, a
/// [TermSideBar] pane at a desk. It goes by its own width (under 600, to
/// 1100, past it), so a shell in a pane of a wider screen fits the pane.
///
/// The behaviour is ui_core's `RawAdaptiveShell`: the destinations are
/// one tab stop, on the current one, the arrows moving along them (Left
/// and Right in the window list, Up and Down in the rail and the side
/// pane), Enter or Space going there; F6 moves the keys between the
/// destinations and the body; a screen reader hears each destination as a
/// tab and its place ("Tab 2 of 4"), the side pane as the navigation menu.
/// Toasts keep clear of the window list and the status line.
///
/// [TermScaffold.branches] gives each destination its own stack of screens:
/// a screen pushed on a place keeps the rail or the side pane beside it, a
/// phone's window list stepping away, and back pops it. [TermScaffold]
/// frames the app's own [body] instead (an `IndexedStack`, or a router's
/// branches). Mount the app in a [TermHost] above either.
///
/// ```dart
/// TermScaffold(
///   topBar: const TermTopBar(title: Text('slipway')),
///   destinations: destinations,
///   selectedIndex: tab,
///   onDestinationSelected: (i) => setState(() => tab = i),
///   body: pages[tab],
/// )
/// ```
class TermScaffold extends StatelessWidget {
  /// A shell round [body].
  const TermScaffold({
    super.key,
    required Widget this.body,
    this.topBar,
    this.statusLine,
    this.destinations = const [],
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.title,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// A shell whose [destinations] each keep their own stack of screens,
  /// starting on its [branches] screen: a screen pushed with
  /// `Navigator.of(context).push` stands over its place, the rail or the
  /// side pane still beside it while a phone's window list steps away
  /// ([hideBarOnPush]), and back (Escape, the system's back) pops it.
  /// Choosing the place again goes back to its first screen; another place
  /// keeps its own. A screen pushed on the app's root navigator covers the
  /// whole shell, as a full-screen form does.
  ///
  /// ```dart
  /// TermScaffold.branches(
  ///   topBar: const TermTopBar(title: Text('shelf')),
  ///   destinations: destinations,
  ///   selectedIndex: place,
  ///   onDestinationSelected: (i) => setState(() => place = i),
  ///   branches: [(context) => const BooksScreen(), (context) => const AddScreen()],
  /// )
  /// ```
  const TermScaffold.branches({
    super.key,
    required List<WidgetBuilder> this.branches,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.topBar,
    this.statusLine,
    this.title,
  }) : body = null;

  /// The screen's content; null with [branches].
  final Widget? body;

  /// Each place's first screen; null with [body].
  final List<WidgetBuilder>? branches;

  /// The places' navigators' keys, to push onto a place from outside (a
  /// notification opening a run); null: the shell's own.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from a place at its first screen: to the first place,
  /// then out of the app.
  final RawBranchBackBehavior backBehavior;

  /// Whether a phone's window list (and the status line over it) steps away
  /// while a screen is pushed over a place ([TermScaffold.branches]); the
  /// rail and the side pane stay.
  final bool hideBarOnPush;

  /// Over the body.
  final Widget? topBar;

  /// Under the body: a [TermStatusLine].
  final Widget? statusLine;

  /// Where the app goes; none: no navigation.
  final List<TermNavigationDestination> destinations;

  /// The current destination.
  final int selectedIndex;

  /// Called with a destination chosen.
  final ValueChanged<int>? onDestinationSelected;

  /// The side pane's title at a desk.
  final Widget? title;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => _shell(
        context,
        constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.widthOf(context),
      ),
    );
  }

  Widget _shell(BuildContext context, double width) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    // Along the screen's foot the status line is a bar, as a phone's window
    // list is: the toasts stand above it (a line clear, the toaster's
    // padding), never on it over the page's last line.
    final footLine = statusLine == null
        ? null
        : RawToasterKeepClear(child: statusLine);
    assert(
      branches == null || destinations.isNotEmpty,
      'a shell of branches has a destination for each',
    );
    if (destinations.isEmpty) {
      return ColoredBox(
        color: theme.background,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?topBar,
            Expanded(child: body!),
            ?footLine,
          ],
        ),
      );
    }
    // Terminal's widths, not Material's classes: the side pane's 26 cells
    // and a page beside them fit from 1100.
    final mode = width < 600
        ? RawNavigationMode.bar
        : width < 1100
        ? RawNavigationMode.rail
        : RawNavigationMode.sidebar;
    final bar = mode == RawNavigationMode.bar;
    final places = [
      for (final d in destinations)
        RawNavigationDestination(
          label: d.badge == null ? d.labelText : '${d.labelText}, ${d.badge}',
          // Terminal draws its places in characters (a glyph, a number,
          // a name); no icon is drawn.
          icon: const SizedBox.shrink(),
        ),
    ];
    Widget face(
      BuildContext context,
      RawNavigationDestination _,
      RawDestinationDetails details,
    ) => TermShellDestinationBuilder.build(context, details.states);
    Widget navigation(BuildContext context, RawNavigationDetails details) =>
        TermShellDestinations(
          destinations: details.destinations,
          child: switch (details.mode) {
            // On a phone the status line stands over the window list, as a
            // multiplexer's does, in the shell's bar: the shell keeps the
            // toasts above both (a line clear, the toaster's padding), never
            // on the status line over the page's last line. The window list
            // alone is the tab bar.
            RawNavigationMode.bar => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?statusLine,
                details.group(
                  TermNavigationBar(
                    destinations: destinations,
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onDestinationSelected,
                  ),
                ),
              ],
            ),
            // Across the top (an app that asks for it): the window list as a
            // tab bar under the title line.
            RawNavigationMode.top => details.group(
              TermNavigationBar(
                destinations: destinations,
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
              ),
            ),
            RawNavigationMode.rail => TermNavigationRail(
              destinations: destinations,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
            ),
            RawNavigationMode.sidebar => SizedBox(
              width: grid.cols(26),
              child: TermSideBar(
                title: title,
                destinations: destinations,
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
              ),
            ),
          },
        );
    final pages = branches;
    // Beside a rail or a pane the status line runs the screen's width under
    // both.
    final shell = pages == null
        ? RawAdaptiveShell(
            mode: mode,
            destinations: places,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            destinationBuilder: face,
            navigationBuilder: navigation,
            body: body!,
          )
        : RawAdaptiveShell.branches(
            mode: mode,
            hideBarOnPush: hideBarOnPush,
            backBehavior: backBehavior,
            navigatorKeys: navigatorKeys,
            destinations: places,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected ?? (_) {},
            destinationBuilder: face,
            navigationBuilder: navigation,
            branches: pages,
          );
    return ColoredBox(
      color: theme.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?topBar,
          Expanded(child: shell),
          if (!bar) ?footLine,
        ],
      ),
    );
  }
}
