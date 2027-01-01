/// Keycap's breadcrumb, pagination, progress through steps and page dots.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/backlight.dart';
import 'parts/small_key.dart';
import 'parts/spring_value.dart';
import 'theme.dart';

/// A page in a [KeycapBreadcrumb].
@immutable
class KeycapCrumb {
  /// A page with [label].
  const KeycapCrumb(this.label, {this.onPressed, this.semanticLabel});

  /// The label.
  final Widget label;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// Called when it is pressed; null for the page the user is on.
  final VoidCallback? onPressed;
}

/// The path to this page, with a link for each page above it. The last one is this page. In a window under 600 wide it
/// shows only the page above, with a back arrow.
///
/// ```dart
/// KeycapBreadcrumb(crumbs: [KeycapCrumb(const Text('Folders'), onPressed: toFolders), KeycapCrumb(const Text('Garden'), onPressed: toGarden), const KeycapCrumb(Text('Seed list'))])
/// ```
class KeycapBreadcrumb extends StatelessWidget {
  /// A breadcrumb with [crumbs].
  const KeycapBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The style; it overrides [KeycapThemeData.breadcrumbStyle]. `foregroundColor` and `textStyle` are for the text, and
  /// [WidgetState.selected] is this page. Uses only `foregroundColor`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `textStyle` and `mouseCursor`.
  final KeycapStyle? style;

  /// The pages, from the first to this one.
  final List<KeycapCrumb> crumbs;

