/// Gloss's ways of saying where you are and going on: the breadcrumb, the
/// pagination trough, the step progress (sockets that fill with gel), the
/// page dots, the menubar and the command palette.
library;

import 'parts/part_style.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'fonts.dart';
import 'parts/entry_parts.dart';
import 'parts/menu_parts.dart';
import 'parts/corners.dart';
import 'popovers.dart';
import 'surface.dart';
import 'parts/content.dart';
import 'parts/glyph.dart';
import 'theme.dart';

/// One step of a [GlossBreadcrumb].
@immutable
class GlossCrumb {
  /// A crumb reading [label] that goes back there on [onPressed].
  const GlossCrumb(this.label, {this.onPressed, this.semanticLabel});

  /// Its text.
  final Widget label;

  /// Spoken name for an app widget without its own text.
  final String? semanticLabel;

  /// Goes there; null on the last crumb (where you are).
  final VoidCallback? onPressed;
}

/// A breadcrumb: the way down to here, each step a jade link, the steps
/// parted by small chevrons engraved into the page, here in plain text colour.
///
/// ```dart
/// GlossBreadcrumb(crumbs: [GlossCrumb(Text('Recipes'), onPressed: () {}), GlossCrumb(Text('Lemon risotto'))])
/// ```
class GlossBreadcrumb extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A breadcrumb of [crumbs], the last where you are.
  const GlossBreadcrumb({super.key, required this.crumbs, this.style});

  /// The steps, the first the top.
  final List<GlossCrumb> crumbs;

  /// Its own style, over [GlossThemeData.breadcrumbStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).breadcrumbStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: RawChipGroup(
        crossAxisAlignment: WrapCrossAlignment.center,
        // Wrapped rows stand one target apart: the links' targets meet.
        children: [
          for (final (i, crumb) in crumbs.indexed)
            // A separator wraps with the place it leads to, so a wrapped
            // breadcrumb never ends a row on one.
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: GlossMetrics.borderPadding,
                    ),
                    child: ExcludeSemantics(
                      child: GlossRoleIcon(
                        rtl
                            ? LucideIcons.chevronLeft
                            : LucideIcons.chevronRight,
                        size: 14,
                        color: c.textSecondary,
                        shadows: [
                          Shadow(
                            color: c.letterpress,
                            offset: Offset(0, c.letterpressBelow ? 1 : -1),
                          ),
                        ],
                      ),
                    ),
                  ),
                Flexible(child: _place(context, theme, i, crumb)),
              ],
            ),
        ],
      ),
    );
  }

  // A place: the page itself (the last) or one with no way back in words,
  // else a link back to it.
  Widget _place(
    BuildContext context,
    GlossThemeData theme,
    int i,
    GlossCrumb crumb,
  ) {
    if (i < crumbs.length - 1 && crumb.onPressed != null) {
      return _CrumbLink(crumb: crumb, style: style);
    }
    return Semantics(
      // The last crumb is the page: a screen reader hears so.
      selected: i == crumbs.length - 1,
      label: crumb.semanticLabel,
      excludeSemantics: crumb.semanticLabel != null,
      // As tall as a link's target, so wrapped rows stand evenly apart.
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: RawTapTargets.of(context).sizeOn().height,
        ),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GlossMetrics.borderPadding,
            ),
            child: glossContent(
              crumb.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.secondary
                  .copyWith(
                    color: theme.colors.text,
                    fontWeight: FontWeight.w600,
                    fontVariations: glossWeightAxis(FontWeight.w600),
                  )
                  .merge(
                    RawStyleOf([
                      style,
                      theme.breadcrumbStyle,
                    ], const {}).textStyle,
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
    properties.add(IntProperty('crumbs', crumbs.length));
  }
}

class _CrumbLink extends StatelessWidget {
  const _CrumbLink({required this.crumb, required this.style});

