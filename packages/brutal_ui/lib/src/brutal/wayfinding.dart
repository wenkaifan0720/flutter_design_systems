/// [BrutalBreadcrumb], [BrutalPagination], [BrutalStepProgress],
/// [BrutalPageDots], [BrutalMenuBar] and [BrutalCommandPalette].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart';
import 'lists.dart';
import 'localizations.dart';
import 'menu.dart';
import 'route_theme.dart';
import 'shared/on_ink.dart';
import 'shared/state_rule.dart';
import 'shared/pointer_rule.dart';
import 'surface.dart';
import 'text_field.dart';
import 'theme.dart';
import 'shared/slot.dart';

import 'shared/glyph_slot.dart';

/// A page in a [BrutalBreadcrumb].
@immutable
class BrutalCrumb {
  /// A page with a [label].
  const BrutalCrumb(this.label, {this.onPressed});

  /// The name.
  final Widget label;

  /// Called on a tap; null for the current page.
  final VoidCallback? onPressed;
}

/// The path to the current page: links to the pages above it with slashes
/// between them, and the page itself in bold.
///
/// ```dart
/// BrutalBreadcrumb(crumbs: [BrutalCrumb(Text('Events'), onPressed: () => go(events)), const BrutalCrumb(Text('Low Tide'))])
/// ```
class BrutalBreadcrumb extends StatelessWidget {
  /// A path of [crumbs], with the current page last.
  const BrutalBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The pages, from the top.
  final List<BrutalCrumb> crumbs;