  /// The name for a screen reader; null uses a text in the user's language.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    assert(crumbs.isNotEmpty, 'A breadcrumb needs at least its current place.');
    if (crumbs.isEmpty) return const SizedBox.shrink();
    final narrow = MediaQuery.widthOf(context) < 600;
    final sep = keycapGlyph(
      context,
      RawGlyph.chevronEnd,
      size: 14,
      color: c.textMuted,
    );
    if (narrow && crumbs.length > 1) {
      final up = crumbs[crumbs.length - 2];
      return Semantics(
        container: true,
        label: semanticLabel,
        child: _Crumb(
          label: up.label,
          semanticLabel: up.semanticLabel,
          style: style,
          onPressed: up.onPressed,
          current: false,
          leading: keycapGlyph(
            context,
            RawGlyph.chevronStart,
            size: 16,
            color: c.textMuted,
          ),
        ),
      );
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: RawTapTargetScope(
        // An arrow stands as far from a short step as from a long one.
        targets: RawTapTargets.of(context).inLine,
        child: RawChipGroup(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (i, crumb) in crumbs.indexed) ...[
              if (i > 0) IgnorePointer(child: ExcludeSemantics(child: sep)),
              _Crumb(
                label: crumb.label,
                semanticLabel: crumb.semanticLabel,
                style: style,
                onPressed: i == crumbs.length - 1 ? null : crumb.onPressed,
                current: i == crumbs.length - 1,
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

class _Crumb extends StatelessWidget {
  const _Crumb({
    required this.label,
    required this.onPressed,
    required this.current,
    this.semanticLabel,
    this.style,
    this.leading,
  });

  final Widget label;
  final String? semanticLabel;
  final KeycapStyle? style;
  final VoidCallback? onPressed;
  final bool current;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    Widget words(Color color, Set<WidgetState> states) {
      final s = RawStyleOf([style, theme.breadcrumbStyle], states);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?leading,
          keycapText(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.secondary
                .merge(s.textStyle)
                .copyWith(
                  color: s.foregroundColor ?? color,
                  fontWeight:
                      s.textStyle?.fontWeight ??
                      (current ? FontWeight.w600 : FontWeight.w500),
                ),
          ),
        ],
      );
    }

    final name = semanticLabel ?? keycapTextOf(label);
    final sized = RawStyleOf([style, theme.breadcrumbStyle], const {});
    final pad =
        sized.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(
          horizontal: KeycapSpacing.tight + 2,
          vertical: KeycapSpacing.tight,
        );
    // The focus band in the style's outline, its edge at rest the style's
    // side.
    final outline = keycapStyledOutline(theme, sized, RawCorner.extraSmall);
    final edge = sized.side;
    if (current || onPressed == null) {
      return Semantics(
        label: name,
        excludeSemantics: name != null,
        child: Padding(
          padding: pad,
          child: words(c.text, {
            if (current) WidgetState.selected,
            if (!current) WidgetState.disabled,
          }),
        ),
      );
    }
    return RawButton(
      mouseCursor: keycapCursor([style, theme.breadcrumbStyle]),
      onPressed: onPressed,
      semanticLabel: name,
      role: RawButtonRole.link,
      excludeSemantics: name != null,
      builder: (context, states, _) {
        final pressed = states.contains(WidgetState.pressed);
        final focused = states.contains(WidgetState.focused);
        final band = edge ?? BorderSide.none;
        // The keyboard's focus: the backlight under the crumb's words.
        return RawTapTargetPadding(
          child: KeycapLit(
            lit: focused,
            light: KeycapLight.legend,
            inset: pad.resolve(Directionality.of(context)),
            child: DecoratedBox(
              decoration: outline == null && edge == null
                  ? const BoxDecoration()
                  : ShapeDecoration(
                      shape:
                          (outline ??
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      theme.radius(RawCorner.extraSmall),
                                    ),
                                  ))
                              .copyWith(side: band),
                    ),
              child: Padding(
                padding: pad,
                child: words(pressed ? c.text : c.textMuted, states),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Buttons for the pages of a long list: for the previous and the next page, and for those round the current one. In a
/// window under 600 wide it says "Page 3 of 12" between two arrows.
///
/// ```dart
/// KeycapPagination(page: page, pageCount: 12, onPageChanged: (p) => setState(() => page = p))
/// ```
class KeycapPagination extends StatelessWidget {
  /// Buttons for [pageCount] pages, of which [page] is shown.
  const KeycapPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
    this.semanticLabel,
    this.style,
  }) : assert(page >= 1 && page <= pageCount);

  /// The current page; the first one is 1.
  final int page;

  /// How many pages.
  final int pageCount;

  /// Called with the page to show; null disables it.
  final ValueChanged<int>? onPageChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [KeycapThemeData.paginationStyle]. It is for the buttons, and [WidgetState.selected] is
  /// the current page. `foregroundColor` is also for the text in a narrow window.
  ///
  /// Also uses `mouseCursor` and `motion`.
  final KeycapStyle? style;

  /// The width and height of a button.
  static const double keySide = 40;

  List<int?> _pages() {
    if (pageCount <= 7) return [for (var i = 1; i <= pageCount; i++) i];
    final out = <int?>[1];
    final from = (page - 1).clamp(2, pageCount - 4);
    final to = (page + 1).clamp(5, pageCount - 1);
    if (from > 2) out.add(null);
    for (var i = from; i <= to; i++) {
      out.add(i);
    }
    if (to < pageCount - 1) out.add(null);
    out.add(pageCount);
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final narrow = MediaQuery.widthOf(context) < 600;
    final go = onPageChanged;
    final sized = RawStyleOf([style, theme.paginationStyle], const {});
    final key = keycapControlSize(sized, const Size.square(keySide));
    final prev = KeycapSmallKey(
      icon: keycapGlyph(context, RawGlyph.chevronStart),
      semanticLabel: words.previousPageTooltip,
      onPressed: go == null || page <= 1 ? null : () => go(page - 1),
      side: key.height,
    );
    final next = KeycapSmallKey(
      icon: keycapGlyph(context, RawGlyph.chevronEnd),
      semanticLabel: words.nextPageTooltip,
      onPressed: go == null || page >= pageCount ? null : () => go(page + 1),
      side: key.height,
    );
    final List<Widget> middle;
    if (narrow) {
      middle = [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: KeycapSpacing.medium),
          child: Text(
            words.positionLabel(page, pageCount),
            style: theme.textTheme.figure
                .merge(sized.textStyle)
                .copyWith(
                  color:
                      sized.foregroundColor ?? sized.textStyle?.color ?? c.text,
                ),
          ),
        ),
      ];
    } else {
      middle = [
        for (final p in _pages())
          if (p == null)
            SizedBox(
              width: key.width / 1.5,
              child: Center(
                child: Text(
                  '…',
                  style: theme.textTheme.figure.copyWith(color: c.textMuted),
                ),
              ),
            )
          else
            Padding(
              key: ValueKey(p),
              padding: const EdgeInsets.symmetric(
                horizontal: KeycapMetrics.keyGap / 2,
              ),
              child: _PageKey(
                page: p,
                style: style,
                current: p == page,
                onPressed: go == null ? null : () => go(p),
              ),
            ),
      ];
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          prev,
          const SizedBox(width: KeycapSpacing.small),
          ...middle,
          const SizedBox(width: KeycapSpacing.small),
          next,
        ],
      ),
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
    required this.page,
    required this.style,
    required this.current,
    required this.onPressed,
  });

  final int page;
  final KeycapStyle? style;
  final bool current;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final sized = RawStyleOf([style, theme.paginationStyle], const {});
    final key = keycapControlSize(
      sized,
      const Size.square(KeycapPagination.keySide),
    );
    final side = key.height;
    return RawButton(
      mouseCursor: keycapCursor([style, theme.paginationStyle]),
      onPressed: onPressed,
      semanticLabel: RawWidgetsLocalizations.of(context).formatDecimal(page),
      selected: current,
      semanticSelected: current,
      excludeSemantics: true,
      builder: (context, states, _) {
        final face =
            RawStyleOf(
              [style, theme.paginationStyle],
              {...states, if (current) WidgetState.selected},
            ).on(
              keycapKeyDecoration(
                theme,
                KeycapKind.alpha,
                states,
                latched: current,
                radius: theme.radius(RawCorner.extraSmall),
              ),
              theme.shapeScheme.corners,
              RawCorner.extraSmall,
            );
        return RawTapTargetPadding(
          child: ConstrainedBox(
            constraints: keycapConstraints(sized, minWidth: key.width),
            child: SizedBox(
              height: side,
              child: AnimatedKeycapCap(
                motion: RawStyleOf([
                  style,
                  theme.paginationStyle,
                ], states).motion,
                decoration: face,
                walls: keycapWalls(theme, side),
                child: Padding(
                  padding:
                      sized.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: KeycapSpacing.small,
                      ),
                  child: Center(
                    widthFactor: 1,
                    child: RawCapCenter(
                      child: Text(
                        RawWidgetsLocalizations.of(context).formatDecimal(page),
                        style: theme.textTheme.figure
                            .merge(sized.textStyle)
                            .copyWith(
                              color: face.legend,
                              fontWeight: current
                                  ? FontWeight.w600
                                  : sized.textStyle?.fontWeight ??
                                        FontWeight.w400,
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
    );
  }
}

/// How far a task with several steps is, such as an order: a number for each step, or a check once it is done. In a
/// window under 600 wide it shows the name of the current step only.
///
/// ```dart
/// KeycapStepProgress(steps: const [Text('Format'), Text('Contents'), Text('Share')], currentStep: 1)
/// ```
class KeycapStepProgress extends StatelessWidget {
  /// The progress through [steps], at [currentStep].
  const KeycapStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  });

  /// The names of the steps, in order.
  final List<Widget> steps;

  /// The style; it overrides [KeycapThemeData.stepProgressStyle]. `backgroundColor` is for what is done, `sideColor`
  /// for the ring of the current step, and `textStyle` for the names.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `depth` and `shadows`.
  final KeycapStyle? style;

  /// The index of the current step, from 0; the number of [steps] when all are done.
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    assert(
      currentStep >= 0 && currentStep <= steps.length,
      'current is a step (or steps.length when all are done).',
    );
    final wide = MediaQuery.widthOf(context) >= 600;
    final layered = RawStyleOf([style, theme.stepProgressStyle], const {});
    final face = keycapControlSize(
      layered,
      Size.square(KeycapMetrics.grown(context, 28, theme.textTheme.figure)),
    );
    final tab = layered.backgroundColor ?? c.accent.top;
    final ring = layered.sideColor ?? c.accentText;
    // A done step's tab sits in its well, the style's padding in from it;
    // under an outline the style gives, concentric with the well.
    final inset =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.all(KeycapSpacing.hairline);
    final outline = keycapStyledOutline(theme, layered, RawCorner.extraSmall);
    Widget mark(int i) {
      final done = i < currentStep;
      final here = i == currentStep;
      final Widget inner = done
          ? DecoratedBox(
              decoration: outline == null
                  ? BoxDecoration(
                      color: tab,
                      borderRadius: BorderRadius.circular(
                        theme.radius(RawCorner.extraSmall),
                      ),
                    )
                  : ShapeDecoration(
                      color: tab,
                      shape: keycapInset(outline, inset),
                    ),
              child: Center(
                child: keycapGlyph(
                  context,
                  RawGlyph.check,
                  size: 16,
                  color: c.accent.legend,
                ),
              ),
            )
          : Center(
              child: Text(
                RawWidgetsLocalizations.of(context).formatDecimal(i + 1),
                style: theme.textTheme.figure.copyWith(
                  color: here ? c.accentText : c.textMuted,
                  fontWeight: here ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            );
      return SizedBox.fromSize(
        size: face,
        child: KeycapWell(
          radius: BorderRadius.circular(theme.radius(RawCorner.extraSmall) + 2),
          style: keycapWellStyle(layered),
          borderColor: here ? ring : null,
          padding: done ? inset : EdgeInsets.zero,
          child: inner,
        ),
      );
    }

    Widget join(int i) => Expanded(
      flex: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: KeycapSpacing.tight),
        child: SizedBox(
          height: 4,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: i < currentStep ? tab : c.well,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );

    final step = currentStep >= steps.length ? steps.last : steps[currentStep];
    final label = keycapTextOf(step);
    return RawValueSemantics(
      container: true,
      label: words.positionLabel(
        (currentStep + 1).clamp(1, steps.length),
        steps.length,
      ),
      value: label,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Half a line's room before the first key and after the last:
              // each key stands on the middle of its name's column.
              if (wide) const Spacer(),
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0) join(i),
                mark(i),
              ],
              if (wide) const Spacer(),
            ],
          ),
          const SizedBox(height: KeycapSpacing.small),
          if (wide)
            Row(
              children: [
                for (var i = 0; i < steps.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: KeycapSpacing.tight,
                      ),
                      child: keycapText(
                        steps[i],
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: theme.textTheme.secondary
                            .merge(layered.textStyle)
                            .copyWith(
                              color: i == currentStep ? c.text : c.textMuted,
                              fontWeight: i == currentStep
                                  ? FontWeight.w500
                                  : FontWeight.w400,
                            ),
                      ),
                    ),
                  ),
              ],
            )
          else if (label != null)
            Text(
              '${words.positionLabel((currentStep + 1).clamp(1, steps.length), steps.length)} · $label',
              style: theme.textTheme.secondary.copyWith(color: c.text),
            )
          else
            keycapText(
              Row(
                children: [
                  Text(
                    '${words.positionLabel((currentStep + 1).clamp(1, steps.length), steps.length)} · ',
                  ),
                  Flexible(child: step),
                ],
              ),
              style: theme.textTheme.secondary.copyWith(color: c.text),
            ),
        ],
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

/// A dot for each page, the current one longer and in the accent colour. With [onPageChanged], a press on one side or
/// an arrow key goes one page that way.
///
/// ```dart
/// KeycapPageDots(pageCount: 4, page: page, onPageChanged: (i) => controller.animateToPage(i))
/// ```
class KeycapPageDots extends StatelessWidget {
  /// Dots for [pageCount] pages, of which [page] is shown.
  const KeycapPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.style,
  }) : assert(page >= 0 && page < pageCount);

  /// How many pages.
  final int pageCount;

  /// The index of the current page, from 0.
  final int page;

  /// Called with the index of the page to show; null only shows the dots.
  final ValueChanged<int>? onPageChanged;

  /// The style; it overrides [KeycapThemeData.pageDotsStyle]. `backgroundColor` is for the current dot, and `sideColor`
  /// for the others.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `textStyle`, `depth` and `shadows`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.pageDotsStyle], const {});
    // A page not showing is a small well, its floor in the quiet ink's
    // tone so it reads at 3:1 on the case and on a panel (a dialog's), light
    // and dark mode: the well's own shades vanished there (1.2:1 in dark mode).
    final rest =
        layered.sideColor ?? Color.lerp(c.textDisabled, c.textMuted, 0.4)!;
    final shown = layered.backgroundColor ?? c.accent.top;
    final face = keycapControlSize(layered, const Size.square(8));
    final outline = keycapStyledOutline(theme, layered, RawCorner.full);
    final edge = layered.side;
    final room = layered.padding(Directionality.of(context));
    Widget dot(int i) {
      Widget one = KeycapSpringValue(
        value: i == page ? 1 : 0,
        spring: KeycapTheme.of(context).motion.latch,
        builder: (context, t, _) => SizedBox(
          // The page showing stretches to two and a half dots.
          width: face.width + face.width * 1.5 * t.clamp(0.0, 1.0),
          height: face.height,
          child: DecoratedBox(
            decoration: outline == null && edge == null
                ? BoxDecoration(
                    color: Color.lerp(rest, shown, t.clamp(0.0, 1.0)),
                    borderRadius: BorderRadius.circular(face.height / 2),
                    border: Border(
                      top: BorderSide(
                        color: c.wellShade.withValues(
                          alpha:
                              c.wellShade.a *
                              (1 - t.clamp(0.0, 1.0)) *
                              math.min(1, theme.wellDepth),
                        ),
                      ),
                    ),
                  )
                : ShapeDecoration(
                    color: Color.lerp(rest, shown, t.clamp(0.0, 1.0)),
                    shape:
                        (outline ??
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    face.height / 2,
                                  ),
                                ))
                            .copyWith(side: edge ?? BorderSide.none),
                  ),
          ),
        ),
      );
      if (room != null) one = Padding(padding: room, child: one);
      return one;
    }

    final go = onPageChanged;
    if (go == null) {
      return Semantics(
        label: words.positionLabel(page + 1, pageCount),
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < pageCount; i++) ...[
              if (i > 0) const SizedBox(width: KeycapSpacing.small),
              dot(i),
            ],
          ],
        ),
      );
    }
    return _DotsStepper(
      count: pageCount,
      index: page,
      onChanged: go,
      dots: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < pageCount; i++) ...[
            if (i > 0) const SizedBox(width: KeycapSpacing.small),
            dot(i),
          ],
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

