import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../glyphs.dart';
import '../../localizations.dart';
import '../../parts/face.dart';
import '../../parts/own_pointer.dart';
import '../../parts/panel.dart';
import '../../theme.dart';
import '../icon-button/round_button.dart';
import '../move/move.dart';
import '../pressable/pressable.dart';
import '../progress/progress.dart';
import '../../parts/styled.dart';

// ---------------------------------------------------------------------------
// Scroll area
// ---------------------------------------------------------------------------

/// A scrolling region with the look's own scrollbar (shadcn's ScrollArea,
/// Material's Scrollbar): a slim rounded bar in the quiet text colour at the
/// [child]'s edge that shows while it scrolls or a pointer is near and
/// fades after, widening under the pointer to be dragged; a press on the
/// track pages. The area is a Tab stop of its own when [focusable], ringed
/// while the keyboard holds it, and the arrows, Page Up and Down, Home and
/// End scroll it. [child] is a scroll view on [controller]. ui_core's
/// [RawScrollArea] is the behaviour.
///
/// ```dart
/// FrostedScrollArea(controller: scroll, child: ListView(controller: scroll, children: rows))
/// ```
class FrostedScrollArea extends StatelessWidget {
  /// [child]'s scrolling, with a scrollbar.
  const FrostedScrollArea({
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.alwaysShown = false,
    this.focusable = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The controller [child] scrolls on.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// Whether the bar stays shown (else it fades when idle).
  final bool alwaysShown;

  /// Whether the area takes the keyboard's focus.
  final bool focusable;

  /// What a screen reader calls the area.
  final String? semanticLabel;

  /// This part's style, over the theme's `components.scrollArea`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.scrollArea],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final motion = FrostedMotion.of(context);
    return RawScrollArea(
      controller: controller,
      axis: axis,
      focusable: focusable,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      visibility: alwaysShown
          ? RawScrollbarVisibility.always
          : RawScrollbarVisibility.auto,
      frameBuilder: (context, states, area) => FrostedFocusRing(
        shown: states.contains(WidgetState.focused),
        radius: 8,
        child: area,
      ),
      trackBuilder: (context, thumb) => AnimatedOpacity(
        opacity:
            thumb.states.contains(WidgetState.hovered) ||
                thumb.states.contains(WidgetState.pressed)
            ? 1
            : 0,
        duration: motion.fast,
        child: Padding(
          padding: const EdgeInsets.all(FrostedSpacing.s2),
          child: FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(4),
            color: t.glass.tint,
          ),
        ),
      ),
      thumbBuilder: (context, thumb) {
        final held =
            thumb.states.contains(WidgetState.hovered) ||
            thumb.states.contains(WidgetState.pressed);
        final wide = held ? 8.0 : 5.0;
        final vertical = thumb.axis == Axis.vertical;
        return AnimatedOpacity(
          opacity: thumb.visible || held ? 1 : 0,
          duration: motion.base,
          child: Center(
            child: AnimatedContainer(
              duration: motion.fast,
              width: vertical ? wide : null,
              height: vertical ? null : wide,
              decoration: BoxDecoration(
                color: t.colorScheme.textTertiary.withValues(
                  alpha: thumb.states.contains(WidgetState.pressed)
                      ? .7
                      : held
                      ? .55
                      : .38,
                ),
                borderRadius: BorderRadius.circular(wide / 2),
              ),
            ),
          ),
        );
      },
      // The area draws its own bar: the one the app's scroll behaviour
      // would add on a desktop stays off, so one bar shows.
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: child,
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
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<ScrollController>('controller', controller))
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.vertical))
      ..add(
        FlagProperty('alwaysShown', value: alwaysShown, ifTrue: 'alwaysShown'),
      )
      ..add(
        FlagProperty(
          'focusable',
          value: focusable,
          ifFalse: 'focusable: false',
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Resizable
// ---------------------------------------------------------------------------

/// Two panes and the hairline between them, dragged to share the space
/// (shadcn's Resizable): the hairline lights in the accent with its grip
/// under the pointer or while dragged; the arrows move it from the
/// keyboard and Return folds the first pane away and back. [minFirst] and
/// [minSecond] keep each pane at least that wide (tall, with
/// [Axis.vertical]). ui_core's [RawSplitView] is the behaviour.
///
/// ```dart
/// FrostedResizable(first: list, second: detail, initialFraction: .35, minFirst: 240)
/// ```
class FrostedResizable extends StatelessWidget {
  /// [first] and [second] side by side, the divider at [initialFraction].
  const FrostedResizable({
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = .5,
    this.onChanged,
    this.minFirst = 0,
    this.minSecond = 0,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(
         initialFraction >= 0 && initialFraction <= 1,
         'The first pane\'s share is a fraction.',
       ),
       assert(
         fraction == null || (fraction >= 0 && fraction <= 1),
         'The first pane\'s share is a fraction.',
       ),
       assert(
         minFirst >= 0 && minSecond >= 0,
         'A pane\'s least extent is not negative.',
       );

  /// The node that holds the divider's keyboard focus; null keeps one of its
  /// own.
  final FocusNode? focusNode;

  /// Whether the divider takes keyboard focus when first shown.
  final bool autofocus;

  /// The pane before the divider.
  final Widget first;

  /// The pane after it.
  final Widget second;

  /// Side by side ([Axis.horizontal]) or one over the other.
  final Axis axis;

  /// The first pane's share, when the page owns it.
  final double? fraction;

  /// The first pane's share to start with.
  final double initialFraction;

  /// Called with the first pane's share as it moves.
  final ValueChanged<double>? onChanged;

  /// The first pane's least extent.
  final double minFirst;

  /// The second pane's least extent.
  final double minSecond;

  /// This part's style, over the theme's `components.scrollArea`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.scrollArea],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      fraction: fraction,
      initialFraction: initialFraction,
      onChanged: onChanged,
      minFirst: minFirst,
      minSecond: minSecond,
      hitExtent: 16,
      focusNode: focusNode,
      autofocus: autofocus,
      // The handle's name: RawWidgetsLocalizations.splitViewHandleLabel.
      dividerBuilder: (context, states, axis) {
        final lit =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.dragged) ||
            states.contains(WidgetState.focused);
        final across = axis == Axis.horizontal;
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: lit ? t.colorScheme.accent : t.colorScheme.border,
              ),
            ),
            if (lit)
              OverflowBox(
                maxWidth: across ? 14 : 28,
                maxHeight: across ? 28 : 14,
                child: FrostedGlass(
                  material: FrostedMaterial.paint,
                  radius: BorderRadius.circular(7),
                  color: t.glass.plane,
                  ring: t.colorScheme.accent,
                  child: Icon(
                    across ? FrostedGlyphs.grip : FrostedGlyphs.gripHorizontal,
                    size: 12,
                    color: t.colorScheme.accent,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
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
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(DoubleProperty('fraction', fraction, defaultValue: null))
      ..add(
        DoubleProperty('initialFraction', initialFraction, defaultValue: .5),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('minFirst', minFirst, defaultValue: 0))
      ..add(DoubleProperty('minSecond', minSecond, defaultValue: 0));
  }
}

// ---------------------------------------------------------------------------
// Carousel
// ---------------------------------------------------------------------------

/// Slides that turn one at a time (Material's CarouselView, shadcn's
/// Carousel): each slide, and the frame whole slides turn in, clipped to
/// the card's corners (a slide keeps them mid-swipe), the glass round
/// steps back and on over its sides (none at an end unless it [loop]s),
/// the page dots under it, and a play and pause button when it turns by
/// itself every [autoplay] (stopping while the pointer or the keyboard is
/// on it, and under Reduce Motion). A swipe, the arrows from the keyboard
/// and a screen reader's own swipe all turn it. ui_core's [RawCarousel]
/// is the behaviour.
///
/// ```dart
/// FrostedCarouselView(height: 200, children: [for (final p in photos) Image.asset(p)])
/// ```
class FrostedCarouselView extends StatelessWidget {
  /// A carousel of [children].
  const FrostedCarouselView({
    required List<Widget> this.children,
    this.height = 200,
    this.viewportFraction = 1,
    this.loop = false,
    this.autoplay,
    this.controller,
    this.onPageChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.stepsBesideDots = false,
    this.style,
    super.key,
  }) : itemCount = null,
       itemBuilder = null;

  /// A carousel of [itemCount] slides from [itemBuilder].
  const FrostedCarouselView.builder({
    required int this.itemCount,
    required IndexedWidgetBuilder this.itemBuilder,
    this.height = 200,
    this.viewportFraction = 1,
    this.loop = false,
    this.autoplay,
    this.controller,
    this.onPageChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.stepsBesideDots = false,
    this.style,
    super.key,
  }) : children = null;

  /// The slides, for the default constructor; null for [FrostedCarouselView.builder].
  final List<Widget>? children;

  /// How many slides.
  final int? itemCount;

  /// Builds the slide at the index it is given.
  final IndexedWidgetBuilder? itemBuilder;

  /// The slides' height.
  final double height;

  /// How much of the width a slide takes (under 1, the next peeks in).
  final double viewportFraction;

  /// Whether it turns past the last slide back to the first.
  final bool loop;

  /// How often it turns by itself; null never.
  final Duration? autoplay;

  /// Drives the carousel from outside, as a [PageController] drives a
  /// [PageView]: an app's own pager turns it ([RawCarouselController.nextPage],
  /// [RawCarouselController.animateToPage]) and reads the slide in view from
  /// [RawCarouselController.page], which a swipe moves too. The carousel starts
  /// on the controller's page. The caller disposes it, as a [PageController].
  /// ui_core's [RawCarouselController] shows a carousel with a pager of an
  /// app's own.
  ///
  /// ```dart
  /// FrostedCarouselView(
  ///   controller: pager,
  ///   children: const [Text('One'), Text('Two'), Text('Three')],
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the slide turned to.
  final ValueChanged<int>? onPageChanged;

  /// What a screen reader calls it; null says
  /// `RawWidgetsLocalizations.carouselLabel` ("Carousel" in English).
  final String? semanticLabel;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether previous and next stand either side of the dots under the
  /// slides rather than over the slides' sides: for slides that are what
  /// is looked at (a picture in a viewer), which a key over them would
  /// cover. There they stay at the ends, a key with no slide beyond it
  /// faded, so the dots never move.
  ///
  /// ```dart
  /// FrostedCarouselView(stepsBesideDots: true, height: 360, children: [for (final p in photos) Image.asset(p)])
  /// ```
  final bool stepsBesideDots;

  /// This part's style, over the theme's `components.carousel`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.carousel],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final words = FrostedLocalizations.of(context);
    final shared = RawWidgetsLocalizations.of(context);
    final slides = children;
    final count = slides?.length ?? itemCount!;
    final slide = slides == null
        ? itemBuilder!
        : (BuildContext _, int i) => slides[i];
    return RawCarousel(
      itemCount: count,
      viewportFraction: viewportFraction,
      loop: loop,
      autoplayInterval: autoplay,
      onPageChanged: onPageChanged,
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      // Null names: RawWidgetsLocalizations' carouselLabel and
      // carouselSlideLabel ("Slide 2 of 5").
      semanticLabel: semanticLabel,
      motion: RawMotion.timed(
        duration: FrostedMotion.of(context).base,
        curve: Curves.easeInOutCubic,
      ),
      // A peeking slide keeps its own corners. A whole slide is held by the
      // frame alone: with its own corners too, the sliver of a slide coming
      // in was cut at both ends into an almond.
      itemBuilder: (context, i) => viewportFraction < 1
          ? Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: FrostedSpacing.s4,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  t.corner(RawCorner.large, FrostedCorners.r18),
                ),
                child: slide(context, i),
              ),
            )
          : slide(context, i),
      layoutBuilder: (context, viewport, controls) {
        Widget step(Widget glyph, String name, VoidCallback? go) =>
            FrostedIconButton(
              glyph,
              semanticLabel: name,
              size: FrostedIconButtonSize.small,
              onPressed: go,
            );
        // A whole slide's frame holds the card's shape: a slide on its way
        // out or in is cut by the frame's round corners, never squared by
        // the viewport's edge. With a peek (a fraction under 1) each slide
        // keeps its own corners and the frame cuts straight: its round
        // corners squeezed a peeking slide into a capsule that grew and
        // shrank as it moved.
        Widget slides = SizedBox(height: height, child: viewport);
        if (viewportFraction >= 1) {
          slides = ClipRRect(
            borderRadius: BorderRadius.circular(
              t.corner(RawCorner.large, FrostedCorners.r18),
            ),
            child: slides,
          );
        }
        slides = FrostedFocusRing(
          shown: controls.focused,
          radius: t.corner(RawCorner.large, FrostedCorners.r18),
          child: slides,
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: FrostedSpacing.s12,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                slides,
                if (!stepsBesideDots)
                  if (controls.previous case final back?)
                    PositionedDirectional(
                      start: 8,
                      child: step(
                        const FrostedGlyph(RawGlyph.chevronStart),
                        words.previous,
                        back,
                      ),
                    ),
                if (!stepsBesideDots)
                  if (controls.next case final on?)
                    PositionedDirectional(
                      end: 8,
                      child: step(
                        const FrostedGlyph(RawGlyph.chevronEnd),
                        words.next,
                        on,
                      ),
                    ),
              ],
            ),
            // No slides, no dots.
            if (controls.count > 0)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: FrostedSpacing.s8,
                children: [
                  if (stepsBesideDots)
                    step(
                      const FrostedGlyph(RawGlyph.chevronStart),
                      words.previous,
                      controls.previous,
                    ),
                  FrostedPageDots(
                    pageCount: controls.count,
                    selectedIndex: controls.page,
                    position: controls.position,
                    // The dots say where the slides stand ("Slide 1 of 5"; its
                    // index counts from 0), the carousel its [label].
                    semanticLabel: shared.carouselSlideLabel(
                      controls.page,
                      controls.count,
                    ),
                    onChanged: controls.goToPage,
                  ),
                  if (controls.togglePlay case final toggle?)
                    step(
                      Icon(
                        controls.playing
                            ? FrostedGlyphs.pause
                            : FrostedGlyphs.play,
                      ),
                      controls.playing ? words.pause : words.play,
                      toggle,
                    ),
                  if (stepsBesideDots)
                    step(
                      const FrostedGlyph(RawGlyph.chevronEnd),
                      words.next,
                      controls.next,
                    ),
                ],
              ),
          ],
        );
      },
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
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Widget>('children', children))
      ..add(IntProperty('itemCount', itemCount))
      ..add(
        ObjectFlagProperty<IndexedWidgetBuilder>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(DoubleProperty('height', height, defaultValue: 200))
      ..add(
        DoubleProperty('viewportFraction', viewportFraction, defaultValue: 1),
      )
      ..add(FlagProperty('loop', value: loop, ifTrue: 'loop'))
      ..add(
        DiagnosticsProperty<Duration>('autoplay', autoplay, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        FlagProperty(
          'stepsBesideDots',
          value: stepsBesideDots,
          ifTrue: 'steps beside dots',
        ),
      );
  }
}

