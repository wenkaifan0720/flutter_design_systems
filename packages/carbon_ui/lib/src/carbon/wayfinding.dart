/// Carbon's wayfinding: a breadcrumb trail, page keys, a step line, page
/// dots, a desktop menu bar and a command palette.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart' show CarbonLink;
import 'icons.dart';
import 'parts/words.dart';
import 'parts/field_box.dart';
import 'parts/menu.dart';
import 'parts/spring.dart';
import 'parts/styled.dart';
import 'layer.dart';
import 'popovers.dart' show CarbonMenu, CarbonMenuItem, CarbonTooltip;
import 'theme.dart';

const double _key = 40;

/// One place in a [CarbonBreadcrumb].
///
/// {@category Shell and navigation}
@immutable
class CarbonCrumb {
  /// A place named [label]; [onPressed] goes back to it.
  const CarbonCrumb({required this.label, this.onPressed});

  /// Its name.
  final String label;

  /// What a press does; null: it is only said.
  final VoidCallback? onPressed;

  @override
  String toString() => 'CarbonCrumb($label)';
}

/// Carbon's breadcrumb (`Breadcrumb`): the places above the reader's as
/// `link-primary` links in `body-compact-01`, a `/` 8 after each and 8
/// before the next (after the last too, unless [trailingSlash] is false), a
/// place with no [CarbonCrumb.onPressed] in `text-primary` and said as the
/// current page. It wraps where it runs out of space.
///
/// ```dart
/// CarbonBreadcrumb(crumbs: [CarbonCrumb(label: 'Library', onPressed: goLibrary), CarbonCrumb(label: 'Middlemarch')])
/// ```
///
/// {@category Shell and navigation}
class CarbonBreadcrumb extends StatelessWidget {
  /// A trail of [crumbs], the outermost first.
  const CarbonBreadcrumb({
    super.key,
    required this.crumbs,
    this.trailingSlash = true,
    this.style,
  });

  /// The places, outermost first.
  final List<CarbonCrumb> crumbs;

  /// Whether a slash follows the last place too (Carbon's, unless
  /// `noTrailingSlash`).
  final bool trailingSlash;

  /// Overrides, over [CarbonThemeData.breadcrumbStyle]: the current place's
  /// words ([RawStyle.foregroundColor], [RawStyle.textStyle]), the slashes' text colour
  /// ([RawStyle.sideColor]) and the trail's space ([RawStyle.padding]). The places
  /// above are links, as [CarbonThemeData.linkStyle] draws them. `fill`,
  /// `overlay`, `shape`, `borderRadius`, `corners` and `shadows` don't
  /// apply: a trail is words on the page.
  ///
  /// Reads only `foreground`, `edge`, `padding` and `textStyle`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.breadcrumbStyle], const {});
    final room = layered.padding(Directionality.of(context));
    final words = theme.textTheme.bodyCompact01.merge(layered.textStyle);
    final slash = ExcludeSemantics(
      child: Text(
        '/',
        style: words.copyWith(color: layered.sideColor ?? c.textPrimary),
      ),
    );
    final last = crumbs.length - 1;
    final trail = Semantics(
      container: true,
      explicitChildNodes: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final (i, crumb) in crumbs.indexed)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // A crumb too long for the row wraps (Carbon's trail wraps
                // between crumbs: `flex-wrap: wrap`).
                Flexible(
                  child: crumb.onPressed != null
                      ? CarbonLink(
                          Text(crumb.label),
                          onPressed: crumb.onPressed,
                        )
                      : Semantics(
                          selected: true,
                          child: Text(
                            crumb.label,
                            style: words.copyWith(
                              color: layered.foregroundColor ?? c.textPrimary,
                            ),
                          ),
                        ),
                ),
                if (i < last || trailingSlash) ...[
                  const SizedBox(width: CarbonSpacing.spacing03),
                  slash,
                ],
                if (i < last) const SizedBox(width: CarbonSpacing.spacing03),
              ],
            ),
        ],
      ),
    );
    return room == null ? trail : Padding(padding: room, child: trail);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<CarbonCrumb>('crumbs', crumbs))
      ..add(
        FlagProperty(
          'trailingSlash',
          value: trailingSlash,
          ifFalse: 'no trailing slash',
        ),
      );
  }
}