/// Makes the dots one control, which goes one page forwards or backwards.
class _DotsStepper extends StatefulWidget {
  const _DotsStepper({
    required this.count,
    required this.index,
    required this.onChanged,
    required this.dots,
  });

  final int count;
  final int index;
  final ValueChanged<int> onChanged;
  final Widget dots;

  @override
  State<_DotsStepper> createState() => _DotsStepperState();
}

class _DotsStepperState extends State<_DotsStepper> {
  bool _focused = false;

  void _go(int to) {
    final next = to.clamp(0, widget.count - 1);
    if (next != widget.index) widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final i = widget.index;
    final n = widget.count;
    return Semantics(
      container: true,
      slider: true,
      value: words.positionLabel(i + 1, n),
      increasedValue: i < n - 1 ? words.positionLabel(i + 2, n) : null,
      decreasedValue: i > 0 ? words.positionLabel(i, n) : null,
      onIncrease: i < n - 1 ? () => _go(i + 1) : null,
      onDecrease: i > 0 ? () => _go(i - 1) : null,
      child: Focus(
        onFocusChange: (v) => setState(() => _focused = v),
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
            return KeyEventResult.ignored;
          }
          final key = event.logicalKey;
          final forward = rtl
              ? LogicalKeyboardKey.arrowLeft
              : LogicalKeyboardKey.arrowRight;
          final back = rtl
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft;
          final int? to = key == forward
              ? i + 1
              : key == back
              ? i - 1
              : key == LogicalKeyboardKey.home
              ? 0
              : key == LogicalKeyboardKey.end
              ? n - 1
              : null;
          if (to == null) return KeyEventResult.ignored;
          _go(to);
          return KeyEventResult.handled;
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) {
              final width = context.size?.width ?? 0;
              final after = details.localPosition.dx > width / 2;
              _go(after != rtl ? i + 1 : i - 1);
            },
            // The keyboard's focus: the backlight under the dots.
            child: KeycapLit(
              lit: _focused,
              light: KeycapLight.legend,
              inset: EdgeInsets.symmetric(
                horizontal: KeycapSpacing.medium,
                vertical: RawTapTargets.of(context).touch.height / 2 - 9,
              ),
              // The strip is the stepper's target, at the touch floor on
              // every input.
              child: SizedBox(
                height: RawTapTargets.of(context).touch.height,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KeycapSpacing.medium,
                  ),
                  child: Center(widthFactor: 1, child: widget.dots),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
