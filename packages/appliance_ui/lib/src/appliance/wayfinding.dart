/// Appliance's wayfinding: [ApplianceBreadcrumb] (the way back, printed),
/// [AppliancePagination] (numbered keys), [ApplianceStepProgress] (lamps on
/// a seam), [AppliancePageDots] (a row of lamps), [ApplianceMenuBar] (menus
/// in a moulded strip) and [ApplianceCommandPalette] (a search over every
/// command, on a plate).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart';
import 'finish.dart' show ApplianceLampForm;
import 'localizations.dart';
import 'material.dart';
import 'menus.dart';
import 'shared/backlight.dart';
import 'shared/bare_field.dart';
import 'shared/control_light.dart';
import 'shared/corners.dart';
import 'shared/glyphs.dart';
import 'shared/menu_paint.dart';
import 'shared/slot.dart';
import 'theme.dart';

// The ui_core types this part's API takes, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawCommand;
export 'package:ui_core/ui_core.dart' show RawMenuEntry;
// A menu's or a command's shortcut words, as the platform writes them.
export 'package:ui_core/ui_core.dart' show rawShortcutKeys, rawShortcutLabel;

/// A chevron to the end side (the start side when [back]), mirrored for
/// right-to-left text.
class _Chevron extends StatelessWidget {
  const _Chevron({required this.color, this.back = false});

  final Color color;
  final bool back;

  @override
  Widget build(BuildContext context) {
    return applianceGlyph(
      context,
      back ? RawGlyph.chevronStart : RawGlyph.chevronEnd,
      size: 16,
      color: color,
    );
  }
}

/// One step of a breadcrumb trail.
@immutable
class ApplianceCrumb {
  /// A step reading [label]; [onPressed] goes back to it.
  const ApplianceCrumb(this.label, {this.onPressed});

  /// Its text: a [Text] in the trail's print (said to a screen reader), or
  /// any widget as given.
  final Widget label;

  /// Goes back to it; null for the page you are on.
  final VoidCallback? onPressed;
}

/// A breadcrumb trail: the pages above this one, printed small and muted
/// with chevrons between, each going back there; the page you are on last,
/// in the print. A press darkens a step; the bezel rings it for the
/// keyboard.
///
/// ```dart
/// ApplianceBreadcrumb(crumbs: [ApplianceCrumb(const Text('Shop'), onPressed: () {}), ApplianceCrumb(const Text('Kitchen'), onPressed: () {}), const ApplianceCrumb(Text('Kettles'))])
/// ```
class ApplianceBreadcrumb extends StatelessWidget {
  /// A trail of [crumbs], the last the page you are on.
  const ApplianceBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The steps, the first the top.
  final List<ApplianceCrumb> crumbs;

  /// The trail's name for a screen reader; null says
  /// [ApplianceLocalizations.breadcrumbLabel] ("Breadcrumb").
  final String? semanticLabel;