  /// The name for a screen reader; null uses
  /// [BrutalLocalizations.breadcrumbLabel].
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.breadcrumbStyle].
  ///
  /// Uses only `foregroundColor` for the current page and the slashes, and
  /// `textStyle`. The links use [BrutalThemeData.linkStyle].
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([this.style, theme.breadcrumbStyle], const {});
    final style = layered.text(
      theme.textTheme.label.copyWith(fontSize: 15, height: 20 / 15),
    );
    return Semantics(
      container: true,
      label: semanticLabel ?? BrutalLocalizations.of(context).breadcrumbLabel,
      // A chip group: each link's target takes the room between the words,
      // so the crumbs and their slashes stand the look's spacing apart.
      child: RawTapTargetScope(
        // A slash stands as far from a short step as from a long one.
        targets: RawTapTargets.of(context).inLine,
        child: RawChipGroup(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: BrutalSpacing.small,
          runSpacing: BrutalSpacing.tight,
          children: [
            for (final (i, crumb) in crumbs.indexed) ...[
              if (i > 0)
                IgnorePointer(
                  child: ExcludeSemantics(
                    child: Text(
                      '/',
                      style: style.copyWith(
                        color: layered.foregroundColor ?? c.textMuted,
                      ),
                    ),
                  ),
                ),
              if (i == crumbs.length - 1 || crumb.onPressed == null)
                // The page you are on. Its words are its face, in a slot as
                // tall as its links' targets, so a path that wraps keeps one
                // rhythm and one start when the page takes a line of its own.
                RawTapTargetPadding(
                  minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
                  child: Semantics(
                    selected: i == crumbs.length - 1,
                    child: brutalSlot(
                      crumb.label,
                      style.copyWith(
                        fontWeight: FontWeight.w700,
                        color: layered.foregroundColor,
                      ),
                      (w, s) => Text(w, style: s),
                    ),
                  ),
                )
              else
                BrutalLink(
                  crumb.label,
                  onPressed: crumb.onPressed,
                  style: BrutalStyle(
                    // A crumb is bare words at rest: under a pointer it takes
                    // the heavy rule a link's goes to.
                    textStyle: WidgetStateProperty.resolveWith(
                      (states) => brutalPointed(states)
                          ? style.copyWith(
                              color: null,
                              decoration: TextDecoration.underline,
                              decorationThickness: theme.borderWidth * 2,
                            )
                          : style.copyWith(color: null),
                    ),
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
    properties
      ..add(IntProperty('crumbs', crumbs.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A button in a strip of a [BrutalPagination].
class _StripCell extends StatelessWidget {
  const _StripCell({
    super.key,
    required this.onPressed,
    required this.semanticLabel,
    required this.child,
    required this.layers,
    this.chosen,
  });

  final VoidCallback? onPressed;
  final String semanticLabel;
  final Widget child;
  // Only numbered pages belong to the selection; previous and next are actions.
  final bool? chosen;
  final List<BrutalStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final selected = chosen ?? false;
    final look = RawStyleOf(layers, const {});
    final side = look.squareOf(look.minimumSize?.height ?? theme.controlHeight);
    return brutalTapTarget(
      context,
      look,
      child: RawButton(
        mouseCursor: brutalCursor(layers),
        onPressed: onPressed,
        selected: selected,
        semanticSelected: chosen,
        semanticLabel: semanticLabel,
        builder: (context, states, _) {
          final layered = RawStyleOf(layers, {
            ...states,
            if (selected) WidgetState.selected,
          });
          final disabled = states.contains(WidgetState.disabled);
          final lit = selected || states.contains(WidgetState.pressed);
          final ink =
              layered.foregroundColor ??
              (disabled && !selected
                  ? c.disabled
                  : lit
                  ? c.onColor(layered.backgroundColor ?? c.foreground)
                  : c.foreground);
          return ConstrainedBox(
            constraints: BoxConstraints(minWidth: side, minHeight: side),
            child: BrutalCellMark(
              states,
              focus: lit ? c.paper : c.foreground,
              ink: ink,
              child: ColoredBox(
                color: lit
                    ? (layered.backgroundColor ?? c.foreground)
                    : c.foreground.withValues(alpha: 0),
                child: Center(
                  widthFactor: 1,
                  child: IconTheme.merge(
                    data: IconThemeData(
                      size: layered.iconSize ?? 20,
                      color: ink,
                    ),
                    child: DefaultTextStyle.merge(
                      style: layered.text(
                        theme.textTheme.label.copyWith(
                          fontSize: 15,
                          height: 20 / 15,
                          color: ink,
                        ),
                      ),
                      child: Padding(
                        padding:
                            layered.padding(Directionality.of(context)) ??
                            const EdgeInsets.symmetric(
                              horizontal: BrutalSpacing.small,
                            ),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A strip of [cells] with lines between them, in the style of [layers].
Widget _strip(
  BrutalThemeData theme,
  List<BrutalStyle?> layers,
  List<Widget> cells, {
  required bool disabled,
}) {
  final c = theme.colors;
  final strip = RawStyleOf(layers, {if (disabled) WidgetState.disabled});
  final rule = strip.ruleColor(c) ?? theme.ruleColor;
  return Align(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: 1,
    heightFactor: 1,
    child: BrutalSurface(
      // The end cells' ink (held, or the current page) takes the strip's
      // corners.
      clipBehavior: Clip.antiAlias,
      decoration: strip.form(
        BrutalSurfaceDecoration(
          fill: strip.backgroundColor ?? c.surface,
          border: rule,
          foreground: c.foreground,
        ),
      ),
      child: SizedBox(
        height: strip
            .sizeOf(
              Size.square(strip.minimumSize?.height ?? theme.controlHeight),
            )
            .height,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, cell) in cells.indexed) ...[
              if (i > 0)
                SizedBox(
                  width: strip.ruleWidth(theme.borderWidth),
                  child: ColoredBox(color: rule),
                ),
              cell,
            ],
          ],
        ),
      ),
    ),
  );
}

/// The pages of a list as buttons: back, those near the current one with the
/// first and the last, and next.
///
/// Where there is no room for the numbers, the position is shown as text.
///
/// ```dart
/// BrutalPagination(page: page, pageCount: 12, onPageChanged: (p) => setState(() => page = p))
/// ```
class BrutalPagination extends StatelessWidget {
  /// Buttons for the pages 1 to [pageCount].
  const BrutalPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
    this.semanticLabel,
    this.style,
  });

  /// Its style, over [BrutalThemeData.paginationStyle].
  ///
  /// Uses `backgroundColor` for the strip and for a selected or pressed button,
  /// `sideColor`, `foregroundColor`, `padding`, the height of `minimumSize`,
  /// `textStyle`, `iconSize`, `mouseCursor` and `tapTargetSize`.
  final BrutalStyle? style;

  /// The name for a screen reader; null uses
  /// [BrutalLocalizations.paginationLabel].
  final String? semanticLabel;

  /// The current page, counted from 1.
  final int page;

  /// The number of pages.
  final int pageCount;

  /// Called with the chosen page; null disables the buttons.
  final ValueChanged<int>? onPageChanged;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final layers = [style, theme.paginationStyle];
    final words = RawWidgetsLocalizations.of(context);
    VoidCallback? go(int p) =>
        onPageChanged == null || p < 1 || p > pageCount || p == page
        ? null
        : () => onPageChanged!(p);
    List<int> near(int reach) {
      final pages = <int>{
        1,
        pageCount,
        for (var p = page - reach; p <= page + reach; p++)
          if (p >= 1 && p <= pageCount) p,
      }.toList()..sort();
      // A gap of one page shows that page: an ellipsis in its place would
      // hide a page to press and save next to nothing.
      return [
        for (final (i, p) in pages.indexed) ...[
          if (i > 0 && p - pages[i - 1] == 2) p - 1,
          p,
        ],
      ];
    }

    final look = RawStyleOf(layers, const {});
    final side = look.squareOf(look.minimumSize?.height ?? theme.controlHeight);
    // The strip's width for [pages] between back and next: square cells,
    // a narrow gap where pages are skipped, a rule between each two and
    // round them.
    double widthOf(List<int> pages) {
      var gaps = 0;
      for (var i = 1; i < pages.length; i++) {
        if (pages[i] - pages[i - 1] > 1) gaps++;
      }
      final parts = pages.length + 2 + gaps;
      return (pages.length + 2) * side +
          gaps * _gapWidth +
          (parts + 1) * theme.borderWidth;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth;
        final shown = [
          near(1),
          near(0),
        ].where((s) => !room.isFinite || widthOf(s) <= room).firstOrNull;
        return Semantics(
          container: true,
          label:
              semanticLabel ?? BrutalLocalizations.of(context).paginationLabel,
          child: _strip(theme, layers, [
            _StripCell(
              onPressed: page > 1 ? go(page - 1) : null,
              semanticLabel: words.previousPageTooltip,
              layers: layers,
              child: brutalGlyph(context, RawGlyph.chevronStart),
            ),
            if (shown == null)
              // Too narrow for pages to press: where it stands, in words.
              Semantics(
                label: words.positionLabel(page, pageCount),
                child: ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: BrutalSpacing.medium,
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        '${words.formatDecimal(page)} / '
                        '${words.formatDecimal(pageCount)}',
                        style: theme.textTheme.label.copyWith(
                          color: theme.colors.foreground,
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              for (final (i, p) in shown.indexed) ...[
                if (i > 0 && p - shown[i - 1] > 1)
                  const ExcludeSemantics(
                    child: SizedBox(
                      width: _gapWidth,
                      child: Center(child: Text('…')),
                    ),
                  ),
                _StripCell(
                  key: ValueKey(p),
                  onPressed: onPageChanged == null
                      ? null
                      : () => onPageChanged!(p),
                  chosen: p == page,
                  layers: layers,
                  semanticLabel: words.positionLabel(p, pageCount),
                  child: ExcludeSemantics(child: Text(words.formatDecimal(p))),
                ),
              ],
            _StripCell(
              onPressed: page < pageCount ? go(page + 1) : null,
              semanticLabel: words.nextPageTooltip,
              layers: layers,
              child: brutalGlyph(context, RawGlyph.chevronEnd),
            ),
          ], disabled: onPageChanged == null),
        );
      },
    );
  }

  static const double _gapWidth = 32;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('page', page))
      ..add(IntProperty('pageCount', pageCount))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// The steps of a task beside each other: those that are done with a tick, the
/// current one with a bar below it, and the others in grey.
///
/// ```dart
/// BrutalStepProgress(steps: const ['Tickets', 'Details', 'Pay'], currentStep: 1)
/// ```
class BrutalStepProgress extends StatelessWidget {
  /// The [steps], with the current one.
  const BrutalStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  });

  /// Its style, over [BrutalThemeData.stepProgressStyle].
  ///
  /// Uses `backgroundColor`, `sideColor` for the lines and the bar of the
  /// current step, `foregroundColor` for its text, `padding`, and `textStyle`
  /// for the names.
  final BrutalStyle? style;

  /// The names of the steps.
  final List<String> steps;

  /// The index of the current step, from 0; the number of [steps] when all are
  /// done.
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.stepProgressStyle], const {});
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    if (steps.isEmpty) return const SizedBox.shrink();
    // Its sizes hold it.
    return layered.constrain(
      Semantics(
        container: true,
        label: BrutalLocalizations.of(context)
            .stepOf((currentStep + 1).clamp(1, steps.length), steps.length),
        child: BrutalSurface(
          clipBehavior: Clip.antiAlias,
          decoration: layered.form(
            BrutalSurfaceDecoration(
              fill: layered.backgroundColor ?? c.surface,
              border: rule,
              foreground: c.foreground,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final direction = Directionality.of(context);
              final padding =
                  layered.padding(direction)?.horizontal ??
                  2 * BrutalSpacing.medium;
              final width =
                  (constraints.maxWidth -
                          theme.borderWidth * (steps.length - 1)) /
                      steps.length -
                  padding;
              final painter = TextPainter(
                textDirection: direction,
                textScaler: MediaQuery.textScalerOf(context),
              );
              final stack = steps.indexed.any((entry) {
                painter.text = TextSpan(
                  text: entry.$2,
                  style: _nameStyle(theme, layered, entry.$1 == currentStep),
                );
                painter.layout();
                return painter.width > width;
              });
              painter.dispose();
              final cells = <Widget>[
                for (final (i, name) in steps.indexed) ...[
                  if (i > 0) BrutalRule(vertical: !stack, color: rule),
                  if (stack)
                    _step(context, theme, layered, i, name, stacked: true)
                  else
                    Expanded(child: _step(context, theme, layered, i, name)),
                ],
              ];
              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: cells,
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: cells,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  TextStyle _nameStyle(
    BrutalThemeData theme,
    RawStyleOf layered,
    bool current,
  ) => layered.text(
    theme.textTheme.label.copyWith(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: current ? FontWeight.w700 : FontWeight.w600,
    ),
  );

  Widget _step(
    BuildContext context,
    BrutalThemeData theme,
    RawStyleOf layered,
    int i,
    String name, {
    bool stacked = false,
  }) {
    final c = theme.colors;
    final done = i < currentStep;
    final now = i == currentStep;
    final ink = done
        ? c.paper
        : now
        ? (layered.foregroundColor ?? c.foreground)
        : c.textMuted;
    final digits = RawWidgetsLocalizations.of(context);
    final number = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          digits.formatDecimal(i + 1).padLeft(2, digits.formatDecimal(0)),
          style: theme.textTheme.caption.copyWith(color: ink),
        ),
        if (done) ...[
          const SizedBox(width: BrutalSpacing.tight),
          brutalGlyph(context, RawGlyph.check, size: 14, color: ink),
        ],
      ],
    );
    final label = Text(
      name,
      style: _nameStyle(theme, layered, now).copyWith(color: ink),
    );
    final words = BrutalLocalizations.of(context);
    return Semantics(
      label:
          '$name, ${done
              ? words.doneLabel
              : now
              ? words.currentLabel
              : words.toComeLabel}',
      excludeSemantics: true,
      child: ColoredBox(
        color: done ? c.foreground : c.foreground.withValues(alpha: 0),
        child: Stack(
          children: [
            Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.fromLTRB(
                    BrutalSpacing.medium,
                    BrutalSpacing.small,
                    BrutalSpacing.medium,
                    BrutalSpacing.medium,
                  ),
              child: stacked
                  ? Row(
                      children: [
                        number,
                        const SizedBox(width: BrutalSpacing.medium),
                        Expanded(child: label),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        number,
                        const SizedBox(height: BrutalSpacing.tight),
                        label,
                      ],
                    ),
            ),
            if (now)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: BrutalSpacing.tight,
                child: ColoredBox(
                  color:
                      layered.side?.color ??
                      layered.sideColor ??
                      theme.ruleColor,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('currentStep', currentStep));
  }
}

/// A small square for each page, as below a carousel, the current one longer.
/// With [onPageChanged] each is a button.
///
/// ```dart
/// BrutalPageDots(pageCount: 4, page: page, onPageChanged: goTo)
/// ```
class BrutalPageDots extends StatelessWidget {
  /// Squares for [pageCount] pages.
  const BrutalPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.style,
  });

  /// Its style, over [BrutalThemeData.pageDotsStyle].
  ///
  /// Uses only `foregroundColor`, where the current page counts as selected,
  /// `padding`, `mouseCursor` and `tapTargetSize`.
  final BrutalStyle? style;

  /// The number of pages.
  final int pageCount;

  /// The index of the current page, from 0.
  final int page;

  /// Called with the index of a page on a tap; null when the squares are no
  /// buttons.
  final ValueChanged<int>? onPageChanged;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final reduce = rawReduceMotionOf(context);
    final layers = [style, theme.pageDotsStyle];
    // A dot is a block 8 long, the current page's 24. Under a pointer or a
    // press it is drawn half way there, in the current page's ink: letting
    // go takes it the rest. Drawn only: the row keeps its places under the
    // pointer.
    Widget dot(int i, [Set<WidgetState> states = const {}]) {
      final reached =
          i != page &&
          !states.contains(WidgetState.disabled) &&
          (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed));
      return AnimatedContainer(
        duration: reduce ? Duration.zero : const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        width: i == page ? 24 : 8,
        height: 8,
        transform: Matrix4.diagonal3Values(reached ? 2 : 1, 1, 1),
        transformAlignment: Alignment.center,
        color:
            RawStyleOf(layers, {
              if (i == page) WidgetState.selected,
            }).foregroundColor ??
            (i == page || reached ? c.foreground : c.textMuted),
      );
    }

    return Semantics(
      container: true,
      label: words.positionLabel(page + 1, pageCount),
      // Many pages in a narrow place: smaller dots, and all of them.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < pageCount; i++)
              if (onPageChanged == null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BrutalSpacing.tight,
                  ),
                  child: ExcludeSemantics(child: dot(i)),
                )
              else
                brutalTapTarget(
                  context,
                  RawStyleOf(layers, const {}),
                  child: RawButton(
                    mouseCursor: brutalCursor(layers),
                    onPressed: () => onPageChanged!(i),
                    selected: i == page,
                    semanticSelected: i == page,
                    semanticLabel: words.positionLabel(i + 1, pageCount),
                    builder: (context, states, _) => CustomPaint(
                      foregroundPainter: states.contains(WidgetState.focused)
                          ? BrutalInsetFocusPainter(c.foreground)
                          : null,
                      child: Padding(
                        padding:
                            RawStyleOf(
                              layers,
                              const {},
                            ).padding(Directionality.of(context)) ??
                            const EdgeInsets.all(BrutalSpacing.small),
                        child: dot(i, states),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      )
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      );
  }
}

/// Draws the line after the last menu of a menu bar, when the bar goes on after
/// it.
class _EndRule extends CustomPainter {
  _EndRule(this.color, this.width, this.direction, this.room);

  final Color color;
  final double width;
  final TextDirection direction;
  final double room;

  @override
  void paint(Canvas canvas, Size size) {
    // Only where the bar runs on past it: a rule beside the bar's own end
    // rule would read as one rule doubled.
    if (!room.isFinite || room - size.width < 3 * width) return;
    final x = direction == TextDirection.rtl ? -width : size.width;
    canvas.drawRect(
      Rect.fromLTWH(x, 0, width, size.height),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_EndRule old) =>
      old.color != color ||
      old.width != width ||
      old.direction != direction ||
      old.room != room;
}

/// A menu of a [BrutalMenuBar].
@immutable
class BrutalMenuBarMenu {
  /// A menu with a [label] and its [items].
  const BrutalMenuBarMenu(this.label, this.items);

  /// The name in the bar.
  final String label;

  /// The items.
  final List<BrutalMenuItem> items;
}

/// A bar with the menus of a desktop app. The arrow keys move along the bar and
/// through the menus.
///
/// ```dart
/// BrutalMenuBar(menus: [BrutalMenuBarMenu('Ticket', [BrutalMenuItem(label: Text('Print'), onPressed: printTicket)])])
/// ```
class BrutalMenuBar extends StatelessWidget {
  /// A bar with [menus].
  const BrutalMenuBar({super.key, required this.menus, this.style});

  /// The menus, from the start to the end.
  final List<BrutalMenuBarMenu> menus;

  /// The style of the bar, over [BrutalThemeData.menuBarStyle]. The menus use
  /// [BrutalThemeData.menuStyle].
  ///
  /// Uses `backgroundColor` and `sideColor` for the bar, and `foregroundColor`,
  /// `backgroundColor` for an open or pressed menu, `padding` and `textStyle`
  /// for the names.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.menuBarStyle];
    final bar = RawStyleOf(layers, const {});
    final rule = bar.side?.color ?? bar.sideColor ?? theme.ruleColor;
    return RawMenuBar(
      menus: [
        for (final menu in menus)
          RawMenuEntry(
            label: menu.label,
            children: [
              for (final item in menu.items)
                RawMenuEntry(
                  label: brutalTextOf(item.label) ?? '',
                  labelWidget: item.label,
                  onPressed: item.onPressed,
                  shortcut: item.shortcutLabel(context),
                  checked: item.checked,
                  data: item,
                  isDestructiveAction: item.isDestructiveAction,
                ),
            ],
          ),
      ],
      // The bar spans the width it is given, as a desk app's menu bar spans
      // its window, its menus from the start; a rule closes each menu, but
      // the last where it meets the bar's own end rule.
      barBuilder: (context, items) => BrutalSurface(
        clipBehavior: Clip.antiAlias,
        decoration: bar.form(
          BrutalSurfaceDecoration(
            fill: bar.backgroundColor ?? c.surface,
            border: rule,
            foreground: c.foreground,
          ),
        ),
        // Its sizes hold its height.
        child: SizedBox(
          height: bar
              .sizeOf(Size(0, bar.minimumSize?.height ?? theme.controlHeight))
              .height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final room = constraints.maxWidth;
              // Menus wider than the bar (large text on a phone) scroll
              // along it.
              // No scrollbar over the menus, as over a strip of tabs.
              return ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: room.isFinite ? room : 0,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: 1,
                      child: CustomPaint(
                        foregroundPainter: _EndRule(
                          rule,
                          theme.borderWidth,
                          Directionality.of(context),
                          room,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (i, item) in items.indexed) ...[
                              if (i > 0)
                                SizedBox(
                                  width: theme.borderWidth,
                                  child: ColoredBox(color: rule),
                                ),
                              item,
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          final item = entry.data as BrutalMenuItem?;
          return BrutalMenuRow(
            label: item?.label ?? Text(entry.label),
            icon: item?.icon,
            isDestructiveAction: entry.isDestructiveAction,
            states: states,
            chosen: entry.checked ?? false,
            trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
          );
        }
        final layered = RawStyleOf(layers, states);
        final lit =
            states.contains(WidgetState.selected) ||
            states.contains(WidgetState.pressed);
        final ink =
            layered.foregroundColor ??
            (lit
                ? c.onColor(layered.backgroundColor ?? c.foreground)
                : c.foreground);
        return BrutalCellMark(
          states,
          focus: ink,
          ink: ink,
          child: ColoredBox(
            color: lit
                ? (layered.backgroundColor ?? c.foreground)
                : c.foreground.withValues(alpha: 0),
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(horizontal: BrutalSpacing.medium),
              child: Center(
                widthFactor: 1,
                child: RawCapCenter(
                  capHeightFactor: BrutalTheme.of(context).capHeightFactor,
                  child: Text(
                    entry.label,
                    maxLines: 1,
                    style: layered.text(
                      theme.textTheme.label.copyWith(
                        fontSize: 15,
                        height: 20 / 15,
                        color: ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) => FadeTransition(
        opacity: info.animation,
        child: BrutalMenuPanel(
          maxHeight: info.maxSize.height - theme.shadowReach,
          children: items,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BrutalMenuBarMenu>('menus', menus))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A command of a [BrutalCommandPalette].
@immutable
class BrutalCommand {
  /// A command with a [label].
  const BrutalCommand({
    required this.label,
    required this.onPressed,
    this.group,
    this.icon,
    this.shortcut,
    this.keywords = const [],
  });

  /// The label.
  final String label;

  /// Called when the command is chosen; null disables it.
  final VoidCallback? onPressed;

  /// The heading under which it stands.
  final String? group;

  /// An icon before the label.
  final Widget? icon;

  /// The shortcut shown at the end of the row.
  final String? shortcut;

  /// Other words by which the command is found.
  final List<String> keywords;
}

/// A search field with a list of commands. Typing makes the list shorter, the
/// arrow keys move through it, and Enter runs a command.
///
/// [showBrutalCommandPalette] opens it over the page. It can also stand in a
/// page, such as in a sidebar.
///
/// ```dart
/// BrutalCommandPalette(commands: commands, onSelected: (c) => c.onPressed?.call())
/// ```
class BrutalCommandPalette extends StatelessWidget {
  /// A search field for [commands].
  const BrutalCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.emptyText,
    this.autofocus = false,
    this.style,
  });

  /// The style of the box, over [BrutalThemeData.commandPaletteStyle]. The
  /// field uses [BrutalThemeData.textFieldStyle] and the rows
  /// [BrutalThemeData.menuStyle].
  ///
  /// Uses `backgroundColor`, `sideColor`, `padding`, and `textStyle` for the
  /// headings.
  final BrutalStyle? style;

  /// The commands.
  final List<BrutalCommand> commands;

  /// Called with the chosen command; null calls its `onPressed`.
  final ValueChanged<BrutalCommand>? onSelected;

  /// The text in the empty field; null uses "Search" in the user's language.
  final String? hintText;

  /// The text when nothing matches; null uses "No results" in the user's
  /// language.
  final String? emptyText;

  /// {@macro design.autofocus}
  final bool autofocus;

  RawCommandPalette _body(ValueChanged<RawCommand>? run) => RawCommandPalette(
    focusedByKeysOnly: true,
    commands: [
      for (final c in commands)
        RawCommand(
          label: c.label,
          onPressed: c.onPressed,
          group: c.group,
          keywords: c.keywords,
          shortcut: c.shortcut,
          enabled: c.onPressed != null,
          data: c,
        ),
    ],
    autofocus: autofocus,
    onSelected: run,
    fieldBuilder: (context, field) => BrutalTextField(
      controller: field.controller,
      focusNode: field.focusNode,
      hintText:
          hintText ?? RawWidgetsLocalizations.of(context).searchFieldLabel,
      semanticLabel:
          hintText ?? RawWidgetsLocalizations.of(context).searchFieldLabel,
      prefixIcon: brutalGlyph(context, RawGlyph.search),
      // Enter in onEditingComplete alone: the field keeps the keyboard, and
      // with no onSubmitted Flutter does not restart its text input (a
      // browser's restarted input takes no typing).
      onEditingComplete: field.submit,
    ),
    itemBuilder: (context, command, states) {
      final c = command.data! as BrutalCommand;
      return BrutalMenuRow(
        label: Text(c.label),
        icon: c.icon,
        states: states,
        trailing: c.shortcut == null ? null : Text(c.shortcut!),
      );
    },
    groupBuilder: (context, group) => Padding(
      padding: const EdgeInsets.fromLTRB(
        BrutalSpacing.medium,
        BrutalSpacing.medium,
        BrutalSpacing.medium,
        BrutalSpacing.tight,
      ),
      child: Text(
        BrutalTheme.of(context)
            .letters(group, locale: Localizations.maybeLocaleOf(context)),
        semanticsLabel: group,
        style:
            RawStyleOf([
              style,
              BrutalTheme.of(context).commandPaletteStyle,
            ], const {}).text(
              BrutalTheme.of(context).textTheme.caption
                  .copyWith(color: BrutalTheme.of(context).colors.textMuted),
            ),
      ),
    ),
    emptyBuilder: (context) => Padding(
      padding: const EdgeInsets.all(BrutalSpacing.medium),
      child: Text(
        emptyText ?? RawWidgetsLocalizations.of(context).noResultsLabel,
        style: BrutalTheme.of(context).textTheme.secondary,
      ),
    ),
    layoutBuilder: (context, field, results) => RawScrollingBody(
      // A row at least; with less, the field scrolls away with the list.
      minChildHeight: MediaQuery.textScalerOf(context).scale(32) + 16,
      childMayScroll: true,
      top: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          const SizedBox(height: BrutalSpacing.small),
        ],
      ),
      child: results,
    ),
  );

  @override
  Widget build(BuildContext context) => _panel(
    context,
    style,
    _body(
      onSelected == null ? null : (c) => onSelected!(c.data! as BrutalCommand),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      )
      ..add(IterableProperty<BrutalCommand>('commands', commands))
      ..add(
        ObjectFlagProperty<ValueChanged<BrutalCommand>>.has(
          'onSelected',
          onSelected,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('emptyText', emptyText, defaultValue: null))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// The box of a [BrutalCommandPalette].
Widget _panel(BuildContext context, BrutalStyle? style, Widget child) {
  final theme = BrutalTheme.of(context);
  final c = theme.colors;
  final layered = RawStyleOf([style, theme.commandPaletteStyle], const {});
  final padding =
      layered.padding(Directionality.of(context)) ??
      const EdgeInsets.all(BrutalSpacing.medium);
  return ConstrainedBox(
    constraints: layered.boxOf(const BoxConstraints(maxWidth: 560)),
    child: BrutalSurface(
      decoration: layered.on(
        BrutalSurfaceDecoration(
          fill: c.surface,
          border: theme.ruleColor,
          foreground: c.foreground,
          shadow: theme.shadowColor,
        ),
      ),
      child: Padding(
        padding: padding,
        // Its rows' fills take its corners less their inset (family rule 8).
        child: BrutalNest(
          outer: layered.outlineIn(theme) ?? theme.shape,
          inset: padding.add(EdgeInsets.all(theme.borderWidth)),
          child: child,
        ),
      ),
    ),
  );
}

/// Opens a [BrutalCommandPalette] over the page. A chosen command runs when it
/// has closed. Escape or a tap outside closes it.
///
/// [style] stands over [BrutalThemeData.commandPaletteStyle]. It uses only
/// `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`, `side`,
/// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`, `backgroundBuilder`
/// and `foregroundBuilder`.
///
/// ```dart
/// showBrutalCommandPalette(context, commands: commands)
/// ```
Future<void> showBrutalCommandPalette(
  BuildContext context, {
  required List<BrutalCommand> commands,
  String? hintText,
  BrutalStyle? style,
}) {
  // The theme round the button that opens it, as the look's dialogs take. From
  // a button on a row's ink it is the page's, as a menu's is.
  final theme =
      context.getInheritedWidgetOfExactType<BrutalInkScope>()?.page ??
      BrutalTheme.of(context);
  final dressed = brutalRouteTheme(context);
  return showRawCommandPalette(
    context: context,
    barrierColor: theme.colors.scrim,
    palette: (run) => BrutalCommandPalette(
      commands: commands,
      hintText: hintText,
      autofocus: true,
      style: style,
    )._body(run),
    surfaceBuilder: (context, palette) => dressed(
      Padding(
        padding: const EdgeInsets.all(BrutalSpacing.regular),
        child: Builder(builder: (context) => _panel(context, style, palette)),
      ),
    ),
  );
}
