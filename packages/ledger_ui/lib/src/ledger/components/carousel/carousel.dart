/// Slides turned one at a time under a ledger's page marks, on ui_core's
/// carousel.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/corners.dart';
import '../../theme.dart';
import '../icon-button/icon_button.dart';
import '../pressable/pressable.dart';
import '../page-dots/page_dots.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// Slides turned one at a time (this month's highlights, a goal's
/// milestones): each slide in the slip's small corners, [height] tall at
/// the standard text size and growing with the reader's, a
/// swipe, the arrow keys or the ringed arrows at its foot turning it in
/// Ledger's one motion, and the page dots between the arrows saying where it
/// stands (each a press to that slide). [viewportFraction] under 1 shows a
/// sliver of its neighbours. A screen reader hears it as [semanticLabel]
/// and each slide as its place of the count.
///
/// ```dart
/// LedgerCarousel(semanticLabel: 'Highlights', itemCount: 3, itemBuilder: (context, i) => Text('Slide $i'))
/// ```
class LedgerCarousel extends StatelessWidget {
  /// [itemCount] slides [itemBuilder] builds.
  const LedgerCarousel({
    required this.itemCount,
    required this.itemBuilder,
    required this.semanticLabel,
    this.height = 180,
    this.viewportFraction = 1,
    this.controller,
    this.onPageChanged,
    this.style,
    super.key,
  }) : assert(itemCount >= 0),
       assert(height > 0),
       assert(viewportFraction > 0 && viewportFraction <= 1);

  /// How many slides.
  final int itemCount;

  /// Builds slide `index`.
  final IndexedWidgetBuilder itemBuilder;

  /// What a screen reader calls it.
  final String semanticLabel;

  /// The slides' height.
  final double height;

  /// Each slide's share of the width.
  final double viewportFraction;

  /// Drives the carousel from outside, as a [PageController] drives a
  /// [PageView]: an app's own pager turns it ([RawCarouselController.nextPage],
  /// [RawCarouselController.animateToPage]) and reads the slide in view from
  /// [RawCarouselController.page], which a swipe moves too. The carousel starts
  /// on the controller's page. The caller disposes it, as a [PageController].
  /// ui_core's [RawCarouselController] shows a carousel with a pager of an
  /// app's own.
  ///
  /// ```dart
  /// LedgerCarousel(
  ///   controller: pager,
  ///   semanticLabel: 'Photos',
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called as the slide shown changes.
  final ValueChanged<int>? onPageChanged;

  /// Its look, over `components.carousel`.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `iconSize`, `depth`
  /// and `shadows`.
  final LedgerStyle? style;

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
      ..add(
        ObjectFlagProperty<IndexedWidgetBuilder>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('height', height))
      ..add(DoubleProperty('viewportFraction', viewportFraction))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.carousel], const {});
    final corners = ledgerRadius(t, so, RawCorner.small);
    final arrows = so.iconSize == null
        ? null
        : LedgerStyle(iconSize: WidgetStatePropertyAll(so.iconSize));
    return RawCarousel(
      itemCount: itemCount,
      semanticLabel: semanticLabel,
      viewportFraction: viewportFraction,
      onPageChanged: onPageChanged,
      controller: controller,
      motion: RawMotion.timed(
        duration: LedgerMotion.of(context).baseDuration,
        curve: Curves.easeInOutCubic,
      ),
      itemBuilder: (context, i) => Padding(
        padding:
            so.padding(Directionality.of(context)) ??
            EdgeInsets.symmetric(
              horizontal: viewportFraction < 1 ? LedgerSpacing.s4 : 0,
            ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: so.backgroundColor,
            borderRadius: corners,
            boxShadow: so.lift(null),
          ),
          child: ClipRRect(
            borderRadius: corners,
            child: itemBuilder(context, i),
          ),
        ),
      ),
      layoutBuilder: (context, viewport, controls) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: LedgerSpacing.s12,
        children: [
          // The keyboard's focus: the double rule beneath the slide, as under
          // every other part. No frame.
          LedgerFocusRing(
            borderRadius: BorderRadius.zero,
            color: so.sideColor ?? t.textPrimary,
            shown: controls.focused,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: corners,
                border: so.side == null
                    ? null
                    : Border.fromBorderSide(so.side!),
              ),
              child: ConstrainedBox(
                constraints: so.sized(
                  BoxConstraints.tightFor(
                    height: MediaQuery.textScalerOf(context).scale(height),
                  ),
                ),
                child: viewport,
              ),
            ),
          ),
          Row(
            children: [
              LedgerIconButton.outlined(
                // The button turns a left or right chevron in a right-to-left
                // page: back points to the reading start, on to the end.
                const LedgerRoleGlyph(
                  RawGlyph.chevronStart,
                  LucideIcons.chevronLeft,
                ),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .previousPageTooltip,
                size: LedgerIconButtonSize.small,
                tapAlignment: AlignmentDirectional.centerStart,
                onPressed: controls.previous,
                style: arrows,
              ),
              Expanded(
                child: Center(
                  child: LedgerPageDots(
                    pageCount: controls.count,
                    page: controls.page,
                    onChanged: controls.goToPage,
                  ),
                ),
              ),
              LedgerIconButton.outlined(
                const LedgerRoleGlyph(
                  RawGlyph.chevronEnd,
                  LucideIcons.chevronRight,
                ),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .nextPageTooltip,
                size: LedgerIconButtonSize.small,
                tapAlignment: AlignmentDirectional.centerEnd,
                onPressed: controls.next,
                style: arrows,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