// Carbon's `PaginationNav` cuts: how many pages are left out before and
// after the run round [page] (from 0) when [shown] keys fit, the first and
// the last page and each run's overflow key among them.
({int front, int back}) _cuts(int page, int count, int shown) {
  if (shown >= count) return (front: 0, back: 0);
  final split = (shown / 2).ceil() - 1;
  var front = page + 1 - split;
  var back = count - page - (shown - split) + 1;
  if (front <= 1) {
    back -= front <= 0 ? front.abs() + 1 : 0;
    front = 0;
  }
  if (back <= 1) {
    front -= back <= 0 ? back.abs() + 1 : 0;
    back = 0;
  }
  return (front: math.max(0, front), back: math.max(0, back));
}

// Carbon's `PaginationNav`, size lg: 48 square keys.
const double _navKey = 48;

/// Carbon's pagination nav (`PaginationNav`): a caret key back, the
/// pages as 48 square keys in `body-compact-01`, a caret key on. The
/// current page reads semibold over a 16 x 4 `border-interactive` bar and
/// is said as the current one; a run of pages left out folds into an
/// overflow key that lists them. At most [itemsShown] keys stand between
/// the carets (Carbon's 10).
///
/// ```dart
/// CarbonPagination(page: page, pageCount: 12, onPageChanged: setPage)
/// ```
///
/// {@category Shell and navigation}
class CarbonPagination extends StatelessWidget {
  /// Pages 1 to [pageCount], [page] current.
  const CarbonPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
    this.itemsShown = 10,
    this.style,
  }) : assert(pageCount >= 1, 'there is a page'),
       assert(page >= 1 && page <= pageCount, 'page is one of them'),
       assert(itemsShown >= 4, 'at least four keys');

  /// The current page, from 1.
  final int page;

  /// How many pages there are.
  final int pageCount;

  /// A page chosen; null turns the keys off.
  final ValueChanged<int>? onPageChanged;

  /// The most page keys between the carets, overflow keys among them.
  final int itemsShown;

  /// Overrides, over [CarbonThemeData.paginationStyle], for each key's
  /// state (selected for the current page, hovered, pressed, focused,
  /// disabled): its overlay ([RawStyle.overlayColor]), its figure
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), its size (48 square of
  /// its own) and its pointer ([RawStyle.mouseCursor]); the carets' text colour
  /// ([RawStyle.iconColor]).
  ///
  /// Reads only `foreground`, `iconColor`, `overlay`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `mouseCursor`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, CarbonTheme.of(context).paginationStyle];
    final change = onPageChanged;
    Widget pageKey(int p) => _PageKey(
      layers: layers,
      semanticLabel: words.positionLabel(p, pageCount),
      current: p == page,
      // The current page stays a key among its neighbours, as Carbon's
      // PaginationNav keeps it (aria-current on an enabled button): the same
      // click, and a press on it changes nothing.
      onPressed: change == null
          ? null
          : p == page
          ? () {}
          : () => change(p),
      child: Text(words.formatDecimal(p)),
    );
    Widget overflow(int from, int to) => CarbonMenu(
      semanticLabel: words.moreButtonTooltip,
      items: [
        for (var p = from; p <= to; p++)
          CarbonMenuItem(
            label: words.formatDecimal(p),
            onPressed: change == null ? null : () => change(p),
          ),
      ],
      builder: (context, toggle, open) => _PageKey(
        layers: layers,
        semanticLabel: words.moreButtonTooltip,
        current: false,
        onPressed: change == null ? null : toggle,
        child: const CarbonIcon(CarbonIcons.overflowMenuHorizontal, size: 16),
      ),
    );
    Widget turn(bool next) {
      final to = next ? page + 1 : page - 1;
      final can = to >= 1 && to <= pageCount && change != null;
      return _PageKey(
        layers: layers,
        semanticLabel: next ? words.nextPageTooltip : words.previousPageTooltip,
        current: false,
        onPressed: can ? () => change(to) : null,
        child: _Caret(next: next),
      );
    }

    // Carbon's itemsShown, fewer where the keys would not fit (4 at least,
    // as Carbon's own least), so the turn keys stay on screen.
    return LayoutBuilder(
      builder: (context, box) {
        final fit = box.maxWidth.isFinite
            ? (box.maxWidth / _navKey).floor() - 2
            : itemsShown;
        final shown = math.max(math.min(itemsShown, fit), 4);
        final cut = _cuts(page - 1, pageCount, shown);
        final middleFrom = cut.front > 0 ? cut.front + 2 : 2;
        final middleTo = pageCount - cut.back - 1;
        return Semantics(
          container: true,
          explicitChildNodes: true,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                turn(false),
                pageKey(1),
                if (cut.front > 0) overflow(2, cut.front + 1),
                for (var p = middleFrom; p <= middleTo; p++) pageKey(p),
                if (cut.back > 0) overflow(pageCount - cut.back, pageCount - 1),
                if (pageCount > 1) pageKey(pageCount),
                turn(true),
              ],
            ),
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
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('itemsShown', itemsShown, defaultValue: 10));
  }
}