// ---------------------------------------------------------------------------
// Reorderable list
// ---------------------------------------------------------------------------

/// Rows put in order by dragging (Material's ReorderableListView): each row
/// on the glass with its grip at the end; while it moves it rises as the
/// thicker slab glass in the menu's lift (nearer is thicker); a long press anywhere on a row drags it too. From the
/// keyboard Alt with Up or Down moves the focused row, and a screen reader
/// has Move up and Move down; each move is announced with the row's new
/// place. ui_core's [RawReorderableList] is the behaviour.
///
/// ```dart
/// FrostedReorderableListView<String>(items: tasks, labelOf: (t) => t, onReorder: (from, to) => setState(() => tasks.insert(to, tasks.removeAt(from))), itemBuilder: (context, t) => Text(t))
/// ```
class FrostedReorderableListView<T extends Object> extends StatelessWidget {
  /// A list of [items] in order.
  const FrostedReorderableListView({
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    required this.labelOf,
    this.keyOf,
    this.shrinkWrap = false,
    this.controller,
    this.padding,
    this.style,
    super.key,
  });

  /// The rows' items, in order.
  final List<T> items;

  /// Called to move the item at `from` to `to` (already adjusted for the
  /// removal).
  final void Function(int from, int to) onReorder;

  /// Builds a row's content (the grip and the glass are the list's).
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// An item's name, as a screen reader says it moved.
  final String Function(T item) labelOf;

