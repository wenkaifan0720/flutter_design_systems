import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../parts/words.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../page-dots/page_dots.dart';

/// Slides a reader turns through, one at a time: [itemCount] of them that
/// [itemBuilder] builds, [height] tall in a frame with a card's corners;
/// under them the page marks with "2 of 5", then "Previous" and "Next" as
/// worded buttons. It never turns on its own. A swipe turns it too, and
/// so do the arrow keys while the keyboard is on the slides (the frame
/// then stands in the yellow ring). A screen reader hears "Slide 2 of 5"
/// as each lands. ui_core's [RawCarousel], Civic's painting.
///
/// What a slide says must be on the page another way too (a list, a
/// link): a reader may never turn to it.
///
/// Reads [CivicStyle]'s fill (the frame's background) and corners (or shape):
/// its `style:`, then
/// [CivicThemeData.carouselStyle]; the buttons and marks are the look's.
///
/// ```dart
/// CivicCarousel(
///   semanticLabel: 'Photos of Zone B',
///   itemCount: 3,
///   itemBuilder: (context, index) => Center(child: Text('Photo $index')),
/// )
/// ```
class CivicCarousel extends StatelessWidget {
  /// [itemCount] slides.
  const CivicCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.semanticLabel,
    this.height = 240,
    this.viewportFraction = 1,
    this.initialPage = 0,
    this.controller,
    this.onPageChanged,
    this.previousLabel,
    this.nextLabel,
    this.style,
  });

  /// How many slides there are.
  final int itemCount;

  /// Builds slide `index`.
  final IndexedWidgetBuilder itemBuilder;

  /// What a screen reader calls the slides: "Photos of Zone B".
  final String semanticLabel;

  /// The slides' height.
  final double height;

  /// Each slide's share of the view (under 1 shows the neighbours).
  final double viewportFraction;

  /// The slide it starts on.
  final int initialPage;

  /// Drives the carousel from outside, as a [PageController] drives a
  /// [PageView]: an app's own pager turns it ([RawCarouselController.nextPage],
  /// [RawCarouselController.animateToPage]) and reads the slide in view from
  /// [RawCarouselController.page], which a swipe moves too. The carousel starts
  /// on the controller's page, so leave [initialPage] at 0 with one. The caller
  /// disposes it, as a [PageController]. ui_core's [RawCarouselController]
  /// shows a carousel with a pager of an app's own.
  ///
  /// ```dart
  /// CivicCarousel(
  ///   controller: pager,
  ///   semanticLabel: 'Photos',
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the slide shown as it changes.
  final ValueChanged<int>? onPageChanged;

  /// The button that turns back.
  ///
  /// Null says "Previous" in English, ui_core's `previousPageTooltip` in another language.
  final String? previousLabel;

  /// The button that turns on.
  ///
  /// Null says "Next" in English, ui_core's `nextPageTooltip` in another language.
  final String? nextLabel;

  /// Overrides for this carousel's look.
  ///
  /// `textStyle` doesn't apply: its only words are the Previous and Next
  /// buttons', in the secondary button's style.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.carouselStyle], const {});
    final shape = civicShape(t, so, RawCorner.medium);
    // The slides' height: [height], or an app's size.
    final tall = civicAsksSize(so)
        ? civicAskedSize(so, Size(0, height)).height
        : height;
    return civicWidthOf(
      so,
      RawCarousel(
        itemCount: itemCount,
        itemBuilder: itemBuilder,
        initialPage: initialPage,
        viewportFraction: viewportFraction,
        onPageChanged: onPageChanged,
        controller: controller,
        semanticLabel: semanticLabel,
        motion: const RawMotion.timed(
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
        ),
        layoutBuilder: (context, viewport, controls) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: CivicSpacing.s12,
          children: [
            CivicSpringValue(
              value: controls.focused ? 1 : 0,
              role: CivicMotionRole.focus,
              effects: true,
              child: SizedBox(
                height: tall,
                child: _stroked(
                  so.side,
                  shape,
                  ClipPath.shape(
                    shape: shape,
                    child: ColoredBox(
                      color: so.backgroundColor ?? t.surface,
                      child: viewport,
                    ),
                  ),
                ),
              ),
              builder: (context, focus, slides) => DecoratedBox(
                // The keyboard on the slides: the well's focus, the yellow
                // ring outside an ink edge, over the slides and never across
                // them.
                position: DecorationPosition.foreground,
                decoration: ShapeDecoration(
                  shape: shape.copyWith(
                    side: BorderSide(
                      color: t.focus.withValues(alpha: focus),
                      width: CivicMetrics.focusRing,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    ),
                  ),
                ),
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: ShapeDecoration(
                    shape: shape.copyWith(
                      side: BorderSide(
                        color: t.onFocus.withValues(alpha: focus),
                        width: CivicMetrics.edge,
                      ),
                    ),
                  ),
                  child: slides,
                ),
              ),
            ),
            Center(
              child: CivicPageDots(
                pageCount: controls.count,
                selectedIndex: controls.page,
                onPageChanged: controls.goToPage,
              ),
            ),
            // Previous at the start and Next at the end; one over the other
            // when the words are too large for one line.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: CivicSpacing.s8,
              runSpacing: CivicSpacing.s8,
              children: [
                CivicButton.secondary(
                  expand: false,
                  onPressed: controls.previous,
                  child: Text(
                    previousLabel ??
                        civicLocalizedText(
                          context,
                          'Previous',
                          RawWidgetsLocalizations.of(context)
                              .previousPageTooltip,
                        ),
                  ),
                ),
                CivicButton.secondary(
                  expand: false,
                  onPressed: controls.next,
                  child: Text(
                    nextLabel ??
                        civicLocalizedText(
                          context,
                          'Next',
                          RawWidgetsLocalizations.of(context).nextPageTooltip,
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

  // [slides] with [side] stroked round their [shape]; as they are with none.
  static Widget _stroked(
    BorderSide? side,
    OutlinedBorder shape,
    Widget slides,
  ) => side == null
      ? slides
      : DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(shape: shape.copyWith(side: side)),
          child: slides,
        );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RawCarouselController>(
        'controller',
        controller,
        defaultValue: null,
      ),
    );
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('height', height, defaultValue: 240))
      ..add(
        DoubleProperty('viewportFraction', viewportFraction, defaultValue: 1),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