// Carbon's `caret--left` and `caret--right` (16 of a 32 grid: a triangle
// from (20,8) to (10,16) to (20,24)), drawn in the icon ink; they turn with
// the reading direction.
class _Caret extends StatelessWidget {
  const _Caret({required this.next});

  final bool next;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return CustomPaint(
      size: const Size.square(16),
      painter: _CaretPainter(
        color: icon.color ?? const Color(0xFF000000),
        right: next != rtl,
      ),
    );
  }
}

class _CaretPainter extends CustomPainter {
  const _CaretPainter({required this.color, required this.right});

  final Color color;
  final bool right;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 32;
    final path = right
        ? (Path()
            ..moveTo(12 * s, 8 * s)
            ..lineTo(22 * s, 16 * s)
            ..lineTo(12 * s, 24 * s))
        : (Path()
            ..moveTo(20 * s, 24 * s)
            ..lineTo(10 * s, 16 * s)
            ..lineTo(20 * s, 8 * s));
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CaretPainter old) =>
      old.color != color || old.right != right;
}

// A key of Carbon's pagination nav: 48 square, `background-hover` under a
// pointer, Carbon's 2 px inset `focus` outline after a key; the current
// page semibold over a 16 x 4 `border-interactive` bar.
class _PageKey extends StatelessWidget {
  const _PageKey({
    required this.layers,
    required this.semanticLabel,
    required this.current,
    required this.onPressed,
    required this.child,
  });

  final List<RawStyle?> layers;
  final String semanticLabel;
  final bool current;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      semanticSelected: current,
      excludeSemantics: true,
      enabled: onPressed != null || current,
      // The shown page of a bar that is off takes no press and is not off
      // itself: the arrow.
      mouseCursor: onPressed == null && current
          ? MouseCursor.defer
          : carbonCursor(layers),
      builder: (context, given, _) {
        final states = {...given, if (current) WidgetState.selected};
        final layered = RawStyleOf(layers, states);
        final face = carbonIndicatorSize(layered, const Size.square(_navKey));
        final off = states.contains(WidgetState.disabled) && !current;
        final ink = off
            ? c.textDisabled
            : layered.foregroundColor ?? c.textPrimary;
        return SizedBox.fromSize(
          size: face,
          child: CarbonFocusBorder(
            shown: states.contains(WidgetState.focused),
            child: ColoredBox(
              // Held, `background-active`, as Carbon's ghost key: a finger
              // draws no hover.
              color:
                  layered.overlayColor?.resolve(states) ??
                  (off
                      ? const Color(0x00000000)
                      : states.contains(WidgetState.pressed)
                      ? c.backgroundActive
                      : states.contains(WidgetState.hovered)
                      ? c.backgroundHover
                      : const Color(0x00000000)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: 16,
                        color:
                            layered.iconColor ??
                            (off ? c.iconDisabled : c.iconPrimary),
                      ),
                      child: DefaultTextStyle(
                        style: theme.textTheme.bodyCompact01.tabular
                            .merge(layered.textStyle)
                            .copyWith(
                              color: ink,
                              fontWeight: current ? FontWeight.w600 : null,
                            ),
                        child: child,
                      ),
                    ),
                  ),
                  if (current)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: 16,
                        height: 4,
                        child: ColoredBox(color: c.borderInteractive),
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
}

/// Carbon's progress indicator: each step a 16 icon beside its name under a
/// 2 px line, 128 across (`.cds--progress-step`). Steps done show
/// `checkmark--outline` and the line in `interactive`; the current one
/// `incomplete` on an `interactive` line; those to come `circle--dash`
/// in `icon-primary` on a `border-subtle` line. A name longer than 88
/// stops at an ellipsis and shows whole in a tooltip, as Carbon's does. With
/// [spaceEqually], or when 128 a step doesn't fit, the steps share the
/// width. [vertical] stands the steps in a column (Carbon's
/// `.cds--progress--vertical`), each name whole, for a narrow page. A screen
/// reader hears each name with "Step 2 of 4", and which is the current one.
///
/// ```dart
/// CarbonStepProgress(steps: const [Text('Book'), Text('Pace'), Text('Reminders')], currentStep: 1)
/// ```
///
/// {@category Shell and navigation}
class CarbonStepProgress extends StatelessWidget {
  /// [steps] by name, [currentStep] (from 0) the one the reader is on.
  const CarbonStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.invalidSteps = const {},
    this.disabledSteps = const {},
    this.secondaryLabels = const {},
    this.spaceEqually = false,
    this.vertical = false,
    this.style,
  }) : assert(currentStep >= 0, 'a step from 0');