  /// An item's identity, when it is not the item itself.
  final Object Function(T item)? keyOf;

  /// Whether the list takes only the height of its rows.
  final bool shrinkWrap;

  /// The list's scroll controller.
  final ScrollController? controller;

  /// The space round the rows.
  final EdgeInsetsGeometry? padding;

  /// This part's style, over the theme's `components.listSection`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.listSection],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final words = FrostedLocalizations.of(context);
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      keyOf: keyOf,
      shrinkWrap: shrinkWrap,
      controller: controller,
      padding: padding,
      proxyDecorator: (child, index, animation) => AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) => _Lifted(
          child: Transform.scale(
            scale: 1 + .02 * animation.value,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  t.corner(RawCorner.medium, FrostedCorners.r12),
                ),
                boxShadow: t.shadows.menu,
              ),
              child: child,
            ),
          ),
        ),
      ),
      itemBuilder: (context, item, reorder) => Padding(
        padding: const EdgeInsets.only(bottom: FrostedSpacing.s6),
        child: _LiftedFace(
          material: (lifted) =>
              lifted ? FrostedMaterial.slab : FrostedMaterial.pane,
          radius: BorderRadius.circular(
            t.corner(RawCorner.medium, FrostedCorners.r12),
          ),
          ring: t.glass.edge,
          padding: const EdgeInsetsDirectional.only(start: FrostedSpacing.s14)
              .resolve(Directionality.of(context)),
          // At least the row's 52, taller as its words grow (a subtitle,
          // large text): a row never runs into the next.
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Row(
              children: [
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: t.textTheme.titleMedium.c(t.colorScheme.textPrimary),
                    child: itemBuilder(context, item),
                  ),
                ),
                // The grip drags its row: ui_core's handle shows the open
                // hand, and grabbing for the whole drag.
                // Held by the keyboard or under a pointer its round of
                // the row's glass clears and its dots take the text colour.
                reorder.buildHandle(
                  (context, states, _) => Semantics(
                    label: words.reorder,
                    child: frostedRingFor(
                      states,
                      SizedBox.square(
                        // The grip's target: the floor square.
                        dimension: FrostedBreakpoints.hitTargetOf(context),
                        child: FrostedGlyph(
                          RawGlyph.dragHandle,
                          size: 18,
                          color:
                              states.contains(WidgetState.focused) ||
                                  frostedPointed(states)
                              ? t.colorScheme.textPrimary
                              : t.colorScheme.textTertiary,
                        ),
                      ),
                      radius: FrostedBreakpoints.hitTargetOf(context) / 2,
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<T>('items', items))
      ..add(
        ObjectFlagProperty<void Function(int from, int to)>.has(
          'onReorder',
          onReorder,
        ),
      )
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T item)>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(ObjectFlagProperty<String Function(T item)>.has('labelOf', labelOf))
      ..add(ObjectFlagProperty<Object Function(T item)>.has('keyOf', keyOf))
      ..add(FlagProperty('shrinkWrap', value: shrinkWrap, ifTrue: 'shrinkWrap'))
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      );
  }
}

