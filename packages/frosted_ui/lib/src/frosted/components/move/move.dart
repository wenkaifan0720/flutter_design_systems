import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../glyphs.dart';
import '../../localizations.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/hit_slop.dart';
import '../../parts/own_pointer.dart';
import '../../parts/solid.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';

/// One step of a [FrostedBreadcrumb]: its [label], and where a press takes
/// the reader ([onPressed]); the last step is the page itself.
class FrostedBreadcrumbItem {
  /// A step named [label].
  const FrostedBreadcrumbItem(this.label, {this.onPressed, this.key});

  /// The step's words.
  final Widget label;

  /// Where a press goes; null for a step that is not a link.
  final VoidCallback? onPressed;

  /// A key for the step's target.
  final Key? key;
}

/// Where the page stands in the app's tree: each step from the root as a
/// link in the quiet text colour, a chevron between (mirrored right to left), the
/// last step (the page) in the text colour and not a link. The steps wrap onto a
/// second line rather than cut. Read aloud as a navigation list, the last
/// step said to be the current page.
///
/// ```dart
/// FrostedBreadcrumb(items: [FrostedBreadcrumbItem(Text('Home'), onPressed: home), FrostedBreadcrumbItem(Text('Projects'), onPressed: projects), FrostedBreadcrumbItem(Text('Lighthouse'))])
/// ```
class FrostedBreadcrumb extends StatelessWidget {
  /// The trail of [items], root first.
  const FrostedBreadcrumb({
    required this.items,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The steps, root first; the last is the page.
  final List<FrostedBreadcrumbItem> items;

  /// What a screen reader calls the trail.
  final String? semanticLabel;

  /// This part's style, over the theme's `components.breadcrumb`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.breadcrumb],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final children = <Widget>[];
    for (final (i, item) in items.indexed) {
      final last = i == items.length - 1;
      if (i > 0) {
        children.add(
          ExcludeSemantics(
            child: FrostedGlyph(
              RawGlyph.chevronEnd,
              size: 14,
              color: t.colorScheme.textTertiary,
            ),
          ),
        );
      }
      // A link's word takes the text colour under a pointer or a press, as
      // a link in a line does.
      Widget wordIn(Color ink) => frostedText(
        context,
        item.label,
        last
            ? t.textTheme.link.semibold.c(t.colorScheme.textPrimary)
            : t.textTheme.link.c(ink),
      );
      final word = wordIn(t.colorScheme.textSecondary);
      children.add(
        last || item.onPressed == null
            ? Semantics(
                key: item.key,
                selected: last,
                label: frostedPlainText(item.label),
                excludeSemantics: true,
                // A step that is not a link stands as tall as the links'
                // targets, so a line holding only the page steps from the
                // line above as the links' lines do.
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: FrostedBreakpoints.hitTargetOf(context),
                  ),
                  child: Center(widthFactor: 1, child: word),
                ),
              )
            : FrostedOwnPointer(
                child: FrostedPressable(
                  key: item.key,
                  onPressed: item.onPressed,
                  semanticLabel: frostedPlainText(item.label),
                  role: FrostedPressRole.link,
                  radius: FrostedSpacing.s4,
                  builder: (context, states, _) =>
                      TweenAnimationBuilder<Color?>(
                        tween: ColorTween(
                          end: frostedPointed(states)
                              ? t.colorScheme.textPrimary
                              : t.colorScheme.textSecondary,
                        ),
                        duration: FrostedMotion.of(context).fast,
                        curve: FrostedMotion.of(context).curve,
                        builder: (context, ink, _) => wordIn(ink!),
                      ),
                ),
              ),
      );
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      // The crumbs stand 6 apart, their targets taking the room between
      // them (ui_core's chip group).
      child: RawChipGroup(
        spacing: FrostedSpacing.s6,
        runSpacing: FrostedSpacing.s4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedBreadcrumbItem>('items', items))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// Pages of a long list, one at a time: the previous and next glyph
/// buttons either side of the page numbers, the selected page on the
/// brighter glass in the text colour, the rest in the quiet text colour; past seven pages
/// the middle folds into an ellipsis round the selected one (past five
/// where seven touch targets do not fit the width, as on a phone). Each
/// number is a button that says its page and whether it is selected; the
/// arrows say previous and next and go inert at the ends. Each stands in
/// its touch target, the targets edge to edge.
///
/// ```dart
/// FrostedPagination(pageCount: 12, selectedIndex: page, onChanged: (p) => setState(() => page = p))
/// ```
class FrostedPagination extends StatelessWidget {
  /// [pageCount] pages, [selectedIndex] (from 0) selected.
  const FrostedPagination({
    required this.pageCount,
    required this.selectedIndex,
    this.onChanged,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(pageCount > 0),
       assert(
         selectedIndex >= 0 && selectedIndex < pageCount,
         'The page shown is one of the pages.',
       );

  /// How many pages.
  final int pageCount;

  /// The selected page, from 0.
  final int selectedIndex;

  /// Called with the page pressed; null makes it inert.
  final ValueChanged<int>? onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// The pages shown in [width] at [target] apiece: every one when up to
  /// seven fit (four or fewer always show), else the ends and the selected
  /// page's neighbours in seven places or, where seven do not fit, five,
  /// null for a fold.
  List<int?> _shown(double width, double target) {
    bool fits(double w) => !width.isFinite || w <= width;
    if (pageCount <= 4 || (pageCount <= 7 && fits((pageCount + 2) * target))) {
      return [for (var i = 0; i < pageCount; i++) i];
    }
    // The widest a fold of [slots] stands: slots - 1 pages, a fold and
    // both arrows.
    final slots = fits(8 * target + _fold) ? 7 : 5;
    final s = selectedIndex;
    final last = pageCount - 1;
    final run = slots - 2;
    if (s < run - 1) return [for (var i = 0; i < run; i++) i, null, last];
    if (s > last - run + 1) {
      return [0, null, for (var i = last - run + 1; i <= last; i++) i];
    }
    final k = (slots - 5) ~/ 2;
    return [0, null, for (var i = s - k; i <= s + k; i++) i, null, last];
  }

  // A fold's width.
  static const double _fold = 27;

  /// This part's style, over the theme's `components.pagination`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.pagination],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => FrostedDim(
    off: onChanged == null,
    child: LayoutBuilder(
      builder: (context, box) => _pages(context, box.maxWidth),
    ),
  );

  Widget _pages(BuildContext context, double width) {
    final t = FrostedTheme.pageOf(context);
    final words = FrostedLocalizations.of(context);
    final target = FrostedBreakpoints.hitTargetOf(context);
    const d = 36.0;
    void go(int i) => onChanged?.call(i.clamp(0, pageCount - 1));
    // An arrow keeps its target's room when it goes inert at an end, its
    // face on [side], so the pages never shift as the selection moves.
    Widget arrow(
      RawGlyph icon,
      String name,
      bool live,
      int to,
      AlignmentDirectional side,
    ) => SizedBox.square(
      dimension: target,
      child: Align(
        alignment: side,
        child: FrostedTargetSide(
          alignment: side,
          child: FrostedPressable(
            onPressed: live && onChanged != null ? () => go(to) : null,
            semanticLabel: name,
            radius: d / 2,
            child: SizedBox.square(
              dimension: d,
              child: FrostedDim(
                off: !(live || onChanged == null),
                child: FrostedGlyph(
                  icon,
                  size: 18,
                  color: t.colorScheme.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      // The targets stand edge to edge: a tap between two faces goes to
      // the nearer.
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // A pair of chevrons: [FrostedGlyphs.back] is an arrow, and
          // stood an arrow at one end against a chevron at the other.
          // The arrows keep to the row's ends, their targets growing inward.
          arrow(
            RawGlyph.chevronStart,
            words.previous,
            selectedIndex > 0,
            selectedIndex - 1,
            AlignmentDirectional.centerStart,
          ),
          for (final page in _shown(width, target))
            if (page == null)
              ExcludeSemantics(
                child: SizedBox(
                  width: _fold,
                  child: Text(
                    '…',
                    textAlign: TextAlign.center,
                    style: t.textTheme.titleMedium.c(
                      t.colorScheme.textTertiary,
                    ),
                  ),
                ),
              )
            else
              FrostedPressable(
                onPressed: onChanged == null ? null : () => go(page),
                semanticLabel: words.page(page + 1, pageCount),
                selected: page == selectedIndex,
                radius: d / 2,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: d, minHeight: d),
                  child: FrostedGlass(
                    material: FrostedMaterial.paint,
                    radius: BorderRadius.circular(d / 2),
                    color: page == selectedIndex
                        ? frostedWash(context, t.glass.fillHigh)
                        : null,
                    edge: page == selectedIndex ? t.glass.edge : null,
                    sheen: page == selectedIndex ? t.glass.rim : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: FrostedSpacing.s8,
                    ),
                    // As tall as the 36 face in a box of any height.
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      // In the ink of where the figure stands: the chosen
                      // plate's, or the page's (FrostedPageForeground).
                      child: Builder(
                        builder: (context) {
                          final t = FrostedTheme.pageOf(context);
                          return Text(
                            '${page + 1}',
                            style: page == selectedIndex
                                ? t.textTheme.labelLarge.tabular.semibold.c(
                                    t.colorScheme.textPrimary,
                                  )
                                : t.textTheme.labelLarge.tabular.c(
                                    t.colorScheme.textSecondary,
                                  ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
          arrow(
            RawGlyph.chevronEnd,
            words.next,
            selectedIndex < pageCount - 1,
            selectedIndex + 1,
            AlignmentDirectional.centerEnd,
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// Where a flow of steps stands: [count] segments of the glass tube across
/// the width, those up to [currentStep] filled with the signature band,
/// over the step's [name] and its place ("Step 2 of 4", or [phase] in its
/// stead). Display only; read aloud as the step's place and its name.
///
/// ```dart
/// FrostedStepProgress(count: 4, currentStep: 1, name: Text('Your details'))
/// ```
class FrostedStepProgress extends StatelessWidget {
  /// Step [currentStep] (from 0) of [count], named [name].
  const FrostedStepProgress({
    required this.count,
    required this.currentStep,
    required this.name,
    this.phase,
    this.style,
    super.key,
  }) : assert(count > 0 && currentStep >= 0 && currentStep < count);

  /// How many steps.
  final int count;

  /// The step it stands at, from 0.
  final int currentStep;

  /// The step's name.
  final Widget name;

  /// Words in place of "Step 2 of 4" ("Almost done").
  final Widget? phase;

  /// This part's style, over the theme's `components.stepProgress`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.stepProgress],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final motion = FrostedMotion.of(context);
    final place =
        phase ??
        Text(FrostedLocalizations.of(context).step(currentStep + 1, count));
    const h = 6.0;
    const end = Radius.circular(h / 2);
    return Semantics(
      container: true,
      label:
          '${frostedPlainText(place) ?? ''}, ${frostedPlainText(name) ?? ''}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: FrostedSpacing.s8,
        children: [
          Row(
            spacing: FrostedSpacing.s4,
            children: [
              for (var i = 0; i < count; i++)
                Expanded(
                  child: SizedBox(
                    height: h,
                    child: FrostedGlass(
                      material: FrostedMaterial.paint,
                      radius: const BorderRadius.all(end),
                      color: t.glass.track,
                      ring: t.glass.trackEdge,
                      clipChild: true,
                      child: AnimatedOpacity(
                        opacity: i <= currentStep ? 1 : 0,
                        duration: motion.base,
                        curve: motion.curve,
                        child: FrostedGlass(
                          material: FrostedMaterial.paint,
                          radius: const BorderRadius.all(end),
                          gradients: [t.hues.iris.band],
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Text.rich(
            TextSpan(
              children: [
                frostedSpan(
                  place,
                  t.textTheme.labelMedium.c(t.colorScheme.textSecondary),
                ),
                const TextSpan(text: '  '),
                frostedSpan(name, t.textTheme.titleMedium.semibold),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('currentStep', currentStep))
      ..add(DiagnosticsProperty<Widget>('name', name))
      ..add(DiagnosticsProperty<Widget>('phase', phase, defaultValue: null));
  }
}

/// Which of a few pages is shown: [pageCount] dots, the selected one a short
/// capsule in the text colour, the rest small rounds of the text colour at
/// half strength, 3:1 at least on the page and on a surface. With
/// [onChanged] each dot takes a press (in a target of the base, 40) and
/// the arrow keys move along them; read aloud as [semanticLabel] and the page's
/// place. Given a [position], the capsule moves with the pages as they
/// slide.
///
/// ```dart
/// FrostedPageDots(pageCount: 4, selectedIndex: page, semanticLabel: 'Welcome', onChanged: (i) => controller.animateToPage(i, duration: d, curve: c))
/// ```
class FrostedPageDots extends StatelessWidget {
  /// [pageCount] dots, [selectedIndex] (from 0) lit.
  const FrostedPageDots({
    required this.pageCount,
    required this.selectedIndex,
    required this.semanticLabel,
    this.onChanged,
    this.position,
    this.style,
    super.key,
  }) : assert(pageCount > 0, 'Page dots stand for at least one page.'),
       assert(
         selectedIndex >= 0 && selectedIndex < pageCount,
         'The page shown is one of the pages.',
       );

  /// How many pages.
  final int pageCount;

  /// The page shown, from 0.
  final int selectedIndex;

  /// What a screen reader calls the pages.
  final String semanticLabel;

  /// Called with the dot pressed; null makes the dots display only.
  final ValueChanged<int>? onChanged;

  /// Where the pages are, in pages, frame by frame (1.5 is half way from the
  /// second to the third; past the last it runs on towards the first, as a
  /// looping carousel's does). Given, the capsule grows from one dot into
  /// the next as the pages slide, rather than easing after a page lands;
  /// null follows [selectedIndex].
  final ValueListenable<double>? position;

  /// This part's style, over the theme's `components.pageDots`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.pageDots],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final at = position;
    if (at == null) return _dots(context, null);
    return ValueListenableBuilder<double>(
      valueListenable: at,
      builder: (context, where, _) => _dots(context, where),
    );
  }

  // How near the pages at [where] stand to dot [i], 1 on it, 0 a page away
  // (the last and the first are neighbours).
  double _nearOf(double where, int i) {
    final d = (where - i).abs() % pageCount;
    return (1 - (d < pageCount - d ? d : pageCount - d)).clamp(0.0, 1.0);
  }

  Widget _dots(BuildContext context, double? where) {
    final t = FrostedTheme.pageOf(context);
    final motion = FrostedMotion.of(context);
    final words = FrostedLocalizations.of(context);
    // A dot answers a pointer itself: it swells and takes the quiet ink,
    // and sinks back under a press in the text colour (the page's capsule
    // dims there), no plate behind it.
    Widget dot(int i, [Set<WidgetState> states = const {}]) {
      final pressed = states.contains(WidgetState.pressed);
      final swell = states.contains(WidgetState.hovered) && !pressed
          ? 2.0
          : 0.0;
      final off = pressed
          ? t.colorScheme.textPrimary
          : frostedPointed(states)
          ? t.colorScheme.textSecondary
          // Half the text colour: a dot to find, 3:1 on the page and a
          // surface, quieter than the capsule.
          : t.colorScheme.textPrimary.withValues(
              alpha: t.colorScheme.textPrimary.a * .5,
            );
      final lit = pressed
          ? t.colorScheme.textSecondary
          : t.colorScheme.textPrimary;
      if (where != null) {
        final near = _nearOf(where, i);
        // The pages move it frame by frame, so nothing here eases: an
        // easing dot would trail the slide.
        return SizedBox(
          width: 6 + 12 * near + swell,
          height: 6 + swell,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: FrostedCorners.full,
              color: Color.lerp(off, lit, near),
            ),
          ),
        );
      }
      final on = i == selectedIndex;
      return AnimatedContainer(
        duration: motion.base,
        curve: motion.curve,
        width: (on ? 18 : 6) + swell,
        height: 6 + swell,
        decoration: ShapeDecoration(
          shape: FrostedCorners.full,
          color: on ? lit : off,
        ),
      );
    }

    final live = onChanged;
    if (live == null) {
      return Semantics(
        label: semanticLabel,
        value: words.page(selectedIndex + 1, pageCount),
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: FrostedSpacing.s6,
          children: [for (var i = 0; i < pageCount; i++) dot(i)],
        ),
      );
    }
    final target = FrostedBreakpoints.hitTargetOf(context);
    // The gap round a 6 dot: a share of the reach, or the platform's floor
    // for a finger or a pointer where that is wider.
    final gap = math.max(
      target * .6 - 6,
      RawTapTargets.of(context).sizeOn().width - 6,
    );
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < pageCount; i++)
            FrostedOwnPointer(
              child: FrostedPressable(
                onPressed: () => live(i),
                semanticLabel: words.page(i + 1, pageCount),
                selected: i == selectedIndex,
                radius: 3,
                // Each slot is its dot's width and one gap, so the gaps
                // either side of the current page's longer dot are the
                // others', and the row is centred on its dots. The slot
                // follows the dot as it grows, frame by frame where the
                // pages move it.
                builder: (context, states, _) => where != null
                    ? SizedBox(
                        width: 6 + 12 * _nearOf(where, i) + gap,
                        height: target,
                        child: Center(child: dot(i, states)),
                      )
                    : AnimatedContainer(
                        duration: motion.base,
                        curve: motion.curve,
                        width: (i == selectedIndex ? 18 : 6) + gap,
                        height: target,
                        alignment: Alignment.center,
                        child: dot(i, states),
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
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<ValueListenable<double>>(
          'position',
          position,
          defaultValue: null,
        ),
      );
  }
}