  /// The steps' style, over [ApplianceThemeData.linkStyle].
  ///
  /// `side`, `shape`, `borderRadius`, `corners`, `depth` and `shadows` don't
  /// apply: a crumb is printed words, with no surface to shape or raise.
  ///
  /// Reads only `foreground`, `padding`, `textStyle` and `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    assert(crumbs.isNotEmpty);
    final last = crumbs.length - 1;
    return Semantics(
      container: true,
      label:
          semanticLabel ?? ApplianceLocalizations.of(context).breadcrumbLabel,
      explicitChildNodes: true,
      child: RawChipGroup(
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: ApplianceSpacing.tight,
        children: [
          for (final (i, crumb) in crumbs.indexed) ...[
            if (i > 0)
              ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ApplianceSpacing.tight,
                  ),
                  child: _Chevron(color: c.textDisabled),
                ),
              ),
            if (i == last || crumb.onPressed == null)
              Semantics(
                label: applianceTextOf(crumb.label),
                // The page you are on.
                selected: i == last,
                child: ExcludeSemantics(
                  excluding: applianceTextOf(crumb.label) != null,
                  child: applianceSlot(
                    crumb.label,
                    t.secondary.copyWith(
                      color: c.text,
                      fontWeight: FontWeight.w600,
                    ),
                    (words, style) => Text(words, style: style),
                  ),
                ),
              )
            else
              RawButton(
                onPressed: crumb.onPressed,
                role: RawButtonRole.link,
                semanticLabel: applianceTextOf(crumb.label),
                excludeSemantics: applianceTextOf(crumb.label) != null,
                builder: (context, states, _) {
                  final layered = RawStyleOf([style, theme.linkStyle], states);
                  final ink =
                      layered.foregroundColor ??
                      (states.contains(WidgetState.pressed)
                          ? c.text
                          : c.textMuted);
                  return applianceTapTarget(
                    context,
                    layered,
                    child: AnimatedApplianceSurface(
                      decoration: ApplianceSurfaceDecoration(
                        top: c.surface.withValues(alpha: 0),
                        bottom: c.surface.withValues(alpha: 0),
                        lift: 0,
                        radius: BorderRadius.circular(ApplianceSpacing.tight),
                        foreground: ink,
                        focus: states.contains(WidgetState.focused)
                            ? c.focus
                            : c.focus.withValues(alpha: 0),
                      ),
                      child: Padding(
                        padding:
                            layered.padding(Directionality.of(context)) ??
                            const EdgeInsets.symmetric(
                              horizontal: ApplianceSpacing.nudge,
                            ),
                        child: applianceSlot(
                          crumb.label,
                          layered.text(
                            t.secondary.copyWith(
                              color: ink,
                              decoration: TextDecoration.underline,
                              decorationColor: c.hairline,
                            ),
                          ),
                          (words, style) => Text(words, style: style),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('crumbs', crumbs.length));
  }
}

/// A small square key: a page's number, a step back or on.
class _PageKey extends StatelessWidget {
  const _PageKey({
    required this.layers,
    required this.semanticLabel,
    required this.onPressed,
    required this.child,
    this.current,
  });

  // The pagination's style, over its theme slot and the navigation style.
  final List<ApplianceStyle?> layers;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final Widget Function(Color ink) child;
  // Whether a page's key is the current page; null for the steps back and on,
  // which are not pages.
  final bool? current;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    // A round or square lamp stands in the key's top start corner. A pill
    // or a bar is too long for it and lies centred over the number.
    final long = applianceLampBox(theme.lamp.form, 4).width > 4;
    final current = this.current ?? false;
    return RawButton(
      onPressed: onPressed,
      selected: current,
      // The current page reads selected and the other pages not, as a
      // navigation key's destinations do; the steps say nothing of it.
      semanticSelected: this.current,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      builder: (context, states, _) {
        final layered = RawStyleOf(layers, states);
        final face = layered.on(
          applianceKeyDecoration(
            c,
            down: current || states.contains(WidgetState.pressed),
            disabled: onPressed == null && !current,
            focused: states.contains(WidgetState.focused),
            radius: theme.radiusSmallKey,
          ),
          colors: c,
        );
        return applianceTapTarget(
          context,
          layered,
          child: ConstrainedBox(
            constraints: layered.boxOf(
              const BoxConstraints(minWidth: 36, minHeight: 36, maxHeight: 36),
            ),
            child: AnimatedApplianceSurface(
              decoration: face,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: ApplianceSpacing.small,
                        ),
                    child: child(face.foreground),
                  ),
                  if (current && long)
                    const Positioned(
                      top: 4,
                      child: ApplianceLamp(lit: true, size: 4),
                    )
                  else if (current)
                    const PositionedDirectional(
                      top: 4,
                      start: 4,
                      child: ApplianceLamp(lit: true, size: 4),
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

/// Pagination: a key back, the pages' numbered keys (the current one down,
/// its lamp lit; a long run folded round it) and a key on.
///
/// ```dart
/// AppliancePagination(page: 2, pageCount: 9, onChanged: (page) {})
/// ```
class AppliancePagination extends StatelessWidget {
  /// Keys for [pageCount] pages, [page] (from 1) current.
  const AppliancePagination({
    super.key,
    required this.page,
    required this.pageCount,
    this.onChanged,
    this.semanticLabel,
    this.style,
  }) : assert(pageCount > 0 && page >= 1 && page <= pageCount);

  /// The current page, from 1.
  final int page;

  /// How many pages there are.
  final int pageCount;

  /// Called with the page chosen; null shows the pages only, every key
  /// off.
  final ValueChanged<int>? onChanged;

  /// The keys' name for a screen reader; null says
  /// [ApplianceLocalizations.paginationLabel] ("Pages").
  final String? semanticLabel;

  /// The pages shown: every one when there are few, else the ends and the
  /// current page's neighbours, nulls for the folds.
  List<int?> get _shown {
    if (pageCount <= 7) return [for (var p = 1; p <= pageCount; p++) p];
    final from = (page - 1).clamp(2, pageCount - 3);
    final to = (page + 1).clamp(4, pageCount - 1);
    return [
      1,
      if (from > 2) null,
      for (var p = from; p <= to; p++) p,
      if (to < pageCount - 1) null,
      pageCount,
    ];
  }

  /// Its style, over [ApplianceThemeData.paginationStyle], then
  /// [ApplianceThemeData.buttonStyle]: textStyle (the figures).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).paginationStyle,
      ApplianceTheme.of(context).buttonStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final figure = look
        .text(theme.textTheme.secondary)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return LayoutBuilder(
      builder: (context, box) {
        final shown = _shown;
        final gaps = (shown.length + 1) * (ApplianceSpacing.tight + 2);
        final folds = shown.where((p) => p == null).length;
        final need = (shown.length - folds + 2) * 48.0 + folds * 24 + gaps;
        // Too narrow for every key: the arrows and where you are.
        final compact = box.hasBoundedWidth && need > box.maxWidth;
        return Semantics(
          container: true,
          label:
              semanticLabel ??
              ApplianceLocalizations.of(context).paginationLabel,
          explicitChildNodes: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PageKey(
                layers: [style, theme.paginationStyle, theme.navigationStyle],
                semanticLabel: words.previousPageTooltip,
                onPressed: change != null && page > 1
                    ? () => change(page - 1)
                    : null,
                child: (ink) => _Chevron(color: ink, back: true),
              ),
              if (compact) ...[
                const SizedBox(width: ApplianceSpacing.small),
                Semantics(
                  label: words.positionLabel(page, pageCount),
                  excludeSemantics: true,
                  child: Text(
                    '${words.formatDecimal(page)} / ${words.formatDecimal(pageCount)}',
                    style: figure.copyWith(
                      color: c.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: ApplianceSpacing.tight),
              ] else
                for (final p in shown) ...[
                  const SizedBox(width: ApplianceSpacing.tight + 2),
                  if (p == null)
                    ExcludeSemantics(
                      child: SizedBox(
                        width: 24,
                        child: Text(
                          '…',
                          textAlign: TextAlign.center,
                          style: figure.copyWith(color: c.textMuted),
                        ),
                      ),
                    )
                  else
                    _PageKey(
                      layers: [
                        style,
                        theme.paginationStyle,
                        theme.navigationStyle,
                      ],
                      semanticLabel: words.positionLabel(p, pageCount),
                      current: p == page,
                      // The current page is a key among its neighbours, not
                      // one turned off: said as the current page, it takes
                      // focus and the click as they do, and a press on it
                      // changes nothing.
                      onPressed: change == null
                          ? null
                          : p == page
                          ? () {}
                          : () => change(p),
                      child: (ink) => RawCapCenter(
                        capHeightFactor: theme.capHeightFactor,
                        child: Text(
                          words.formatDecimal(p),
                          style: figure.copyWith(
                            color: ink,
                            fontWeight: p == page ? FontWeight.w600 : null,
                          ),
                        ),
                      ),
                    ),
                ],
              const SizedBox(width: ApplianceSpacing.tight + 2),
              _PageKey(
                layers: [style, theme.paginationStyle, theme.navigationStyle],
                semanticLabel: words.nextPageTooltip,
                onPressed: change != null && page < pageCount
                    ? () => change(page + 1)
                    : null,
                child: (ink) => _Chevron(color: ink),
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

/// Step progress: a lamp for each step on one seam across the panel. The
/// steps done are highlighted, the current one lit in a ring with its text in the
/// print, the steps to come out.
///
/// ```dart
/// ApplianceStepProgress(steps: const [Text('Basket'), Text('Delivery'), Text('Payment'), Text('Done')], current: 1)
/// ```
class ApplianceStepProgress extends StatelessWidget {
  /// Progress through [steps], [current] (from 0) under way.
  const ApplianceStepProgress({
    super.key,
    required this.steps,
    required this.current,
    this.style,
  }) : assert(current >= 0);

  /// The steps' names: [Text]s in the progress's print (said to a screen
  /// reader, and measured to choose a row or a column), or any widgets as
  /// given.
  final List<Widget> steps;

  /// The step under way, from 0.
  final int current;

  static const double _lamp = 12;
  static const double _ring = 22;

  /// Its style, over [ApplianceThemeData.progressStyle]: foreground (the highlighted seam).
  ///
  /// `padding`, `depth` and `shadows` don't apply: its rings are printed on the
  /// panel, the steps sharing its width.
  ///
  /// Reads only `foreground`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).progressStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final n = steps.length;
    assert(n > 1 && current < n);
    return Semantics(
      container: true,
      label: [
        ApplianceLocalizations.of(context).stepOf(current + 1, n),
        ?applianceTextOf(steps[current]),
      ].join(', '),
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, box) {
            final cell = box.maxWidth / n;
            TextStyle labelStyle(int i) => look.text(
              theme.textTheme.secondary.copyWith(
                color: i == current ? c.text : c.textMuted,
                fontWeight: i == current ? FontWeight.w600 : FontWeight.w400,
              ),
            );
            // Each step's ring: round, `_ring` across, unless a style sizes
            // or shapes it; the current one's rim the style's side.
            final ring = look.squareOf(_ring);
            final outer = applianceOuterCorners(
              theme,
              look,
              ring / 2,
              Directionality.of(context),
            );
            final rim = look.side ?? BorderSide(color: c.signal, width: 1.5);
            Widget lamp(int i) => SizedBox.square(
              dimension: ring,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: outer == null ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius: outer,
                  color: c.surface,
                  border: Border.fromBorderSide(
                    i == current
                        ? rim
                        : rim.copyWith(color: rim.color.withValues(alpha: 0)),
                  ),
                ),
                child: Center(
                  // A pill or a bar keeps within the ring.
                  child: ApplianceLamp(
                    lit: i <= current,
                    size: applianceLampFit(
                      theme.lamp.form,
                      _lamp * ring / _ring,
                      ring - 2 * ApplianceSpacing.tight,
                    ),
                  ),
                ),
              ),
            );
            if (steps.indexed.any(
              (step) =>
                  applianceLabelSize(
                        context,
                        applianceTextOf(step.$2) ?? '',
                        labelStyle(step.$1),
                      ).width +
                      4 >
                  cell,
            )) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, step) in steps.indexed)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == n - 1 ? 0 : ApplianceSpacing.small,
                      ),
                      child: Row(
                        children: [
                          lamp(i),
                          const SizedBox(width: ApplianceSpacing.small),
                          Expanded(
                            child: applianceSlot(
                              step,
                              labelStyle(i),
                              (words, style) => Text(words, style: style),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            }
            return Stack(
              children: [
                // The seam the lamps sit on, lit as far as the current step.
                PositionedDirectional(
                  top: ring / 2 - 1,
                  start: cell / 2,
                  end: cell / 2,
                  child: Container(height: 2, color: c.seamShade),
                ),
                PositionedDirectional(
                  top: ring / 2 - 1,
                  start: cell / 2,
                  width: cell * current,
                  child: Container(
                    height: 2,
                    color: look.foregroundColor ?? c.signal,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, step) in steps.indexed)
                      Expanded(
                        child: Column(
                          children: [
                            lamp(i),
                            const SizedBox(height: ApplianceSpacing.small),
                            applianceSlot(
                              step,
                              labelStyle(i),
                              (words, style) => Text(
                                words,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: style,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Widget>('steps', steps))
      ..add(IntProperty('current', current));
  }
}

/// Page dots: a lamp for each page in a ring printed round it, the one shown
/// lit. With [onChanged]
/// each lamp is a target that turns to its page.
///
/// ```dart
/// AppliancePageDots(count: 4, index: 1)
/// ```
class AppliancePageDots extends StatelessWidget {
  /// Lamps for [count] pages, [index] (from 0) lit.
  const AppliancePageDots({
    super.key,
    required this.count,
    required this.index,
    this.onChanged,
    this.style,
  }) : assert(count > 0 && index >= 0 && index < count);

  /// How many pages.
  final int count;

  /// The page shown, from 0.
  final int index;

  /// Turns to a page; null: the lamps only show.
  final ValueChanged<int>? onChanged;

  /// Its style, over [ApplianceThemeData.progressStyle]: foreground (the lamps).
  ///
  /// `side`, `shape`, `borderRadius` and `corners` don't apply: each dot is a
  /// lamp in a ring printed round it, its light blooming round it while
  /// focused.
  ///
  /// Reads only `foreground`, `padding` and `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).progressStyle,
    ], const {});
    final change = onChanged;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          if (change == null)
            Padding(
              padding:
                  look.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(
                    horizontal: ApplianceSpacing.tight,
                  ),
              child: _PrintedRing(
                child: ApplianceLamp(
                  lit: i == index,
                  color: look.foregroundColor,
                ),
              ),
            )
          else
            RawButton(
              onPressed: () => change(i),
              selected: i == index,
              // The page shown reads selected, the others not.
              semanticSelected: i == index,
              semanticLabel: RawWidgetsLocalizations.of(context)
                  .positionLabel(i + 1, count),
              excludeSemantics: true,
              builder: (context, states, _) {
                final c = ApplianceTheme.of(context).colors;
                return applianceTapTarget(
                  context,
                  look,
                  // The keys' lamp: its light blooms round its seat, no ring.
                  child: ApplianceBacklit(
                    lit: states.contains(WidgetState.focused),
                    form: ApplianceBacklitForm.bloom,
                    child: Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      // A held lamp's seat sinks into the plate, as a key
                      // does, and the lamp warms; both come back as it lets
                      // go.
                      child: SizedBox.square(
                        dimension: 20,
                        child: AnimatedApplianceSurface(
                          decoration: states.contains(WidgetState.pressed)
                              ? ApplianceSurfaceDecoration.keyDown(
                                  c,
                                  circle: true,
                                )
                              : ApplianceSurfaceDecoration(
                                  top: c.keyDownTop.withValues(alpha: 0),
                                  bottom: c.keyDownBottom.withValues(alpha: 0),
                                  circle: true,
                                ),
                          child: Center(
                            child: _PrintedRing(
                              child: ApplianceControlLamp(
                                lit: i == index,
                                color: look.foregroundColor,
                                // The pilot light a focused key's lamp takes.
                                states: {
                                  if (states.contains(WidgetState.pressed))
                                    WidgetState.focused,
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      ],
    );
    if (change != null) return row;
    return Semantics(
      label: ApplianceLocalizations.of(context).pageOf(index + 1, count),
      child: ExcludeSemantics(child: row),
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

// A page's lamp in the ring printed round it on the plate, as a panel prints
// one round each indicator: an unlit lens is dark on a dark plate, and the
// ring keeps every page in sight in either mode. It follows the lamp's form.
class _PrintedRing extends StatelessWidget {
  const _PrintedRing({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    return CustomPaint(
      painter: _RingPainter(
        theme.lamp.form,
        theme.colors.textMuted.withValues(alpha: 0.7),
      ),
      child: Padding(padding: const EdgeInsets.all(3), child: child),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.form, this.color);

  final ApplianceLampForm form;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(0.5);
    canvas.drawPath(
      applianceLampShape(form, rect.shortestSide).getOuterPath(rect),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.form != form || old.color != color;
}

/// A menubar: the menus' names on flat keys in a moulded strip; each opens
/// a plate of rows, a row's shortcut in small key caps at its end and a
/// check's lamp lit when it is on. The arrows walk the bar and the menus;
/// Escape closes them.
///
/// ```dart
/// ApplianceMenuBar(menus: [RawMenuEntry(label: 'List', children: [RawMenuEntry(label: 'Print', shortcut: 'Ctrl+P', onPressed: () {})])])
/// ```
class ApplianceMenuBar extends StatelessWidget {
  /// A menubar of [menus], each with its [RawMenuEntry.children].
  const ApplianceMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The top menus.
  final List<RawMenuEntry> menus;

  /// The bar's name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.menuStyle]: fill (the bar), the rows.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).menuStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    return RawMenuBar(
      menus: menus,
      semanticLabel: semanticLabel,
      barBuilder: (context, items) => ApplianceSurface(
        // A style's corners shape the bar's well; its keys keep their own.
        decoration: applianceCornersOn(
          ApplianceSurfaceDecoration.well(
            c,
            radius: theme.radiusTrough,
            fill: look.backgroundColor ?? c.trough,
          ),
          look,
        ),
        // Each key reaches over the well's inset above and below it.
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ApplianceMetrics.capInset,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, item) in items.indexed) ...[
                if (i > 0) const SizedBox(width: ApplianceMetrics.capInset),
                item,
              ],
            ],
          ),
        ),
      ),
      dividerBuilder: applianceMenuSeam,
      surfaceBuilder: (context, info, items) => applianceMenuPanel(info, items),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          return applianceMenuEntryRow(context, entry, states, style: style);
        }
        final open = states.contains(WidgetState.selected);
        final down = open || states.contains(WidgetState.pressed);
        // The bar's keys: their height, room and words as the style gives.
        final key = RawStyleOf([style, theme.menuStyle], states);
        final face = ApplianceSurfaceDecoration(
          top: down ? c.keyDownTop : c.keyTop.withValues(alpha: 0),
          bottom: down ? c.keyDownBottom : c.keyBottom.withValues(alpha: 0),
          lift: down ? -0.6 : 0,
          travel: down ? 0.6 : 0,
          radius: BorderRadius.circular(
            theme.radiusTrough - ApplianceMetrics.capInset,
          ),
          foreground: entry.enabled ? c.text : c.textDisabled,
          focus: states.contains(WidgetState.focused)
              ? c.focus
              : c.focus.withValues(alpha: 0),
        );
        return Padding(
          padding: const EdgeInsets.symmetric(
            vertical: ApplianceMetrics.capInset,
          ),
          child: SizedBox(
            height:
                key.sizeOf(Size(0, theme.controlHeight)).height -
                2 * ApplianceMetrics.capInset,
            child: AnimatedApplianceSurface(
              decoration: face,
              child: Padding(
                padding:
                    key.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(
                      horizontal: ApplianceSpacing.medium,
                    ),
                child: Center(
                  widthFactor: 1,
                  child: RawCapCenter(
                    capHeightFactor: theme.capHeightFactor,
                    child: Text(
                      entry.label,
                      style: key.text(
                        theme.textTheme.label.copyWith(color: face.foreground),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<RawMenuEntry>('menus', menus));
  }
}

/// A command palette's body: a search well over the commands, grouped
/// under their headings, the highlighted one lit. Up and Down move the
/// highlight; Enter runs it. Inline on a page it waits to be reached;
/// [showApplianceCommandPalette] opens it on a plate over the page.
///
/// ```dart
/// ApplianceCommandPalette(commands: [RawCommand(label: 'New list', group: 'Lists', onPressed: () {})])
/// ```
class ApplianceCommandPalette extends StatelessWidget {
  /// A palette over [commands].
  const ApplianceCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.emptyLabel,
    this.autofocus = false,
    this.maxHeight = 320,
    this.style,
  });

  /// The commands.
  final List<RawCommand> commands;

  /// Takes the command chosen; null runs its own [RawCommand.onPressed].
  final ValueChanged<RawCommand>? onSelected;

  /// What the well says while empty; null reads the reader's word
  /// ("Search").
  final String? hintText;

  /// What the list says when nothing matches; null reads the reader's words
  /// ("No results").
  final String? emptyLabel;

  /// Whether the well takes the focus when shown.
  final bool autofocus;

  /// The list's greatest height before it scrolls.
  final double maxHeight;

  /// Its style, over [ApplianceThemeData.menuStyle]: the rows.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    return RawCommandPalette(
      commands: commands,
      onSelected: onSelected,
      autofocus: autofocus,
      maxHeight: maxHeight,
      layoutBuilder: (context, field, results) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          const SizedBox(height: ApplianceSpacing.small),
          results,
        ],
      ),
      fieldBuilder: (context, field) => ListenableBuilder(
        listenable: field.focusNode,
        builder: (context, _) => _PaletteWell(field: field, hint: hintText),
      ),
      groupBuilder: (context, group) => Padding(
        padding: const EdgeInsetsDirectional.only(
          start: ApplianceSpacing.medium,
          top: ApplianceSpacing.small,
          bottom: ApplianceSpacing.tight,
        ),
        child: Text(
          upperCaseFor(group, Localizations.maybeLocaleOf(context)),
          semanticsLabel: group,
          style: theme.textTheme.legend.copyWith(color: c.textMuted),
        ),
      ),
      emptyBuilder: (context) => SizedBox(
        height: theme.controlHeight,
        child: Center(
          child: Text(
            emptyLabel ?? RawWidgetsLocalizations.of(context).noResultsLabel,
            style: theme.textTheme.body.copyWith(color: c.textMuted),
          ),
        ),
      ),
      itemBuilder: (context, command, states) => ApplianceMenuRow(
        style: style,
        label: Text(command.label),
        states: states,
        enabled: command.enabled,
        trailing: command.shortcut == null
            ? null
            : ApplianceMenuShortcut(command.shortcut!),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('commands', commands.length));
  }
}

/// The palette's search well: a lens, then the text. Enter runs the
/// highlighted command from onEditingComplete, so the well keeps its focus
/// (and its typing, on the web) when the palette stays open.
class _PaletteWell extends StatelessWidget {
  const _PaletteWell({required this.field, required this.hint});

  final RawComboboxField field;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final focused = field.focusNode.hasFocus;
    final hint =
        this.hint ?? RawWidgetsLocalizations.of(context).searchFieldLabel;
    // The well's ground: a press on the lens or the inset is the words'.
    return MouseRegion(
      cursor: SystemMouseCursors.text,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: field.focusNode.requestFocus,
        child: AnimatedApplianceSurface(
          decoration: ApplianceSurfaceDecoration.well(
            c,
            radius: theme.radiusWell,
          ).copyWith(focus: focused ? c.focus : c.focus.withValues(alpha: 0)),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: ApplianceSpacing.medium,
              end: ApplianceSpacing.medium,
            ),
            child: Row(
              children: [
                applianceGlyph(
                  context,
                  RawGlyph.search,
                  size: 20,
                  color: c.textMuted,
                ),
                const SizedBox(width: ApplianceSpacing.small),
                Expanded(
                  child: RawCapCenter(
                    capHeightFactor: theme.capHeightFactor,
                    child: ApplianceBareField(
                      controller: field.controller,
                      focusNode: field.focusNode,
                      minHeight: theme.controlHeight,
                      hint: hint,
                      semanticLabel: hint,
                      onEditingComplete: field.submit,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a command palette on a plate over the page, the page dimmed
/// behind it; Escape or a press outside closes it. A command chosen runs
/// after it closed. [hint] is what the well says while empty; null reads
/// the reader's word ("Search").
///
/// ```dart
/// showApplianceCommandPalette(context: context, commands: [RawCommand(label: 'New list', onPressed: () {})])
/// ```
Future<void> showApplianceCommandPalette({
  required BuildContext context,
  required List<RawCommand> commands,
  String? hint,
}) {
  final theme = ApplianceTheme.of(context);
  return showRawCommandPalette(
    context: context,
    barrierColor: theme.colors.scrim,
    palette: (run) => RawCommandPalette(
      commands: commands,
      onSelected: run,
      fieldBuilder: (context, field) => ListenableBuilder(
        listenable: field.focusNode,
        builder: (context, _) => _PaletteWell(field: field, hint: hint),
      ),
      itemBuilder: (context, command, states) => ApplianceMenuRow(
        label: Text(command.label),
        states: states,
        enabled: command.enabled,
        trailing: command.shortcut == null
            ? null
            : ApplianceMenuShortcut(command.shortcut!),
      ),
      groupBuilder: (context, group) {
        final theme = ApplianceTheme.of(context);
        return Padding(
          padding: const EdgeInsetsDirectional.only(
            start: ApplianceSpacing.medium,
            top: ApplianceSpacing.small,
            bottom: ApplianceSpacing.tight,
          ),
          child: Text(
            upperCaseFor(group, Localizations.maybeLocaleOf(context)),
            semanticsLabel: group,
            style: theme.textTheme.legend.copyWith(
              color: theme.colors.textMuted,
            ),
          ),
        );
      },
      layoutBuilder: (context, field, results) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          const SizedBox(height: ApplianceSpacing.small),
          results,
        ],
      ),
    ),
    // The theme round the button that opens it, as the look's dialogs take.
    surfaceBuilder: (context, palette) => ApplianceTheme(
      data: theme,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ApplianceSpacing.regular,
          ),
          child: ApplianceSurface(
            decoration: ApplianceSurfaceDecoration.plate(
              theme.colors,
              radius: theme.radiusPanel,
            ),
            child: Padding(
              padding: const EdgeInsets.all(ApplianceSpacing.medium),
              child: palette,
            ),
          ),
        ),
      ),
    ),
  );
}
