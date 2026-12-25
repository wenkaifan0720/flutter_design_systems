/// Brutal's ways round an app beyond its bars: [BrutalBreadcrumb] (the path
/// in words and slashes), [BrutalPagination] and [BrutalStepProgress] (cells
/// on shared rules), [BrutalPageDots] (squares, the current one a bar),
/// [BrutalMenuBar] (a desk app's menus) and the command palette
/// ([BrutalCommandPalette], [showBrutalCommandPalette]).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart';
import 'lists.dart';
import 'localizations.dart';
import 'menu.dart';
import 'shared/on_ink.dart';
import 'shared/state_rule.dart';
import 'shared/pointer_rule.dart';
import 'surface.dart';
import 'text_field.dart';
import 'theme.dart';
import 'shared/slot.dart';

import 'shared/glyph_slot.dart';

/// One place on a [BrutalBreadcrumb]'s path.
@immutable
class BrutalCrumb {
  /// A place called [label]; [onPressed] goes back to it.
  const BrutalCrumb(this.label, {this.onPressed});

  /// Its name.
  final Widget label;

  /// Goes there; null for the page you are on.
  final VoidCallback? onPressed;
}

/// Where a page stands: the places above it as links, slashes between, the
/// page itself last in heavy words.
///
/// ```dart
/// BrutalBreadcrumb(crumbs: [BrutalCrumb(Text('Events'), onPressed: () => go(events)), const BrutalCrumb(Text('Low Tide'))])
/// ```
class BrutalBreadcrumb extends StatelessWidget {
  /// A path of [crumbs], the current page last.
  const BrutalBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The places, the top first.
  final List<BrutalCrumb> crumbs;

