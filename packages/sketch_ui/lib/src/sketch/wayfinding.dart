/// Sketch's wayfinding: a breadcrumb trail, page keys, a step line, page
/// dots, a desktop menu bar and a command palette.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'actions.dart' show SketchLink;
import 'button.dart';
import 'icons.dart';
import 'parts/field_box.dart';
import 'parts/menu.dart';
import 'parts/spring.dart';
import 'parts/state_wash.dart';
import 'pencil.dart';
import 'popovers.dart' show SketchMenuItem;
import 'theme.dart';

const double _key = 40;

/// One place in a [SketchBreadcrumb].
///
/// {@category Shell and navigation}
@immutable
class SketchCrumb {
  /// A place named [label]; [onPressed] goes back to it.
  const SketchCrumb({required this.label, this.onPressed});

  /// Its name.
  final String label;

  /// What a press does; null: it is only said.
  final VoidCallback? onPressed;

  @override
  String toString() => 'SketchCrumb($label)';
}

/// A breadcrumb trail: the places above the reader's as underlined links,
/// a short pencil slash between them, the current place last in plain ink
/// (said as the current one). It wraps where it runs out of room.
///
/// ```dart
/// SketchBreadcrumb(crumbs: [SketchCrumb(label: 'Library', onPressed: goLibrary), SketchCrumb(label: 'Middlemarch')])
/// ```
///
/// {@category Shell and navigation}
class SketchBreadcrumb extends StatelessWidget {
  /// A trail of [crumbs], the current place last.
  const SketchBreadcrumb({super.key, required this.crumbs});

  /// The places, outermost first.
  final List<SketchCrumb> crumbs;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: SketchSpacing.small,
        children: [
          for (final (i, crumb) in crumbs.indexed) ...[
            if (i > 0)
              ExcludeSemantics(
                child: CustomPaint(
                  size: const Size(8, 16),
                  painter: _SlashPainter(
                    color: c.inkFaint,
                    seed: i,
                    roughness: theme.effects.line,
                  ),
                ),
              ),
            if (i < crumbs.length - 1 && crumb.onPressed != null)
              SketchLink(crumb.label, onPressed: crumb.onPressed)
            else
              Semantics(
                selected: i == crumbs.length - 1,
                child: Text(
                  crumb.label,
                  style: theme.textTheme.strong.copyWith(color: c.ink),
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
    properties.add(IterableProperty<SketchCrumb>('crumbs', crumbs));
  }
}

class _SlashPainter extends CustomPainter {
  const _SlashPainter({
    required this.color,
    required this.seed,
    required this.roughness,
  });

  final Color color;
  final int seed;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Path();
    SketchPencil.stroke(
      p,
      SketchRandom(seed + 0x2f),
      Offset(size.width - 1, 1),
      Offset(1, size.height - 1),
      0.8 * roughness,
      0,
    );
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_SlashPainter old) =>
      old.color != color || old.seed != seed || old.roughness != roughness;
}

/// The pages a key row shows round [page]: the first, the last, the
/// current with [siblings] each side, null where a run is left out.
List<int?> _pagesShown(int page, int count, {required int siblings}) {
  final shown = <int>{1, count};
  for (var p = page - siblings; p <= page + siblings; p++) {
    if (p >= 1 && p <= count) shown.add(p);
  }
  final sorted = shown.toList()..sort();
  final out = <int?>[];
  for (final (i, p) in sorted.indexed) {
    if (i > 0) {
      final gap = p - sorted[i - 1];
      if (gap == 2) {
        out.add(p - 1);
      } else if (gap > 2) {
        out.add(null);
      }
    }
    out.add(p);
  }
  return out;
}

/// Page keys: back and on, the first and last pages and those round the
/// current one as figures, a run left out as an ellipsis. The current
/// page is circled in the ink and said as the current one; a narrow row
/// shows fewer keys.
///
/// ```dart
/// SketchPagination(page: page, pageCount: 12, onPageChanged: setPage)
/// ```
///
/// {@category Shell and navigation}
class SketchPagination extends StatelessWidget {
  /// Pages 1 to [pageCount], [page] current.
  const SketchPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
  }) : assert(pageCount >= 1, 'there is a page'),
       assert(page >= 1 && page <= pageCount, 'page is one of them');