/// Marks the row being dragged (the reorder list's proxy).
class _Lifted extends InheritedWidget {
  const _Lifted({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Lifted>() != null;

  @override
  bool updateShouldNotify(_Lifted oldWidget) => false;
}

/// A row's surface whose glass is chosen by whether the row is lifted.
class _LiftedFace extends StatelessWidget {
  const _LiftedFace({
    required this.material,
    required this.radius,
    required this.ring,
    required this.padding,
    required this.child,
  });

  final FrostedMaterial Function(bool lifted) material;
  final BorderRadius radius;
  final Color ring;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => FrostedGlass(
    material: material(_Lifted.of(context)),
    radius: radius,
    ring: ring,
    padding: padding,
    child: child,
  );
}

// ---------------------------------------------------------------------------
// Pull to refresh
// ---------------------------------------------------------------------------

/// A list refreshed by pulling it down past its top (Material's
/// RefreshIndicator): a glass disc follows the pull, its ring filling
/// as the pull nears the mark, turning while [onRefresh] runs; a screen
/// reader has a Refresh action and hears "Refreshing" and then that it is
/// done. ui_core's [RawRefreshIndicator] is the behaviour.
///
/// ```dart
/// FrostedRefreshIndicator(onRefresh: reload, child: ListView(children: rows))
/// ```
class FrostedRefreshIndicator extends StatelessWidget {
  /// [child], refreshed by [onRefresh] when pulled.
  const FrostedRefreshIndicator({
    required this.onRefresh,
    required this.child,
    this.style,
    super.key,
  });

  /// Refreshes; the disc turns until it completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// This part's style, over the theme's `components.progress`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and
  /// `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.progress],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    // Its words (Refresh, Refreshing): RawWidgetsLocalizations'.
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      indicatorBuilder: (context, state) {
        if (state.mode == RawRefreshIndicatorMode.inactive) {
          return const SizedBox();
        }
        final turning = state.mode == RawRefreshIndicatorMode.refresh;
        return Center(
          child: Opacity(
            opacity: state.progress.clamp(0.0, 1.0),
            child: SizedBox.square(
              dimension: 40,
              child: FrostedGlass(
                material: FrostedMaterial.paint,
                radius: BorderRadius.circular(20),
                color: t.glass.plane,
                ring: t.glass.edge,
                shadows: t.shadows.raised,
                child: Center(
                  child: ExcludeSemantics(
                    child: FrostedCircularProgressIndicator(
                      value:
                          turning || state.mode == RawRefreshIndicatorMode.done
                          ? (turning ? null : 1)
                          : state.progress.clamp(0.0, 1.0),
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties.add(
      ObjectFlagProperty<Future<void> Function()>.has('onRefresh', onRefresh),
    );
  }
}