  /// What a screen reader calls the path as a whole; null says
  /// [BrutalLocalizations.breadcrumbLabel] ("Breadcrumb").
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.breadcrumbStyle]: `foreground` (the
  /// current page and the slashes) and `textStyle`. The links between read
  /// [BrutalThemeData.linkStyle].
  ///
  /// Reads only `foreground` and `textStyle`.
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
      child: RawChipGroup(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: BrutalSpacing.small,
        runSpacing: BrutalSpacing.tight,
        children: [
          for (final (i, crumb) in crumbs.indexed) ...[
            if (i > 0)
              ExcludeSemantics(
                child: Text(
                  '/',
                  style: style.copyWith(
                    color: layered.foregroundColor ?? c.textMuted,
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

/// A square cell on a strip's shared rules that is pressed: text colour while
/// chosen or pressed, the inset focus rule from the keyboard.
class _StripCell extends StatelessWidget {
  const _StripCell({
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
            child: CustomPaint(
              foregroundPainter: brutalCellMark(
                states,
                focus: lit ? c.paper : c.foreground,
                ink: ink,
              ),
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

/// [cells] butted on shared rules in a flat ruled strip, in [layers]'
/// `fill` and `edge`, and `minimumSize`'s height.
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

/// Pages of a list as cells on shared rules: back, the pages near the
/// current one (the first and last always, a gap as an ellipsis), next. The
/// current page is text colour.
///
/// Reads [style]'s `fill` (the strip, and a current or pressed cell in
/// those states), `edge`, `foreground`, `padding`, `minimumSize` (its
/// height), `textStyle` and `iconSize`, then
/// [BrutalThemeData.paginationStyle]'s.
///
/// ```dart
/// BrutalPagination(page: page, pageCount: 12, onPageChanged: (p) => setState(() => page = p))
/// ```
class BrutalPagination extends StatelessWidget {
  /// Pages 1 to [pageCount], at [page].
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
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  /// What a screen reader calls the strip as a whole; null says
  /// [BrutalLocalizations.paginationLabel] ("Pages").
  final String? semanticLabel;

  /// The current page, from 1.
  final int page;

  /// How many pages.
  final int pageCount;

  /// Called with the page to go to; null disables it.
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
                  onPressed: onPageChanged == null
                      ? null
                      : () => onPageChanged!(p),
                  chosen: p == page,
                  layers: layers,
                  semanticLabel: words.positionLabel(p, pageCount),
                  child: Text(words.formatDecimal(p)),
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

/// The steps of a task as cells on shared rules across the width: a step
/// done is text colour with a check, the current one carries a heavy bar at its
/// foot, those to come are grey.
///
/// Reads [style]'s `fill` (the box), `edge` (its rules, and the current
/// step's bar), `foreground` (the current step's words), `padding` and
/// `textStyle` (the names), then [BrutalThemeData.stepProgressStyle]'s.
///
/// ```dart
/// BrutalStepProgress(steps: const ['Tickets', 'Details', 'Pay'], currentStep: 1)
/// ```
class BrutalStepProgress extends StatelessWidget {
  /// [steps], at [currentStep] (from 0).
  const BrutalStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  });

  /// Its style, over [BrutalThemeData.stepProgressStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  /// Each step's name.
  final List<String> steps;

  /// The step being done, from 0; [steps]' length once all are done.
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
    final number = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${i + 1}'.padLeft(2, '0'),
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

/// Where a carousel or a run of pages stands: a small square a page, the
/// current one stretched to a bar. Given [onPageChanged], each is a button that
/// goes to its page.
///
/// Reads [style]'s `foreground` (selected for the current page's bar, and
/// the rest's squares), then [BrutalThemeData.pageDotsStyle]'s.
///
/// ```dart
/// BrutalPageDots(pageCount: 4, page: page, onPageChanged: goTo)
/// ```
class BrutalPageDots extends StatelessWidget {
  /// [pageCount] dots at [page].
  const BrutalPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.style,
  });

  /// Its style, over [BrutalThemeData.pageDotsStyle].
  ///
  /// Reads only `foreground`, `padding`, `mouseCursor` and `tapTargetSize`.
  final BrutalStyle? style;

  /// How many pages.
  final int pageCount;

  /// The current page, from 0.
  final int page;

  /// Goes to a page; null: the dots only show.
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

/// The rule after a menu bar's last menu, where the bar runs on past it:
/// where the menus fill the bar, the bar's own end rule closes the last.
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

/// One menu of a [BrutalMenuBar]: its name on the bar and its items.
@immutable
class BrutalMenuBarMenu {
  /// A menu called [label] holding [items].
  const BrutalMenuBarMenu(this.label, this.items);

  /// Its name on the bar.
  final String label;

  /// Its commands.
  final List<BrutalMenuItem> items;
}

/// A desk app's menus: their names in cells on a ruled bar, each dropping
/// a raised menu. An open menu's cell is text colour; the arrows move along the
/// bar and through the menus.
///
/// Reads [style]'s `fill` and `edge` for the bar, and `foreground`, `fill`
/// (an open or pressed cell's), `padding` and `textStyle` for its cells,
/// then [BrutalThemeData.menuBarStyle]'s; the menus it drops read
/// [BrutalThemeData.menuStyle].
///
/// ```dart
/// BrutalMenuBar(menus: [BrutalMenuBarMenu('Ticket', [BrutalMenuItem(label: Text('Print'), onPressed: printTicket)])])
/// ```
class BrutalMenuBar extends StatelessWidget {
  /// A bar of [menus].
  const BrutalMenuBar({super.key, required this.menus, this.style});

  /// The menus, start to end.
  final List<BrutalMenuBarMenu> menus;

  /// Its style, over [BrutalThemeData.menuBarStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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
        return CustomPaint(
          foregroundPainter: brutalCellMark(states, focus: ink, ink: ink),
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

/// A command a [BrutalCommandPalette] finds.
@immutable
class BrutalCommand {
  /// A command reading [label] that runs [onPressed].
  const BrutalCommand({
    required this.label,
    required this.onPressed,
    this.group,
    this.icon,
    this.shortcut,
    this.keywords = const [],
  });

  /// Its text.
  final String label;

  /// What it does; null shows it disabled.
  final VoidCallback? onPressed;

  /// The heading it stands under.
  final String? group;

  /// A glyph before the text.
  final Widget? icon;

  /// Its keys, shown at the row's end.
  final String? shortcut;

  /// Other words that find it.
  final List<String> keywords;
}

/// A field over a list of commands: typing narrows the list, the arrows
/// move through it and Enter runs one. [showBrutalCommandPalette] opens it
/// over the page; it also stands in a page as it is (a sidebar's search).
///
/// Its box reads [style]'s `fill`, `edge`, `padding` and `textStyle` (the
/// group headings), then [BrutalThemeData.commandPaletteStyle]'s; its field
/// reads [BrutalThemeData.textFieldStyle] and its rows
/// [BrutalThemeData.menuStyle].
///
/// ```dart
/// BrutalCommandPalette(commands: commands, onSelected: (c) => c.onPressed?.call())
/// ```
class BrutalCommandPalette extends StatelessWidget {
  /// A palette of [commands].
  const BrutalCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.emptyText,
    this.autofocus = false,
    this.style,
  });

  /// Its style, over [BrutalThemeData.commandPaletteStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  /// What it finds.
  final List<BrutalCommand> commands;

  /// Takes the command chosen; null runs its own `onPressed`.
  final ValueChanged<BrutalCommand>? onSelected;

  /// What the empty field says; null says the reader's word for search
  /// ([RawWidgetsLocalizations.searchFieldLabel], "Search").
  final String? hintText;

  /// What the list says when nothing matches; null says the reader's word
  /// ([RawWidgetsLocalizations.noResultsLabel], "No results").
  final String? emptyText;

  /// {@macro design.autofocus}
  final bool autofocus;

  RawCommandPalette _body(ValueChanged<RawCommand>? run) => RawCommandPalette(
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
    layoutBuilder: (context, field, results) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field,
        const SizedBox(height: BrutalSpacing.small),
        // The results take what room is left and scroll in it.
        Flexible(child: results),
      ],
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

/// A palette's raised box.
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

/// Opens [commands] as a palette over the page, under the look's scrim;
/// the command chosen runs once it has closed. Escape or a press on the
/// scrim closes it.
///
/// [style] reads only `fill`, `foreground`, `iconColor`, `edge`, `side`,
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
  return showRawCommandPalette(
    context: context,
    barrierColor: theme.colors.scrim,
    palette: (run) => BrutalCommandPalette(
      commands: commands,
      hintText: hintText,
      autofocus: true,
      style: style,
    )._body(run),
    surfaceBuilder: (context, palette) => BrutalTheme(
      data: theme,
      child: Padding(
        padding: const EdgeInsets.all(BrutalSpacing.regular),
        child: Builder(builder: (context) => _panel(context, style, palette)),
      ),
    ),
  );
}