  final GlossCrumb crumb;
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: crumb.onPressed,
      role: RawButtonRole.link,
      semanticLabel: crumb.semanticLabel ?? glossLabelText(crumb.label),
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.breadcrumbStyle], states);
        final pressed = states.contains(WidgetState.pressed);
        final ink =
            layered.foregroundColor ??
            (pressed ? Color.lerp(c.jadeText, c.text, 0.45)! : c.jadeText);
        final clear = c.page.withValues(alpha: 0);
        return RawTapTargetPadding(
          child: AnimatedGlossSurface(
            decoration: GlossSurfaceDecoration(
              top: clear,
              middle: clear,
              bottom: clear,
              foreground: ink,
              radius: glossCorner(theme, RawCorner.extraSmall, 6),
              corners: glossCornersOf(
                theme,
                layered,
                RawCorner.extraSmall,
                Directionality.of(context),
              ),
              focus: glossGlazeOf(c, states),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: GlossMetrics.borderPadding,
              ),
              child: glossContent(
                crumb.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.secondary
                    .copyWith(
                      color: ink,
                      decoration: pressed ? TextDecoration.underline : null,
                      decorationColor: ink,
                    )
                    .merge(layered.textStyle),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The pages a pagination shows around [page] of [count] (0-based), with
/// null where a run is left out: always as many cells, wherever [page] is.
List<int?> _pageWindow(int page, int count, {int around = 1}) {
  if (count <= 2 * around + 5) return [for (var i = 0; i < count; i++) i];
  final shown = <int>{
    0,
    count - 1,
    for (var i = page - around; i <= page + around; i++)
      if (i >= 0 && i < count) i,
  };
  // Near an end, show enough at that end that a gap never hides one page.
  if (page <= around + 2) {
    for (var i = 0; i <= around * 2 + 2 && i < count; i++) {
      shown.add(i);
    }
  }
  if (page >= count - around - 3) {
    for (var i = count - 1; i >= count - around * 2 - 3 && i >= 0; i--) {
      shown.add(i);
    }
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

/// Pagination: the pages set in a trough, the current one standing up as a
/// pearl key with jade figures, chevron beads at the ends. Runs of pages far
/// from here fold to an ellipsis.
///
/// ```dart
/// GlossPagination(page: 2, pageCount: 12, onPageChanged: (page) {})
/// ```
class GlossPagination extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Pagination at [page] (0-based) of [pageCount].
  const GlossPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
    this.style,
  }) : assert(pageCount > 0),
       assert(page >= 0 && page < pageCount);

  /// The current page, from 0.
  final int page;

  /// How many pages.
  final int pageCount;

  /// The page to go to; null disables it.
  final ValueChanged<int>? onPageChanged;

  /// Its own style, over [GlossThemeData.paginationStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).paginationStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final narrow = MediaQuery.sizeOf(context).width < 420;
    final window = _pageWindow(page, pageCount, around: narrow ? 0 : 1);
    // The current page is a plate inset 4 in the trough, its corners 4
    // less (concentric), as a lit row in a well.
    const inset = 4.0;
    final key = theme.controlHeight - 2 * inset;
    final corner = glossCorner(theme, RawCorner.small) + inset;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // An app's corners for the keys (its style's `corners`): the arrows'
    // outer corners take them and the trough runs concentric outside; the
    // pages between keep their own.
    final keys = glossCornersOf(
      theme,
      RawStyleOf([style, theme.paginationStyle], const {}),
      RawCorner.small,
      Directionality.of(context),
    );
    Widget cell({
      required String semanticLabel,
      required VoidCallback? onPressed,
      required Widget child,
      bool current = false,
      bool starts = false,
      bool ends = false,
    }) => RawButton(
      onPressed: onPageChanged == null ? null : onPressed,
      semanticLabel: semanticLabel,
      selected: current,
      semanticSelected: current,
      builder: (context, states, _) {
        final layered = RawStyleOf(
          [style, theme.paginationStyle],
          {...states, if (current) WidgetState.selected},
        );
        final disabled = states.contains(WidgetState.disabled);
        final clear = c.well.withValues(alpha: 0);
        var face = current
            ? GlossSurfaceDecoration.pearl(c, radius: corner - inset)
            : GlossSurfaceDecoration(
                top: clear,
                middle: clear,
                bottom: clear,
                foreground: c.text,
                radius: corner - inset,
              );
        if (current && layered.backgroundColor != null) {
          face = face.glazed(layered.backgroundColor!);
        }
        // A page's tap is the trough's whole height (a control's); its plate
        // stands inset 4 in it.
        return RawTapTargetPadding(
          child: SizedBox(
            height: theme.controlHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: inset),
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: key),
                child: AnimatedGlossSurface(
                  decoration: face.copyWith(
                    corners: keys == null
                        ? null
                        : glossEndCorners(
                            keys,
                            Radius.circular(corner - inset),
                            starts: starts,
                            ends: ends,
                          ),
                    foreground:
                        layered.foregroundColor ??
                        (disabled
                            ? c.textDisabled
                            : current && c.brightness == Brightness.light
                            ? c.jadeText
                            : c.text),
                    travel: states.contains(WidgetState.pressed) ? 1 : 0,
                    focus: glossGlazeOf(c, states),
                  ),
                  child: Center(widthFactor: 1, child: child),
                ),
              ),
            ),
          ),
        );
      },
    );
    Widget figure(int p) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: GlossSpacing.small),
      child: Builder(
        builder: (context) => RawCapCenter(
          capHeightFactor: glossCapHeightFactor,
          child: Text(
            '${p + 1}',
            style: theme.textTheme.label.copyWith(
              color: DefaultTextStyle.of(context).style.color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SizedBox(
        height: theme.controlHeight,
        child: GlossSurface(
          decoration: GlossSurfaceDecoration.well(
            c,
            radius: corner,
          ).copyWith(corners: glossCornersInset(keys, -inset)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: inset),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                cell(
                  starts: true,
                  semanticLabel: words.previousPageTooltip,
                  onPressed: page > 0 ? () => onPageChanged!(page - 1) : null,
                  child: GlossRoleIcon(
                    rtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
                    size: 18,
                  ),
                ),
                for (final p in window)
                  if (p == null)
                    SizedBox(
                      width: 24,
                      // Set on the figures' line, as they are.
                      child: Center(
                        child: ExcludeSemantics(
                          child: RawCapCenter(
                            capHeightFactor: glossCapHeightFactor,
                            child: Text(
                              '…',
                              style: theme.textTheme.label.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    cell(
                      semanticLabel: words.positionLabel(p + 1, pageCount),
                      onPressed: p == page ? () {} : () => onPageChanged!(p),
                      current: p == page,
                      child: figure(p),
                    ),
                cell(
                  ends: true,
                  semanticLabel: words.nextPageTooltip,
                  onPressed: page < pageCount - 1
                      ? () => onPageChanged!(page + 1)
                      : null,
                  child: GlossRoleIcon(
                    rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
                    size: 18,
                  ),
                ),
              ],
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
      ..add(IntProperty('page', page))
      ..add(IntProperty('pageCount', pageCount));
  }
}

/// Step progress: a socket for each step, joined by a groove pressed into
/// the page. Steps done fill with jade gel and a tick, the current one is
/// a jade gel bead with its number, the ones to come are empty sockets.
/// The groove fills with gel up to here.
///
/// ```dart
/// GlossStepProgress(steps: const ['Recipes', 'Days', 'List'], currentStep: 1)
/// ```
class GlossStepProgress extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Progress through [steps], at [currentStep] (0-based).
  const GlossStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  }) : assert(currentStep >= 0);

  /// The steps' names.
  final List<String> steps;

  /// The step you are on, from 0; [steps]' length when all are done.
  final int currentStep;

  /// Its own style, over [GlossThemeData.stepProgressStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).stepProgressStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.stepProgressStyle], const {});
    const bead = 28.0;
    final narrow = MediaQuery.sizeOf(context).width < 420;
    return Semantics(
      container: true,
      label: steps.isEmpty
          ? null
          : words.positionLabel(
              (currentStep + 1).clamp(1, steps.length),
              steps.length,
            ),
      // One groove runs behind the beads from the first's middle to the
      // last's (the beads cover it), its gel filled up to the current step.
      child: Stack(
        children: [
          if (steps.length > 1)
            Positioned(
              left: _slot / 2,
              right: _slot / 2,
              top: bead / 2 - 3,
              height: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GlossSurface(decoration: GlossSurfaceDecoration.well(c)),
                  TweenAnimationBuilder<double>(
                    tween: Tween(
                      end: (currentStep / (steps.length - 1)).clamp(0.0, 1.0),
                    ),
                    duration: const Duration(milliseconds: 360),
                    curve: Curves.easeOutCubic,
                    builder: (context, fill, _) => FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: fill,
                      child: fill == 0
                          ? null
                          : Padding(
                              padding: const EdgeInsets.all(
                                GlossMetrics.hairline,
                              ),
                              child: GlossSurface(
                                decoration: GlossSurfaceDecoration.gel(c)
                                    .copyWith(
                                      lift: 0,
                                      lens: 0.5,
                                      glow: c.jadeGlow,
                                    ),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, step) in steps.indexed)
                _StepBead(
                  index: i,
                  label: step,
                  done: i < currentStep,
                  here: i == currentStep,
                  showLabel: !narrow || i == currentStep,
                  size: bead,
                  tint: layered.backgroundColor,
                ),
            ],
          ),
        ],
      ),
    );
  }

  // The room each step takes: its bead, and its name under it.
  static const double _slot = 72;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('steps', steps))
      ..add(IntProperty('currentStep', currentStep));
  }
}

class _StepBead extends StatelessWidget {
  const _StepBead({
    required this.index,
    required this.label,
    required this.done,
    required this.here,
    required this.showLabel,
    required this.size,
    required this.tint,
  });

  final int index;
  final String label;
  final bool done;
  final bool here;
  final bool showLabel;
  final double size;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    var face = done || here
        ? GlossSurfaceDecoration.gel(c).copyWith(lift: here ? 0.8 : 0.4)
        : GlossSurfaceDecoration.well(c);
    if ((done || here) && tint != null) face = face.glazed(tint!);
    return SizedBox(
      width: GlossStepProgress._slot,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: size,
            child: AnimatedGlossSurface(
              decoration: face.copyWith(
                foreground: done || here ? c.onJade : c.textSecondary,
              ),
              child: Center(
                child: done
                    ? const GlossRoleIcon(LucideIcons.check, size: 16)
                    : Text(
                        RawWidgetsLocalizations.of(context)
                            .formatDecimal(index + 1),
                        style: theme.textTheme.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          fontVariations: glossWeightAxis(FontWeight.w700),
                          color: here ? c.onJade : c.textSecondary,
                        ),
                      ),
              ),
            ),
          ),
          if (showLabel) ...[
            const SizedBox(height: GlossSpacing.tight + 2),
            RawWholeLetters(
              child: Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.caption.copyWith(
                  color: here ? c.text : c.textSecondary,
                  fontWeight: here ? FontWeight.w600 : null,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Page dots: a small socket for each page pressed into the surface, the
/// current one a lozenge of jade gel. With [onPageChanged] each dot goes to its
/// page.
///
/// ```dart
/// GlossPageDots(pageCount: 4, page: 1)
/// ```
class GlossPageDots extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Dots for [pageCount] pages, at [page].
  const GlossPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.style,
  });

  /// How many pages.
  final int pageCount;

  /// The page shown.
  final int page;

  /// The page to go to; null: the dots only show.
  final ValueChanged<int>? onPageChanged;

  /// Its own style, over [GlossThemeData.pageDotsStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).pageDotsStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.pageDotsStyle], const {});
    Widget dot(int i, [Set<WidgetState> states = const {}]) {
      final on = i == page;
      var gel = GlossSurfaceDecoration.gel(c).copyWith(lift: 0.3, lens: 0.6);
      if (layered.backgroundColor != null) {
        gel = gel.glazed(layered.backgroundColor!);
      }
      // A page not shown is an empty socket that reads at 3:1 on the page
      // and on a porcelain sheet (a dialog's, a card's), day and night, so
      // the dots are found at a glance: its floor a little past that, for
      // the rim's shade over it.
      final socket = GlossSurfaceDecoration.well(c);
      final dark = c.brightness == Brightness.light
          ? const Color(0xff767b80)
          : const Color(0xff808386);
      // A socket under the pointer or the keys lights jade from inside, as
      // the page shown does: half way for a pointer, whole for the keys.
      final held = states.contains(WidgetState.pressed);
      final lit = states.contains(WidgetState.focused)
          ? 1.0
          : states.contains(WidgetState.hovered) || held
          ? 0.55
          : 0.0;
      final floor = Color.lerp(dark, c.jade, lit)!;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        width: on ? 22 : 8,
        height: 8,
        child: AnimatedGlossSurface(
          decoration:
              (on
                      ? gel
                      : socket.copyWith(
                          top: floor,
                          middle: floor,
                          bottom: floor,
                          // A shallow socket: at 8 px a deep one's shade
                          // would cover its floor. Held, it is pressed deep.
                          lift: held ? -1 : -0.4,
                        ))
                  .copyWith(
                    focus: glossGlazeOf(c, states),
                    travel: states.contains(WidgetState.pressed) ? 1 : 0,
                  ),
        ),
      );
    }

    final gap = math.max(16.0, RawTapTargets.of(context).sizeOn().width - 8);
    final dots = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < pageCount; i++)
          onPageChanged == null
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: GlossSpacing.tight,
                  ),
                  child: dot(i),
                )
              : RawButton(
                  onPressed: () => onPageChanged!(i),
                  semanticLabel: words.positionLabel(i + 1, pageCount),
                  selected: i == page,
                  semanticSelected: i == page,
                  // Each slot is its dot's length and one gap, the gap as
                  // wide as a finger or a pointer needs round an 8 dot, so
                  // the gaps either side of the current page's longer dot
                  // are the others' and the row is centred on its dots. The
                  // slot grows with the dot.
                  builder: (context, states, _) => RawTapTargetPadding(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      width: (i == page ? 22 : 8) + gap,
                      height: 24,
                      alignment: Alignment.center,
                      child: dot(i, states),
                    ),
                  ),
                ),
      ],
    );
    if (onPageChanged != null) return dots;
    return Semantics(
      label: words.positionLabel(page + 1, pageCount),
      child: ExcludeSemantics(child: dots),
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

/// One menu of a [GlossMenuBar].
@immutable
class GlossMenuBarMenu {
  /// A menu named [label] holding [items].
  const GlossMenuBarMenu(this.label, this.items, {this.semanticLabel});

  /// What the bar says.
  final Widget label;

  /// Spoken name for content that has no plain text.
  final String? semanticLabel;

  /// The name used for announcements and keyboard matching.
  String get spokenLabel => semanticLabel ?? glossLabelText(label);

  /// Its rows.
  final List<GlossMenuItem> items;
}

/// A menubar: a level chrome strip of menus for a desktop window. A press or
/// the keys open a menu, and while one is open the pointer moves along the
/// bar to open the others; Left and Right move between menus.
///
/// ```dart
/// GlossMenuBar(menus: [GlossMenuBarMenu(Text('Recipe'), [GlossMenuItem(label: Text('New'), onPressed: () {})])])
/// ```
class GlossMenuBar extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A menubar of [menus].
  const GlossMenuBar({super.key, required this.menus, this.style});

  /// The menus.
  final List<GlossMenuBarMenu> menus;

  /// Its own style, over [GlossThemeData.menuBarStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).menuBarStyle], const {}),
    _buildPart,
    pad: false,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.menuBarStyle];
    final bar = RawStyleOf(layers, const {});
    // The strip is chrome, as a bar is: level, in the bars' glaze, edged by
    // a hairline; only the menu a pointer is on rises as a plate.
    var strip = GlossSurfaceDecoration(
      top: c.barTop,
      middle: c.barMiddle,
      bottom: c.barBottom,
      edge: c.hairline,
      foreground: c.text,
      radius: glossCorner(theme, RawCorner.small),
    );
    if (bar.backgroundColor != null) strip = strip.glazed(bar.backgroundColor!);
    return RawMenuBar(
      menus: [
        for (final menu in menus)
          RawMenuEntry(
            label: menu.spokenLabel,
            labelWidget: menu.label,
            children: [
              for (final item in menu.items)
                RawMenuEntry(
                  label: item.spokenLabel,
                  labelWidget: item.label,
                  onPressed: item.onPressed,
                  shortcut: item.shortcut,
                  data: item,
                  isDestructiveAction: item.isDestructiveAction,
                ),
            ],
          ),
      ],
      // The strip holds its menus' plates 3 in from its rim; a plate is a
      // tap's height at least (a finger's on a touch screen).
      barBuilder: (context, items) => SizedBox(
        height: math.max(
          bar.minimumSize?.height ?? 40,
          RawTapTargets.of(context).sizeOn().height + 6,
        ),
        child: GlossSurface(
          decoration: strip,
          child: Padding(
            padding: const EdgeInsets.all(GlossMetrics.frameBorderWidth),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
          ),
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          final item = entry.data as GlossMenuItem?;
          return GlossMenuRow(
            label: entry.labelWidget ?? Text(entry.label),
            icon: item?.icon,
            isDestructiveAction: entry.isDestructiveAction,
            states: states,
            trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
          );
        }
        final layered = RawStyleOf(layers, states);
        final open = states.contains(WidgetState.selected);
        final plate = glossRowPlate(
          c,
          highlighted: open,
          pressed: states.contains(WidgetState.pressed),
          radius: glossCorner(theme, RawCorner.small, 11),
        );
        return AnimatedGlossSurface(
          decoration: plate.copyWith(
            foreground: layered.foregroundColor ?? c.text,
            focus: glossGlazeOf(c, states),
            corners: glossCornersOf(
              theme,
              layered,
              RawCorner.small,
              Directionality.of(context),
            ),
          ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: GlossSpacing.medium),
            child: Center(
              widthFactor: 1,
              child: Builder(
                builder: (context) => RawCapCenter(
                  capHeightFactor: glossCapHeightFactor,
                  child: Text(
                    entry.label,
                    maxLines: 1,
                    style: theme.textTheme.label
                        .copyWith(
                          color: DefaultTextStyle.of(context).style.color,
                        )
                        .merge(layered.textStyle),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) => glossPanelArrival(
        info,
        GlossMenuPanel(
          maxHeight: info.maxSize.height.clamp(120.0, 420.0),
          children: items,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<GlossMenuBarMenu>('menus', menus));
  }
}

/// One command of a [GlossCommandPalette].
@immutable
class GlossCommand {
  /// A command named [label] that does [onPressed].
  const GlossCommand({
    required this.label,
    this.semanticLabel,
    required this.onPressed,
    this.group,
    this.icon,
    this.shortcut,
    this.keywords = const [],
  });

  /// What it says.
  final Widget label;

  /// Spoken name for content that has no plain text.
  final String? semanticLabel;

  /// The name used for announcements and keyboard matching.
  String get spokenLabel => semanticLabel ?? glossLabelText(label);

  /// What it does; null disables it.
  final VoidCallback? onPressed;

  /// The heading it lists under.
  final String? group;

  /// Its glyph: an [Icon] (sized and coloured by the row), an SVG, a painted
  /// mark.
  final Widget? icon;

  /// The keys that do it too.
  final String? shortcut;

  /// More words it is found by.
  final List<String> keywords;
}

/// A command palette: a search well over a list of commands, the best
/// matches first. Up and Down move the highlighted row and Enter runs it, the
/// focus staying in the well.
///
/// ```dart
/// GlossCommandPalette(commands: [GlossCommand(label: Text('New recipe'), onPressed: () {})])
/// ```
class GlossCommandPalette extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A palette of [commands].
  const GlossCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.emptyText,
    this.autofocus = false,
    this.style,
  });

  /// The commands.
  final List<GlossCommand> commands;

  /// Takes the chosen command; null runs its own onPressed.
  final ValueChanged<GlossCommand>? onSelected;

  /// What the empty well says; null: the platform's word for search.
  final String? hintText;

  /// What it says when nothing matches; null: the platform's words.
  final String? emptyText;

  /// Whether the well takes the focus once built.
  final bool autofocus;

  /// Its own style, over [GlossThemeData.commandPaletteStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  RawCommandPalette _body(BuildContext context, ValueChanged<RawCommand>? run) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final said = hintText ?? words.searchFieldLabel;
    return RawCommandPalette(
      commands: [
        for (final command in commands)
          RawCommand(
            label: command.spokenLabel,
            labelWidget: command.label,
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
      // The field is a node of its own: a screen reader outlines its well,
      // never the page round the palette.
      fieldBuilder: (context, field) => ListenableBuilder(
        listenable: field.focusNode,
        builder: (context, _) => Semantics(
          container: true,
          child: GlossEntryWell(
            focusNode: field.focusNode,
            decoration: glossEntryDecoration(theme, {
              if (field.focusNode.hasFocus) WidgetState.focused,
            }),
            leading: const GlossRoleIcon(LucideIcons.search),
            // Enter runs the lit command in onEditingComplete alone: the well
            // keeps the focus, and with no onSubmitted Flutter does not
            // restart its text input (a browser's restarted input takes no
            // typing).
            child: GlossEntryText(
              controller: field.controller,
              focusNode: field.focusNode,
              hint: said,
              semanticLabel: said,
              onEditingComplete: field.submit,
            ),
          ),
        ),
      ),
      itemBuilder: (context, command, states) {
        final given = command.data! as GlossCommand;
        return GlossMenuRow(
          label: given.label,
          icon: given.icon,
          states: states,
          trailing: given.shortcut == null ? null : Text(given.shortcut!),
        );
      },
      groupBuilder: (context, group) => Padding(
        padding: const EdgeInsets.fromLTRB(
          GlossSpacing.medium,
          GlossSpacing.medium,
          GlossSpacing.medium,
          GlossSpacing.tight,
        ),
        child: Text(
          group,
          style: glossLetterpress(
            theme.textTheme.caption.copyWith(
              color: c.textSecondary,
              fontWeight: FontWeight.w600,
            ),
            c,
          ),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.all(GlossSpacing.medium),
        child: Text(
          emptyText ?? words.noResultsLabel,
          style: theme.textTheme.secondary,
        ),
      ),
      layoutBuilder: (context, field, results) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          const SizedBox(height: GlossSpacing.small),
          Flexible(child: results),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _palettePanel(
    context,
    style,
    _body(
      context,
      onSelected == null ? null : (c) => onSelected!(c.data! as GlossCommand),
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

Widget _palettePanel(BuildContext context, GlossStyle? style, Widget child) {
  final theme = GlossTheme.of(context);
  final c = theme.colors;
  final layered = RawStyleOf([style, theme.commandPaletteStyle], const {});
  var face =
      glossPanelDecoration(
        c,
        radius: glossCorner(theme, RawCorner.extraLarge, 20),
      ).copyWith(
        shape: glossMould(layered, theme),
        side: layered.side,
        depth: layered.depth,
        shadows: layered.shadows,
        corners: glossCornersOf(
          theme,
          layered,
          RawCorner.extraLarge,
          Directionality.of(context),
        ),
      );
  if (layered.backgroundColor != null) {
    face = face.glazed(layered.backgroundColor!);
  }
  return ConstrainedBox(
    constraints: glossConstraints(
      layered,
      maximum: const Size(560, double.infinity),
    ),
    child: GlossSurface(
      decoration: face,
      child: Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.all(GlossSpacing.small),
        child: glossPartBody(
          context,
          layered,
          (_) => child,
          decorate: false,
          pad: false,
          size: false,
        ),
      ),
    ),
  );
}

/// Opens the command palette over the page, a little above its middle,
/// closing when a command runs, on Escape or on a press outside.
///
/// [style] reads only `fill`, `foreground`, `iconColor`, `edge`, `side`,
/// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
/// `shadows` and `tapTargetSize`.
///
/// ```dart
/// showGlossCommandPalette(context, commands: [GlossCommand(label: Text('New recipe'), onPressed: () {})])
/// ```
Future<void> showGlossCommandPalette(
  BuildContext context, {
  required List<GlossCommand> commands,
  String? hintText,
  GlossStyle? style,
}) {
  final theme = GlossTheme.of(context);
  return showRawCommandPalette(
    context: context,
    barrierColor: theme.colors.scrim,
    palette: (run) => GlossCommandPalette(
      commands: commands,
      hintText: hintText,
      autofocus: true,
      style: style,
    )._body(context, run),
    surfaceBuilder: (context, palette) => GlossTheme(
      data: theme,
      child: Padding(
        padding: const EdgeInsets.all(GlossSpacing.regular),
        child: Builder(
          builder: (context) => _palettePanel(context, style, palette),
        ),
      ),
    ),
  );
}
