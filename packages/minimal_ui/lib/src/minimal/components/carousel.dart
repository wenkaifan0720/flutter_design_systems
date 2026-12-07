/// Slides turned one at a time, with arrows, dots and play, painted on
/// ui_core's carousel.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../glyphs.dart';
import '../component_themes.dart';
import '../helpers/edge_fade.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'pagination.dart';

/// Slides one at a time, a swipe or a press apart: a product's pictures, an
/// onboarding's cards, featured items. Each slide stands on the card's
/// outline (`shapes.medium`, clipped); under them, two small outlined
/// arrows, Minimal's page dots between them on the slides' middle, and a
/// pause button beside the next arrow when it plays on its own. Under 1,
/// [viewportFraction] shows the neighbours' edges: the frame cuts them
/// square, and they fade at the cut, as every sideways cut does.
///
/// The slides are one tab stop the arrows turn (a focus ring round them
/// while the keyboard is there); a screen reader hears "Slide 2 of 5". With
/// [autoplay] it turns every so long, pausing under a pointer or the
/// keyboard, and never on its own under Reduce Motion. The behaviour is
/// ui_core's ([RawCarousel]); Minimal paints it.
///
/// ```dart
/// MinimalCarouselView(height: 220, children: [for (final photo in photos) MinimalMedia.photo(photo)])
/// ```
class MinimalCarouselView extends StatelessWidget {
  /// A carousel of [children].
  const MinimalCarouselView({
    super.key,
    required this.children,
    this.height,
    this.viewportFraction = 1,
    this.loop = false,
    this.autoplay,
    this.initialPage = 0,
    this.controller,
    this.onPageChanged,
    this.semanticLabel,
    this.showControls = true,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The carousel's keyboard stop (the arrow keys turn the slides).
  final FocusNode? focusNode;

  /// Whether it takes focus when it first shows.
  final bool autofocus;

  /// The slides, in order.
  final List<Widget> children;

  /// The slides' height; null takes the style's size, else 200.
  final double? height;

  /// Each slide's share of the width.
  final double viewportFraction;

  /// Whether the last slide turns on to the first, and back.
  final bool loop;

  /// How long each slide shows while it plays; null: it does not play.
  final Duration? autoplay;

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
  /// MinimalCarouselView(
  ///   controller: pager,
  ///   children: const [Text('One'), Text('Two'), Text('Three')],
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called when the slide shown changes.
  final ValueChanged<int>? onPageChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Whether the arrows, dots and pause stand under the slides.
  final bool showControls;

  /// The slides' frame, over `components.carousel` (`focused` while the
  /// keyboard is on the slides): `shape`, `borderRadius` and `corners` its
  /// outline, `side` (or `edge`) a border over the slides, `fill` the background
  /// under them, `shadows` and `depth` a lift, `overlay` its focus overlay,
  /// `minimumSize`, `maximumSize` and `fixedSize` its height (under
  /// [height]), and `padding` each slide's inset (the gap between peeking
  /// slides). The arrows and the dots are a `MinimalIconButton`'s and
  /// `MinimalPageDots`' and take their themes; the frame carries no words,
  /// glyph or press of its own: `foreground`, `textStyle`, `iconColor`,
  /// `iconSize` and `tapTargetSize` do not apply.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    final so = RawStyleOf([style, t.components.carousel], const {});
    final shape = so.outlineOr(t, RawCorner.medium, t.shapes.medium);
    final slides = height ?? so.boxSize(const Size(0, 200)).height;
    final ground = so.backgroundColor;
    final lift = so.lift(t, null);
    final rim = so.borderSide(null, t.hairline);
    return RawCarousel(
      itemCount: children.length,
      initialPage: initialPage,
      viewportFraction: viewportFraction,
      loop: loop,
      autoplayInterval: autoplay,
      onPageChanged: onPageChanged,
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel ?? words.carousel,
      slideLabel: words.slideOf,
      motion: context.minimalStill
          ? RawMotion.none
          : RawTimedMotion(
              duration: MinimalMotion.of(context).slow,
              curve: Curves.easeInOutCubic,
            ),
      itemBuilder: (context, i) => Padding(
        padding:
            so.paddingIn(context) ??
            EdgeInsets.symmetric(
              horizontal: viewportFraction < 1 ? MinimalSpacing.s4 : 0,
            ),
        child: minimalClip(shape, child: children[i]),
      ),
      layoutBuilder: (context, viewport, c) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: slides,
            decoration: ground == null && lift == null
                ? null
                : minimalFrame(shape, fill: ground, shadows: lift),
            foregroundDecoration: _wash(t, shape, c.focused, context),
            // The frame holds the shape, not only each slide: mid-swipe the
            // viewport's edge cuts the moving slide, and that cut keeps the
            // corners a slide at rest has. Peeking, the frame is no slide's:
            // it cuts the neighbours square and fades them at the cut (a
            // rounded cut ended their rims before their words).
            child: _rimmed(
              shape,
              rim,
              viewportFraction < 1
                  ? ClipRect(child: MinimalEdgeFade(child: viewport))
                  : minimalClip(shape, child: viewport),
            ),
          ),
          if (showControls && c.count > 1) ...[
            const SizedBox.square(dimension: MinimalSpacing.s8),
            // The dots stand between two equal sides, so they are centred on
            // the slides whatever controls stand at either end: a carousel
            // that plays lines its dots up with one that does not.
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: MinimalIconButton(
                      const MinimalGlyph(RawGlyph.chevronStart),
                      semanticLabel: words.previousSlide,
                      variant: MinimalIconButtonVariant.outline,
                      size: MinimalButtonSize.small,
                      onPressed: c.previous,
                    ),
                  ),
                ),
                // The long dot travels with the slides, mid-swipe too.
                ValueListenableBuilder<double>(
                  valueListenable: c.position,
                  builder: (context, at, _) => MinimalPageDots(
                    pageCount: c.count,
                    page: c.page,
                    position: at,
                    onPageChanged: c.goToPage,
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (c.togglePlay != null) ...[
                          MinimalIconButton(
                            Icon(
                              c.playing ? LucideIcons.pause : LucideIcons.play,
                            ),
                            semanticLabel: c.playing ? words.pause : words.play,
                            // One row of controls, one register: the
                            // arrows'.
                            variant: MinimalIconButtonVariant.outline,
                            size: MinimalButtonSize.small,
                            onPressed: c.togglePlay,
                          ),
                          const SizedBox.square(dimension: MinimalSpacing.s8),
                        ],
                        MinimalIconButton(
                          const MinimalGlyph(RawGlyph.chevronEnd),
                          semanticLabel: words.nextSlide,
                          variant: MinimalIconButtonVariant.outline,
                          size: MinimalButtonSize.small,
                          onPressed: c.next,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // The focus wash: the style's overlay for the state, else the look's
  // state layer.
  Decoration? _wash(
    MinimalThemeData t,
    OutlinedBorder shape,
    bool focused,
    BuildContext context,
  ) {
    final states = {if (focused) WidgetState.focused};
    final wash = RawStyleOf([
      style,
      t.components.carousel,
    ], states).resolvedOverlayColor;
    if (wash != null) return minimalFrame(shape, fill: wash);
    return minimalStateLayer(
      t,
      shape,
      states,
      gapColor: minimalBackgroundColor(context),
    );
  }

  // A rim over the slides, so a photograph and the frame share one edge.
  static Widget _rimmed(OutlinedBorder shape, BorderSide rim, Widget child) {
    if (rim == BorderSide.none) return child;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: minimalFrame(shape, side: rim),
      child: child,
    );
  }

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
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(
        DoubleProperty('viewportFraction', viewportFraction, defaultValue: 1),
      )
      ..add(FlagProperty('loop', value: loop, ifTrue: 'loop'))
      ..add(
        DiagnosticsProperty<Duration>('autoplay', autoplay, defaultValue: null),
      )
      ..add(IntProperty('initialPage', initialPage, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'showControls',
          value: showControls,
          ifFalse: 'showControls: false',
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