  /// The current page, from 1.
  final int page;

  /// How many pages there are.
  final int pageCount;

  /// A page chosen; null turns the keys off.
  final ValueChanged<int>? onPageChanged;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget turn(bool next) {
      final to = next ? page + 1 : page - 1;
      final can = to >= 1 && to <= pageCount && onPageChanged != null;
      return SketchIconButton(
        onPressed: can ? () => onPageChanged!(to) : null,
        semanticLabel: next ? words.nextPageTooltip : words.previousPageTooltip,
        icon: SketchIcon(
          next == rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final room = box.maxWidth - 2 * (_key + SketchSpacing.tight);
        final siblings = room >= 7 * (_key + 2) ? 1 : 0;
        return Semantics(
          container: true,
          explicitChildNodes: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              turn(false),
              const SizedBox(width: SketchSpacing.tight),
              Flexible(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final p in _pagesShown(
                        page,
                        pageCount,
                        siblings: siblings,
                      ))
                        if (p == null)
                          SizedBox(
                            width: 24,
                            height: _key,
                            child: Center(
                              child: ExcludeSemantics(
                                child: Text(
                                  '…',
                                  style: theme.textTheme.body.copyWith(
                                    color: c.inkMuted,
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          _PageKey(
                            label: words.formatDecimal(p),
                            semanticLabel: words.positionLabel(p, pageCount),
                            current: p == page,
                            onPressed: onPageChanged == null || p == page
                                ? null
                                : () => onPageChanged!(p),
                          ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: SketchSpacing.tight),
              turn(true),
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

class _PageKey extends StatelessWidget {
  const _PageKey({
    required this.label,
    required this.semanticLabel,
    required this.current,
    required this.onPressed,
  });

  final String label;
  final String semanticLabel;
  final bool current;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      semanticSelected: current,
      excludeSemantics: true,
      enabled: onPressed != null || current,
      builder: (context, states, _) => SizedBox(
        width: _key,
        height: _key,
        child: SketchStateWash(
          wash: current
              ? null
              : states.contains(WidgetState.pressed)
              ? c.pressWash
              : states.contains(WidgetState.hovered)
              ? c.hoverWash
              : null,
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: SketchFrame(
              seed: sketchSeed('page$label'),
              ink: SketchInk(
                round: true,
                fill: current ? c.accent : null,
                edge: current ? c.accent : null,
                stroke: theme.stroke,
              ),
              child: Center(
                child: SketchScribble(
                  shown: states.contains(WidgetState.focused),
                  seed: label.hashCode,
                  color: current ? c.onAccent : null,
                  child: Text(
                    label,
                    style: theme.textTheme.figure.copyWith(
                      color: current
                          ? c.onAccent
                          : states.contains(WidgetState.disabled)
                          ? c.inkDisabled
                          : c.ink,
                    ),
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

/// A step line: each step a pencil circle on one line, the steps done
/// ticked in the ink, the current one inked in, those to come in pencil;
/// each name under its circle. A screen reader hears "Step 2 of 4" with
/// the name, and which is the current one.
///
/// ```dart
/// SketchStepProgress(steps: const ['Book', 'Pace', 'Reminders'], currentStep: 1)
/// ```
///
/// {@category Shell and navigation}
class SketchStepProgress extends StatelessWidget {
  /// [steps] by name, [currentStep] (from 0) the one the reader is on.
  const SketchStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
  }) : assert(currentStep >= 0, 'a step from 0');

  /// The steps' names, in order.
  final List<String> steps;

  /// The step the reader is on, from 0; [steps].length when all are done.
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    const dot = 28.0;
    // A step's figure grows with the text up to 1.3 times (as a calendar's
    // day does), so it stays inside its circle.
    final figures = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final names = _namesScaler(context, box.maxWidth, theme);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, name) in steps.indexed)
                Expanded(
                  child: Semantics(
                    label: '$name, ${words.positionLabel(i + 1, steps.length)}',
                    selected: i == currentStep,
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        SizedBox(
                          height: dot,
                          child: CustomPaint(
                            painter: _StepLinePainter(
                              before: i > 0,
                              after: i < steps.length - 1,
                              doneBefore: i <= currentStep,
                              doneAfter: i < currentStep,
                              ink: c.accent,
                              pencil: c.hairline,
                              gap: dot / 2 + 4,
                              seed: i,
                              rtl:
                                  Directionality.of(context) ==
                                  TextDirection.rtl,
                              roughness: theme.effects.line,
                            ),
                            child: Center(
                              child: SizedBox.square(
                                dimension: dot,
                                child: SketchFrame(
                                  seed: sketchSeed('step$i'),
                                  ink: SketchInk(
                                    round: true,
                                    fill: i == currentStep
                                        ? c.accent
                                        : c.surface,
                                    edge: i <= currentStep
                                        ? c.accent
                                        : c.pencil,
                                    stroke: theme.stroke,
                                  ),
                                  child: Center(
                                    child: i < currentStep
                                        ? CustomPaint(
                                            size: const Size(13, 11),
                                            painter: SketchTickPainter(
                                              c.accent,
                                              roughness: theme.effects.line,
                                            ),
                                          )
                                        : Text(
                                            words.formatDecimal(i + 1),
                                            maxLines: 1,
                                            softWrap: false,
                                            textScaler: figures,
                                            style: theme.textTheme.labelSmall
                                                .copyWith(
                                                  color: i == currentStep
                                                      ? c.onAccent
                                                      : c.inkMuted,
                                                ),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: SketchSpacing.small),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: SketchSpacing.tight,
                          ),
                          child: Text(
                            name,
                            textAlign: TextAlign.center,
                            textScaler: names,
                            style: theme.textTheme.bodySmall.copyWith(
                              color: i == currentStep ? c.ink : c.inkMuted,
                              fontWeight: i == currentStep
                                  ? FontWeight.w600
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // The names' scaler: the text's, unless one of their words can't fit its
  // step at it; then all names are set smaller, the same size, until the
  // widest word fits (never below 100%), so a name breaks between words.
  TextScaler _namesScaler(
    BuildContext context,
    double width,
    SketchThemeData theme,
  ) {
    final scaler = MediaQuery.textScalerOf(context);
    if (!width.isFinite || steps.isEmpty) return scaler;
    final room = width / steps.length - 2 * SketchSpacing.tight;
    final direction = Directionality.of(context);
    var widest = 0.0;
    for (final (i, name) in steps.indexed) {
      final style = theme.textTheme.bodySmall.copyWith(
        fontWeight: i == currentStep ? FontWeight.w600 : null,
      );
      for (final word in name.split(RegExp(r'\s+'))) {
        final painter = TextPainter(
          text: TextSpan(text: word, style: style),
          textDirection: direction,
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        widest = math.max(widest, painter.width);
        painter.dispose();
      }
    }
    if (widest <= room) return scaler;
    final size = theme.textTheme.bodySmall.fontSize ?? 14;
    final now = scaler.scale(size) / size;
    return TextScaler.linear(math.max(math.min(1.0, now), now * room / widest));
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('steps', steps))
      ..add(IntProperty('currentStep', currentStep));
  }
}

// The line through a step's cell: in from the side before, out to the side
// after, broken round the circle; inked where the steps are done.
class _StepLinePainter extends CustomPainter {
  const _StepLinePainter({
    required this.before,
    required this.after,
    required this.doneBefore,
    required this.doneAfter,
    required this.ink,
    required this.pencil,
    required this.gap,
    required this.seed,
    required this.rtl,
    required this.roughness,
  });

  final bool before;
  final bool after;
  final bool doneBefore;
  final bool doneAfter;
  final Color ink;
  final Color pencil;
  final double gap;
  final int seed;
  final bool rtl;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final mid = size.width / 2;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    void run(double a, double b, bool done, int s) {
      if (b - a < 2) return;
      final p = Path();
      SketchPencil.stroke(
        p,
        SketchRandom(s),
        Offset(a, y),
        Offset(b, y),
        1.4 * roughness,
        0,
      );
      canvas.drawPath(
        p,
        pen
          ..color = done ? ink : pencil
          ..strokeWidth = done ? 2 : 1.3,
      );
    }

    final startSide = rtl ? after : before;
    final endSide = rtl ? before : after;
    final startDone = rtl ? doneAfter : doneBefore;
    final endDone = rtl ? doneBefore : doneAfter;
    if (startSide) run(0, mid - gap, startDone, seed * 7 + 1);
    if (endSide) run(mid + gap, size.width, endDone, seed * 7 + 2);
  }

  @override
  bool shouldRepaint(_StepLinePainter old) =>
      old.before != before ||
      old.after != after ||
      old.doneBefore != doneBefore ||
      old.doneAfter != doneAfter ||
      old.ink != ink ||
      old.pencil != pencil ||
      old.rtl != rtl ||
      old.roughness != roughness;
}

/// Page dots: one pencil dot a page, the current one inked and larger.
/// With [onPageChanged] each dot is a key ("2 of 5"); without, the row is
/// said once as where the reader is.
///
/// ```dart
/// SketchPageDots(pageCount: 4, page: page, onPageChanged: setPage)
/// ```
///
/// {@category Shell and navigation}
class SketchPageDots extends StatelessWidget {
  /// [pageCount] dots, [page] current.
  const SketchPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
  }) : assert(page >= 0 && page < pageCount, 'page is one of them');

  /// How many pages.
  final int pageCount;

  /// The current page, from 0.
  final int page;

  /// A page chosen; null: the dots only show.
  final ValueChanged<int>? onPageChanged;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    Widget dot(int i, Set<WidgetState> states) => SketchSpringValue(
      value: i == page ? 1 : 0,
      spring: SketchMotion.state,
      builder: (context, t, _) => SizedBox.square(
        dimension: 20,
        child: Center(
          child: SketchScribble(
            shown: states.contains(WidgetState.focused),
            seed: i,
            child: SizedBox.square(
              dimension: 8 + 4 * t,
              child: SketchFrame(
                seed: sketchSeed('dot$i'),
                ink: SketchInk(
                  round: true,
                  fill: Color.lerp(c.surface, c.accent, t),
                  edge: Color.lerp(c.pencil, c.accent, t),
                  stroke: theme.stroke,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      label: words.positionLabel(page + 1, pageCount),
      explicitChildNodes: onPageChanged != null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < pageCount; i++)
            onPageChanged == null
                ? ExcludeSemantics(child: dot(i, const {}))
                : RawButton(
                    onPressed: i == page ? null : () => onPageChanged!(i),
                    enabled: true,
                    semanticLabel: words.positionLabel(i + 1, pageCount),
                    semanticSelected: i == page,
                    excludeSemantics: true,
                    builder: (context, states, _) =>
                        RawTapTargetPadding(child: dot(i, states)),
                  ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page));
  }
}

/// One menu of a [SketchMenuBar].
///
/// {@category Shell and navigation}
@immutable
class SketchMenuBarMenu {
  /// A menu named [label] holding [items].
  const SketchMenuBarMenu({required this.label, required this.items});

  /// Its name on the bar.
  final String label;

  /// What it holds.
  final List<SketchMenuItem> items;

  @override
  String toString() => 'SketchMenuBarMenu($label)';
}

/// The desktop's menu bar: a strip of paper ruled in pencil under it, each
/// menu's name in the hand; the open one washed, its menu on a sheet under
/// it. The arrows walk the bar and its menus.
///
/// ```dart
/// SketchMenuBar(menus: [SketchMenuBarMenu(label: 'Book', items: [SketchMenuItem(label: 'New book', onPressed: addBook)])])
/// ```
///
/// {@category Shell and navigation}
class SketchMenuBar extends StatelessWidget {
  /// A bar of [menus].
  const SketchMenuBar({super.key, required this.menus, this.semanticLabel});

  /// The menus, in order.
  final List<SketchMenuBarMenu> menus;

  /// What a screen reader calls the bar.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return RawMenuBar(
      semanticLabel: semanticLabel,
      menus: [
        for (final menu in menus)
          RawMenuEntry(
            label: menu.label,
            children: [
              for (final item in menu.items)
                RawMenuEntry(
                  label: item.label,
                  onPressed: item.onPressed,
                  shortcut: item.shortcut,
                  isDestructiveAction: item.isDestructiveAction,
                  data: item,
                ),
            ],
          ),
      ],
      // The menus wrap onto a second line where their words outgrow the
      // width (twice the text on a phone), each at least a key tall.
      barBuilder: (context, items) => SketchRule(
        color: c.hairline,
        side: AxisDirection.down,
        seed: 0x6d62,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final item in items)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(
                      RawTapTargets.of(context).touch.height,
                      _key,
                    ),
                  ),
                  child: item,
                ),
            ],
          ),
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          return sketchMenuEntryRow(entry, states);
        }
        final open =
            states.contains(WidgetState.selected) ||
            states.contains(WidgetState.pressed);
        final wash = open
            ? c.pressWash
            : states.contains(WidgetState.hovered)
            ? c.hoverWash
            : null;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: wash,
            borderRadius: const BorderRadius.all(Radius.circular(4)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SketchSpacing.medium,
            ),
            child: Center(
              widthFactor: 1,
              child: SketchScribble(
                shown: states.contains(WidgetState.focused),
                seed: sketchSeed(entry.label),
                child: Text(
                  entry.label,
                  maxLines: 1,
                  style: theme.textTheme.label.copyWith(
                    color: open ? c.accent : c.ink,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) => SketchPanelReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: sketchMenuMinWidth,
            maxWidth: sketchMenuMaxWidth,
          ),
          child: IntrinsicWidth(
            child: SketchPanel(
              maxHeight: info.maxSize.height.clamp(120.0, 420.0),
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
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<SketchMenuBarMenu>('menus', menus));
  }
}

/// One command of a [SketchCommandPalette].
///
/// {@category Shell and navigation}
@immutable
class SketchCommand {
  /// A command named [label] that does [onPressed].
  const SketchCommand({
    required this.label,
    required this.onPressed,
    this.group,
    this.icon,
    this.shortcut,
    this.keywords = const [],
  });

  /// Its name.
  final String label;

  /// What it does; null shows it off.
  final VoidCallback? onPressed;

  /// The heading it is listed under.
  final String? group;

  /// Its glyph.
  final IconData? icon;

  /// Its keys, as the reader's keyboard writes them (⌘N).
  final String? shortcut;

  /// Other words it is found by.
  final List<String> keywords;

  @override
  String toString() => 'SketchCommand($label)';
}

/// A command palette: a search box over the commands it finds, grouped
/// under hand-lettered headings, on a sheet of paper. Up and Down walk
/// the list (the lit row washed); Enter runs it.
/// [showSketchCommandPalette] opens it over the page.
///
/// ```dart
/// SketchCommandPalette(commands: [SketchCommand(label: 'New book', onPressed: addBook)])
/// ```
///
/// {@category Shell and navigation}
class SketchCommandPalette extends StatelessWidget {
  /// A palette of [commands].
  const SketchCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.emptyText,
    this.autofocus = false,
  });

  /// The commands it searches.
  final List<SketchCommand> commands;

  /// A command run (after its own [SketchCommand.onPressed]).
  final ValueChanged<SketchCommand>? onSelected;

  /// What the empty box says; null: the app's word for search.
  final String? hintText;

  /// What it says when nothing matches; null: the app's "No results".
  final String? emptyText;

  /// Whether the box takes the focus once built.
  final bool autofocus;

  RawCommandPalette _body(BuildContext context, ValueChanged<RawCommand>? run) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final said = hintText ?? words.searchFieldLabel;
    return RawCommandPalette(
      commands: [
        for (final command in commands)
          RawCommand(
            label: command.label,
            onPressed: command.onPressed,
            group: command.group,
            keywords: command.keywords,
            shortcut: command.shortcut,
            enabled: command.onPressed != null,
            data: command,
          ),
      ],
      autofocus: autofocus,
      onSelected: run,
      fieldBuilder: (context, field) => Semantics(
        container: true,
        textField: true,
        label: said,
        child: SketchFocusShown(
          node: field.focusNode,
          builder: (context, focused, shown) => SketchFieldBox(
            focused: focused,
            focusShown: shown,
            seed: 0x6370,
            padding: const EdgeInsetsDirectional.only(start: 12, end: 14),
            child: Row(
              children: [
                SketchIcon(LucideIcons.search, size: 18, color: c.inkMuted),
                const SizedBox(width: SketchSpacing.small),
                Expanded(
                  child: SketchEditable(
                    controller: field.controller,
                    focusNode: field.focusNode,
                    hintText: said,
                    onEditingComplete: field.submit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      itemBuilder: (context, command, states) {
        final given = command.data! as SketchCommand;
        final highlighted = states.contains(WidgetState.focused);
        // The row Enter runs keeps the press wash, and the zigzag under its
        // words once a key has moved (the look's focus); a row under the
        // pointer alone takes the lighter hover wash.
        return _PaletteRow(
          highlighted: highlighted,
          builder: (context, shown) => SketchMenuRow(
            label: given.label,
            enabled: command.enabled,
            leading: given.icon == null ? null : SketchIcon(given.icon),
            trailing: given.shortcut == null ? null : Text(given.shortcut!),
            focused: shown,
            lit: highlighted || states.contains(WidgetState.pressed),
            hovered: states.contains(WidgetState.hovered),
          ),
        );
      },
      groupBuilder: (context, group) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          SketchSpacing.medium,
          SketchSpacing.medium,
          SketchSpacing.medium,
          SketchSpacing.tight,
        ),
        child: Semantics(
          header: true,
          child: Text(
            group,
            style: theme.textTheme.labelSmall.copyWith(color: c.inkMuted),
          ),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.all(SketchSpacing.medium),
        child: Text(
          emptyText ?? words.noResultsLabel,
          style: theme.textTheme.bodySmall.copyWith(color: c.inkMuted),
        ),
      ),
      layoutBuilder: (context, field, results) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          const SizedBox(height: SketchSpacing.small),
          Flexible(child: results),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _palettePanel(
    _body(
      context,
      onSelected == null ? null : (c) => onSelected!(c.data! as SketchCommand),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('commands', commands.length))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// A command palette's row, told whether its highlight shows as focus: the
// highlighted row, once the last input was a key.
class _PaletteRow extends StatefulWidget {
  const _PaletteRow({required this.highlighted, required this.builder});

  final bool highlighted;

  final Widget Function(BuildContext context, bool shown) builder;

  @override
  State<_PaletteRow> createState() => _PaletteRowState();
}

class _PaletteRowState extends State<_PaletteRow> {
  bool _shown = false;
  bool _quiet = true;
  late final RawFocusShown _watch = RawFocusShown((shown) {
    if (_quiet) {
      _shown = shown;
    } else if (mounted && shown != _shown) {
      setState(() => _shown = shown);
    }
  });

  @override
  void initState() {
    super.initState();
    _watch.onFocusChange(widget.highlighted);
    _quiet = false;
  }

  @override
  void didUpdateWidget(_PaletteRow old) {
    super.didUpdateWidget(old);
    if (old.highlighted == widget.highlighted) return;
    _quiet = true;
    _watch.onFocusChange(widget.highlighted);
    _quiet = false;
  }

  @override
  void dispose() {
    _watch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, widget.highlighted && _shown);
}

Widget _palettePanel(Widget child) => ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 560),
  child: SketchPanel(
    padding: const EdgeInsets.all(SketchSpacing.small),
    child: child,
  ),
);

/// Opens a [SketchCommandPalette] of [commands] over the page, the page
/// dimmed under it; a command chosen closes it and runs.
///
/// ```dart
/// showSketchCommandPalette(context, commands: [SketchCommand(label: 'New book', onPressed: addBook)])
/// ```
///
/// {@category Shell and navigation}
Future<void> showSketchCommandPalette(
  BuildContext context, {
  required List<SketchCommand> commands,
  String? hintText,
}) {
  final theme = SketchTheme.of(context);
  return showRawCommandPalette(
    context: context,
    barrierColor: theme.colors.scrim,
    palette: (run) => SketchCommandPalette(
      commands: commands,
      hintText: hintText,
      autofocus: true,
    )._body(context, run),
    surfaceBuilder: (context, palette) => SketchTheme(
      data: theme,
      child: Padding(
        padding: const EdgeInsets.all(SketchSpacing.regular),
        child: _palettePanel(palette),
      ),
    ),
  );
}