  /// The steps' names, in order (a [Text] takes `body-compact-01`).
  final List<Widget> steps;

  /// The step the reader is on, from 0; [steps].length when all are done.
  final int currentStep;

  /// The steps (from 0) that need fixing: Carbon's `warning` in
  /// `support-error` in place of their icon.
  final Set<int> invalidSteps;

  /// The steps (from 0) that are off: their icon in `icon-disabled`, their
  /// name in `text-disabled` (Carbon's `disabled` step).
  final Set<int> disabledSteps;

  /// Words under a step's name, by step (from 0): Carbon's `secondaryLabel`
  /// (`.cds--progress-optional`), `label-01` in `text-secondary`, 28 down
  /// and 24 in, wrapping within the step.
  final Map<int, Widget> secondaryLabels;

  /// Whether the steps share the row's width (Carbon's `spaceEqually`)
  /// rather than standing 128 across each.
  final bool spaceEqually;

  /// Whether the steps stand in a column (Carbon's `vertical`): each step at
  /// least 58 tall, a 1 px line down its start edge, its icon 8 in and its
  /// name after it, wrapping at 160 rather than stopping at an ellipsis.
  final bool vertical;

  /// Overrides, over [CarbonThemeData.stepProgressStyle], for each step's
  /// state (selected for the current one): the icon and the line of what
  /// is done or current ([RawStyle.iconColor]), the icon's size
  /// ([RawStyle.iconSize]) and the names ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]).
  ///
  /// Reads only `foreground`, `iconColor`, `iconSize` and `textStyle`.
  final CarbonStyle? style;

  // Carbon's step: 128 across, its name at most 88.
  static const double _step = 128;
  static const double _name = 88;

  // Carbon's vertical step: at least 58 tall (3.625rem), its name at most
  // 160 across.
  static const double _verticalStep = 58;
  static const double _verticalName = 160;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final level = CarbonLayer.levelOf(context);
    final layers = [style, theme.stepProgressStyle];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final shared =
              !vertical &&
              (spaceEqually ||
                  (box.maxWidth.isFinite &&
                      steps.length * _step > box.maxWidth));
          Widget step(int i) {
            final layered = RawStyleOf(layers, {
              if (i == currentStep) WidgetState.selected,
            });
            final done = i < currentStep;
            final current = i == currentStep;
            final invalid = invalidSteps.contains(i);
            final off = disabledSteps.contains(i);
            final on = layered.iconColor ?? c.interactive;
            final icon = invalid
                ? CarbonIcons.warning
                : done
                ? CarbonIcons.checkmarkOutline
                : current
                ? CarbonIcons.incomplete
                : CarbonIcons.circleDash;
            final iconColor = off
                ? c.iconDisabled
                : invalid
                ? c.supportError
                : done || current
                ? on
                : c.iconPrimary;
            final name = carbonTextOf(steps[i]);
            final type = theme.textTheme.bodyCompact01
                // Carbon's `.cds--progress-label`: line-height 1.45.
                .copyWith(height: 1.45)
                .merge(layered.textStyle)
                .copyWith(
                  color: off
                      ? c.textDisabled
                      : layered.foregroundColor ?? c.textPrimary,
                );
            final second = secondaryLabels[i];
            final line = done || current ? on : c.borderSubtleAt(level);
            final glyph = CarbonIcon(
              icon,
              size: layered.iconSize ?? 16,
              color: iconColor,
            );
            Widget said(Widget cell) => Semantics(
              label: [
                ?name,
                ?carbonTextOf(second),
                words.positionLabel(i + 1, steps.length),
              ].join(', '),
              selected: current,
              enabled: off ? false : null,
              excludeSemantics: true,
              child: cell,
            );
            if (vertical) {
              // Carbon's vertical step: the line down its start edge, the
              // icon 1 down and 8 in, the name whole beside it.
              return said(
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: _verticalStep),
                  child: Stack(
                    children: [
                      PositionedDirectional(
                        top: 0,
                        bottom: 0,
                        start: 0,
                        width: 1,
                        child: ColoredBox(color: line),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              top: 1,
                              start: CarbonSpacing.spacing03,
                              end: CarbonSpacing.spacing03,
                            ),
                            child: glyph,
                          ),
                          Flexible(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: _verticalName,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  DefaultTextStyle(
                                    style: type,
                                    child: steps[i],
                                  ),
                                  if (second != null)
                                    DefaultTextStyle(
                                      style: theme.textTheme.label01.copyWith(
                                        color: c.textSecondary,
                                      ),
                                      child: second,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }
            Widget label = DefaultTextStyle(
              style: type,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              child: steps[i],
            );
            if (!shared) {
              label = ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _name),
                child: label,
              );
            }
            if (name != null && !off) {
              label = _StepName(name: name, style: type, child: label);
            }
            final cell = Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 2,
                  child: ColoredBox(color: line),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: glyph,
                    ),
                    const SizedBox(width: CarbonSpacing.spacing03),
                    Flexible(
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          top: CarbonSpacing.spacing03,
                          end: shared ? CarbonSpacing.spacing04 : 0,
                        ),
                        child: label,
                      ),
                    ),
                  ],
                ),
                if (second != null)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      top: 28,
                      start: CarbonSpacing.spacing06,
                      end: shared ? CarbonSpacing.spacing04 : 0,
                    ),
                    child: DefaultTextStyle(
                      style: theme.textTheme.label01.copyWith(
                        color: c.textSecondary,
                      ),
                      child: second,
                    ),
                  ),
              ],
            );
            return said(cell);
          }

          if (vertical) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (var i = 0; i < steps.length; i++) step(i)],
            );
          }
          return Row(
            mainAxisSize: shared ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < steps.length; i++)
                shared
                    ? Expanded(child: step(i))
                    : SizedBox(width: _step, child: step(i)),
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String?>('steps', steps.map(carbonTextOf)))
      ..add(IntProperty('currentStep', currentStep))
      ..add(IterableProperty<int>('invalidSteps', invalidSteps))
      ..add(IterableProperty<int>('disabledSteps', disabledSteps))
      ..add(FlagProperty('spaceEqually', value: spaceEqually, ifTrue: 'equal'))
      ..add(FlagProperty('vertical', value: vertical, ifTrue: 'vertical'));
  }
}

// A step's name: when it runs past its room, the whole name in a tooltip
// (Carbon's `.cds--progress-label-overflow`).
class _StepName extends StatelessWidget {
  const _StepName({
    required this.name,
    required this.style,
    required this.child,
  });

  final String name;
  final TextStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final painter = TextPainter(
        text: TextSpan(text: name, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final cut =
          painter.width >
          math.min(box.maxWidth, CarbonStepProgress._name) + 0.5;
      painter.dispose();
      return cut ? CarbonTooltip(message: name, child: child) : child;
    },
  );
}

/// Page dots: one dot a page, the current one coloured and larger.
/// With [onPageChanged] each dot is a key ("2 of 5"); without, the row is
/// said once as where the reader is.
///
/// ```dart
/// CarbonPageDots(pageCount: 4, page: page, onPageChanged: setPage)
/// ```
///
/// {@category Shell and navigation}
class CarbonPageDots extends StatelessWidget {
  /// [pageCount] dots, [page] current.
  const CarbonPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.style,
  }) : assert(page >= 0 && page < pageCount, 'page is one of them');

  /// How many pages.
  final int pageCount;

  /// The current page, from 0.
  final int page;

  /// A page chosen; null: the dots only show.
  final ValueChanged<int>? onPageChanged;

  /// Overrides, over [CarbonThemeData.pageDotsStyle], for each dot's state
  /// (selected for the current page, hovered, pressed, focused): its fill
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]; a circle of its own), [RawStyle.shadows], its size
  /// ([RawStyle.fixedSize], at least [RawStyle.minimumSize], at most
  /// [RawStyle.maximumSize]; 8, the current 12, of its own), the spring it
  /// grows on ([RawStyle.motion]) and its pointer ([RawStyle.mouseCursor]).
  /// `overlay`, `foreground`, `textStyle` and `padding` don't apply: a
  /// dot is a mark.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `mouseCursor`, `shadows` and
  /// `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.pageDotsStyle];
    final spring =
        carbonSpring(RawStyleOf(layers, const {})) ??
        CarbonMotion.of(context).stateSpring;
    Color line(RawStyleOf s, Color own) => s.side?.style == BorderStyle.none
        ? const Color(0x00000000)
        : s.side?.color ?? s.sideColor ?? own;
    Widget dot(int i, Set<WidgetState> states) => CarbonSpringValue(
      value: i == page ? 1 : 0,
      spring: spring,
      builder: (context, t, _) {
        final off = RawStyleOf(layers, states);
        final on = RawStyleOf(layers, {...states, WidgetState.selected});
        final small = carbonIndicatorSize(off, const Size.square(8)).width;
        final side =
            small +
            (carbonIndicatorSize(on, const Size.square(12)).width - small) * t;
        final shaped = t < 0.5 ? off : on;
        // Carbon has no page dots: one answers as its ghost icon button
        // does, `background-hover` under a pointer and `background-active`
        // held down.
        final wash = states.contains(WidgetState.pressed)
            ? c.backgroundActive
            : states.contains(WidgetState.hovered)
            ? c.backgroundHover
            : const Color(0x00000000);
        return SizedBox.square(
          dimension: math.max(20, side + 8),
          child: ColoredBox(
            color: wash,
            child: Center(
              child: CarbonFocusBorder(
                shown: states.contains(WidgetState.focused),
                child: SizedBox.square(
                  dimension: side,
                  child: CarbonFrame(
                    decoration:
                        carbonStyledDecoration(
                          theme,
                          shaped,
                          CarbonDecoration(round: true, stroke: theme.stroke),
                          corners: const RawCorners.all(RawCorner.full),
                          size: Size.square(side),
                        ).copyWith(
                          fill: Color.lerp(
                            off.backgroundColor ?? c.layer01,
                            on.backgroundColor ?? c.interactive,
                            t,
                          ),
                          edge: Color.lerp(
                            line(off, c.borderStrong01),
                            line(on, c.interactive),
                            t,
                          ),
                        ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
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
                    // The shown page's dot stays a key among the others, as
                    // a pagination's current page does: a press on it
                    // changes nothing.
                    onPressed: i == page ? () {} : () => onPageChanged!(i),
                    semanticLabel: words.positionLabel(i + 1, pageCount),
                    semanticSelected: i == page,
                    excludeSemantics: true,
                    mouseCursor: carbonCursor(layers),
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

/// One menu of a [CarbonMenuBar].
///
/// {@category Shell and navigation}
@immutable
class CarbonMenuBarMenu {
  /// A menu named [label] holding [items].
  const CarbonMenuBarMenu({required this.label, required this.items});

  /// Its name on the bar.
  final String label;

  /// What it holds.
  final List<CarbonMenuItem> items;

  @override
  String toString() => 'CarbonMenuBarMenu($label)';
}

/// The desktop's menu bar: a strip on the first plane, a hairline under
/// it, each menu's name; the open one washed, its menu on a floating plane
/// under it. The arrows walk the bar and its menus.
///
/// ```dart
/// CarbonMenuBar(menus: [CarbonMenuBarMenu(label: 'Book', items: [CarbonMenuItem(label: 'New book', onPressed: addBook)])])
/// ```
///
/// {@category Shell and navigation}
class CarbonMenuBar extends StatelessWidget {
  /// A bar of [menus].
  const CarbonMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
    this.menuStyle,
  });

  /// The menus, in order.
  final List<CarbonMenuBarMenu> menus;

  /// What a screen reader calls the bar.
  final String? semanticLabel;

  /// Overrides, over [CarbonThemeData.menuBarStyle]: the strip's fill
  /// ([RawStyle.backgroundColor]) and the rule under it ([RawStyle.side], else
  /// [RawStyle.sideColor]); each menu's name on it, for its state (selected while
  /// its menu is open, hovered, pressed, focused): its overlay
  /// ([RawStyle.overlayColor]) and corners ([RawStyle.borderRadius]), its text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), its space
  /// ([RawStyle.padding]), its height ([RawStyle.minimumSize]; never under
  /// a finger's) and its pointer ([RawStyle.mouseCursor]). `shape`,
  /// `corners` and `shadows` don't apply: the bar is a ruled strip of the
  /// page.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `mouseCursor` and `shadows`.
  final CarbonStyle? style;

  /// Overrides for the menus it opens, over [CarbonThemeData.menuStyle], as
  /// [CarbonMenu.style] reads them.
  final CarbonStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.menuBarStyle];
    final rest = RawStyleOf(layers, const {});
    final side = rest.side;
    final menu = [menuStyle, theme.menuStyle];
    final panel = RawStyleOf(menu, const {});
    return RawMenuBar(
      semanticLabel: semanticLabel,
      mouseCursor: carbonCursor(layers),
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
      barBuilder: (context, items) {
        final bar = CarbonRule(
          color: side?.style == BorderStyle.none
              ? const Color(0x00000000)
              : side?.color ?? rest.sideColor ?? c.borderSubtle01,
          width: side?.width ?? 1,
          side: CarbonSide.bottom,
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
                        rest.minimumSize?.height ?? _key,
                      ),
                    ),
                    child: item,
                  ),
              ],
            ),
          ),
        );
        return switch (rest.backgroundColor) {
          final surface? => ColoredBox(color: surface, child: bar),
          null => bar,
        };
      },
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          return carbonMenuEntryRow(entry, states, styles: menu);
        }
        final layered = RawStyleOf(layers, states);
        final open =
            states.contains(WidgetState.selected) ||
            states.contains(WidgetState.pressed);
        final wash =
            layered.overlayColor?.resolve(states) ??
            (open
                ? c.backgroundActive
                : states.contains(WidgetState.hovered)
                ? c.backgroundHover
                : null);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: wash,
            borderRadius:
                layered.borderRadius ??
                const BorderRadius.all(Radius.circular(4)),
          ),
          child: Padding(
            padding: carbonPadding(
              layered,
              context,
              const EdgeInsets.symmetric(horizontal: CarbonSpacing.spacing04),
            ),
            child: Center(
              widthFactor: 1,
              child: CarbonFocusBorder(
                shown: states.contains(WidgetState.focused),
                child: Text(
                  entry.label,
                  maxLines: 1,
                  style: theme.textTheme.bodyCompact01
                      .merge(layered.textStyle)
                      .copyWith(
                        color:
                            layered.foregroundColor ??
                            (open ? c.interactive : c.textPrimary),
                      ),
                ),
              ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) => CarbonPanelReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: ConstrainedBox(
          constraints: carbonConstraints(
            panel,
            minWidth: carbonMenuMinWidth,
            maxWidth: carbonMenuMaxWidth,
          ),
          child: IntrinsicWidth(
            child: CarbonPanel(
              style: panel,
              maxHeight: carbonMenuHeight(panel, info.maxSize.height, 420),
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
    properties.add(IterableProperty<CarbonMenuBarMenu>('menus', menus));
  }
}

/// One command of a [CarbonCommandPalette].
///
/// {@category Shell and navigation}
@immutable
class CarbonCommand {
  /// A command named [label] that does [onPressed].
  const CarbonCommand({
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
  final Widget? icon;

  /// Its keys, as the reader's keyboard writes them (⌘N).
  final String? shortcut;

  /// Other words it is found by.
  final List<String> keywords;

  @override
  String toString() => 'CarbonCommand($label)';
}

/// A command palette: a search box over the commands it finds, grouped
/// under hand-lettered headings, on a floating plane. Up and Down walk
/// the list (the highlighted row washed); Enter runs it.
/// [showCarbonCommandPalette] opens it over the page.
///
/// ```dart
/// CarbonCommandPalette(commands: [CarbonCommand(label: 'New book', onPressed: addBook)])
/// ```
///
/// {@category Shell and navigation}
class CarbonCommandPalette extends StatelessWidget {
  /// A palette of [commands].
  const CarbonCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.emptyText,
    this.autofocus = false,
    this.style,
    this.fieldStyle,
  });

  /// The commands it searches.
  final List<CarbonCommand> commands;

  /// A command run (after its own [CarbonCommand.onPressed]).
  final ValueChanged<CarbonCommand>? onSelected;

  /// What the empty box says; null: the app's word for search.
  final String? hintText;

  /// What it says when nothing matches; null: the app's "No results".
  final String? emptyText;

  /// Whether the box takes the focus once built.
  final bool autofocus;

  /// Overrides, over [CarbonThemeData.commandPaletteStyle]: the sheet's
  /// fill ([RawStyle.backgroundColor]), its line ([RawStyle.side], else
  /// [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]), [RawStyle.shadows],
  /// its space ([RawStyle.padding]) and its size (560 wide at most of its
  /// own); and each command's row, for its state (disabled, focused,
  /// hovered): its overlay ([RawStyle.overlayColor]) and corners
  /// ([RawStyle.borderRadius]), its text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), its glyphs ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), its height ([RawStyle.minimumSize]) and its
  /// pointer ([RawStyle.mouseCursor]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  /// Overrides for the search box, over [CarbonThemeData.textFieldStyle]:
  /// its fill, overlay, line, outline, shadows, space and size, as a text
  /// field reads them; the typed words ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]) and the glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]).
  final CarbonStyle? fieldStyle;

  RawCommandPalette _body(BuildContext context, ValueChanged<RawCommand>? run) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final said = hintText ?? words.searchFieldLabel;
    final layers = [style, theme.commandPaletteStyle];
    final box = [fieldStyle, theme.textFieldStyle];
    final typed = RawStyleOf(box, const {});
    return RawCommandPalette(
      mouseCursor: carbonCursor(layers),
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
        child: CarbonFocusShown(
          node: field.focusNode,
          builder: (context, focused, shown) => CarbonFieldBox(
            style: RawStyleOf(box, {if (focused) WidgetState.focused}),
            focused: focused,
            focusShown: shown,
            padding: const EdgeInsetsDirectional.only(start: 12, end: 14),
            child: Row(
              children: [
                carbonGlyph(
                  context,
                  RawGlyph.search,
                  size: typed.iconSize ?? 18,
                  color: typed.iconColor ?? c.textSecondary,
                ),
                const SizedBox(width: CarbonSpacing.spacing03),
                Expanded(
                  child: CarbonEditable(
                    controller: field.controller,
                    focusNode: field.focusNode,
                    hintText: said,
                    onEditingComplete: field.submit,
                    textStyle: typed.textStyle,
                    color: typed.foregroundColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      itemBuilder: (context, command, states) {
        final given = command.data! as CarbonCommand;
        final highlighted = states.contains(WidgetState.focused);
        // The row Enter runs keeps the press wash, and the focus rule under its
        // words once a key has moved (the look's focus); a row under the
        // pointer alone takes the lighter hover wash.
        return _PaletteRow(
          highlighted: highlighted,
          builder: (context, shown) => CarbonMenuRow(
            styles: layers,
            label: given.label,
            enabled: command.enabled,
            leading: given.icon == null ? null : carbonIconSlot(given.icon!),
            trailing: given.shortcut == null ? null : Text(given.shortcut!),
            focused: shown,
            highlighted: highlighted || states.contains(WidgetState.pressed),
            hovered: states.contains(WidgetState.hovered),
          ),
        );
      },
      groupBuilder: (context, group) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          CarbonSpacing.spacing04,
          CarbonSpacing.spacing04,
          CarbonSpacing.spacing04,
          CarbonSpacing.spacing02,
        ),
        child: Semantics(
          header: true,
          child: Text(
            group,
            style: theme.textTheme.label01.copyWith(color: c.textSecondary),
          ),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.all(CarbonSpacing.spacing04),
        child: Text(
          emptyText ?? words.noResultsLabel,
          style: theme.textTheme.helperText01.copyWith(color: c.textSecondary),
        ),
      ),
      layoutBuilder: (context, field, results) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          const SizedBox(height: CarbonSpacing.spacing03),
          Flexible(child: results),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _palettePanel(
    style,
    _body(
      context,
      onSelected == null ? null : (c) => onSelected!(c.data! as CarbonCommand),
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

Widget _palettePanel(CarbonStyle? style, Widget child) => Builder(
  builder: (context) {
    final sheet = RawStyleOf([
      style,
      CarbonTheme.of(context).commandPaletteStyle,
    ], const {});
    return ConstrainedBox(
      constraints: carbonConstraints(sheet, maxWidth: 560),
      child: CarbonPanel(
        style: sheet,
        padding: carbonPadding(
          sheet,
          context,
          const EdgeInsets.all(CarbonSpacing.spacing03),
        ),
        child: child,
      ),
    );
  },
);

/// Opens a [CarbonCommandPalette] of [commands] over the page, the page
/// dimmed under it; a command chosen closes it and runs. [style] and
/// [fieldStyle] are the palette's [CarbonCommandPalette.style] and
/// [CarbonCommandPalette.fieldStyle].
///
/// ```dart
/// showCarbonCommandPalette(context, commands: [CarbonCommand(label: 'New book', onPressed: addBook)])
/// ```
///
/// {@category Shell and navigation}
///
/// [style] reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`,
/// `side`, `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
/// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor` and
/// `shadows`.
Future<void> showCarbonCommandPalette(
  BuildContext context, {
  required List<CarbonCommand> commands,
  String? hintText,
  CarbonStyle? style,
  CarbonStyle? fieldStyle,
}) {
  final theme = CarbonTheme.of(context);
  return showRawCommandPalette(
    context: context,
    barrierColor: theme.colors.overlay,
    palette: (run) => CarbonCommandPalette(
      commands: commands,
      hintText: hintText,
      autofocus: true,
      style: style,
      fieldStyle: fieldStyle,
    )._body(context, run),
    surfaceBuilder: (context, palette) => CarbonTheme(
      data: theme,
      child: Padding(
        padding: const EdgeInsets.all(CarbonSpacing.spacing05),
        child: _palettePanel(style, palette),
      ),
    ),
  );
}
