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

/// A scroll view with Frosted's scrollbar, which shows while it scrolls or the
/// pointer is near, and can be dragged.
///
/// With [focusable] it is a Tab stop, and the arrow keys, Page Up, Page Down,
/// Home and End scroll it.
///
/// ```dart
/// FrostedScrollArea(controller: scroll, child: ListView(controller: scroll, children: rows))
/// ```
class FrostedScrollArea extends StatelessWidget {
  /// A scrollbar for [child].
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

  /// The controller of the scroll view.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// The direction in which it scrolls.
  final Axis axis;

  /// Whether the scrollbar always shows.
  final bool alwaysShown;

  /// Whether it can have the keyboard focus.
  final bool focusable;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [FrostedComponentThemes.scrollArea], for the surface round
  /// it, its text and its icons.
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

/// Two panels with a divider that can be dragged. The arrow keys move it, and
/// Enter closes the first panel and opens it again. Both panels keep the size
/// of [minFirst] and [minSecond].
///
/// ```dart
/// FrostedResizable(first: list, second: detail, initialFraction: .35, minFirst: 240)
/// ```
class FrostedResizable extends StatelessWidget {
  /// Two panels with a divider at [initialFraction].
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

  /// The focus node of the divider; null uses its own.
  final FocusNode? focusNode;

  /// Whether the divider gets the focus when it first appears.
  final bool autofocus;

  /// The panel before the divider.
  final Widget first;

  /// The panel after the divider.
  final Widget second;

  /// Whether the panels are side by side or below each other.
  final Axis axis;

  /// The share of the first panel, when your app keeps it.
  final double? fraction;

  /// The share of the first panel at first.
  final double initialFraction;

  /// Called with the share of the first panel when it changes.
  final ValueChanged<double>? onChanged;

  /// The smallest size of the first panel.
  final double minFirst;

  /// The smallest size of the second panel.
  final double minSecond;

  /// Its style, over [FrostedComponentThemes.scrollArea], for the surface round
  /// it, its text and its icons.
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

/// A carousel of slides with buttons for the one before and the next, and dots
/// below.
///
/// With [autoplay] it moves on by itself and has a button to stop it. It stops
/// while the pointer is over it or it has the focus, and under Reduce Motion.
///
/// A swipe, the arrow keys and a screen reader move it too.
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

  /// The slides; null in [FrostedCarouselView.builder].
  final List<Widget>? children;

  /// How many slides there are.
  final int? itemCount;

  /// Builds the slide at an index.
  final IndexedWidgetBuilder? itemBuilder;

  /// The height of the slides.
  final double height;

  /// How much of the width a slide has. With less than 1 a part of the next one
  /// shows.
  final double viewportFraction;

  /// Whether the first slide follows the last.
  final bool loop;

  /// How long each slide shows before the next; null stays.
  final Duration? autoplay;

  /// Moves the carousel from outside, as a [PageController] a [PageView], for
  /// buttons of your own ([RawCarouselController.nextPage],
  /// [RawCarouselController.animateToPage]). It also says which slide shows
  /// ([RawCarouselController.page]). Dispose of it yourself.
  ///
  /// ```dart
  /// FrostedCarouselView(
  ///   controller: pager,
  ///   children: const [Text('One'), Text('Two'), Text('Three')],
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the index of the new slide.
  final ValueChanged<int>? onPageChanged;

  /// Its name for a screen reader; null uses
  /// `RawWidgetsLocalizations.carouselLabel`, "Carousel".
  final String? semanticLabel;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether the buttons for the slide before and the next are beside the dots,
  /// and not over the slides, as for pictures that they would cover.
  ///
  /// ```dart
  /// FrostedCarouselView(stepsBesideDots: true, height: 360, children: [for (final p in photos) Image.asset(p)])
  /// ```
  final bool stepsBesideDots;

  /// Its style, over [FrostedComponentThemes.carousel], for the surface round
  /// it, its text and its icons.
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
              child: RawClipRRect(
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
          slides = RawClipRRect(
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

/// A list whose rows can be put in another order, by dragging the handle at the
/// end of a row, or the row itself after a long press.
///
/// With the keyboard Alt and the up or down key move the row that has the
/// focus. A screen reader has the actions Move up and Move down, and reads the
/// new place.
///
/// ```dart
/// FrostedReorderableListView<String>(items: tasks, labelOf: (t) => t, onReorder: (from, to) => setState(() => tasks.insert(to, tasks.removeAt(from))), itemBuilder: (context, t) => Text(t))
/// ```
class FrostedReorderableListView<T extends Object> extends StatelessWidget {
  /// A list of [items].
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

  /// The items.
  final List<T> items;

  /// Called to move an item from one index to another. The second index already
  /// counts without the moved item.
  final void Function(int from, int to) onReorder;

  /// Builds the content of a row, without its handle.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// The name of an item for a screen reader.
  final String Function(T item) labelOf;

  /// What an item is recognised by; null uses the item itself.
  final Object Function(T item)? keyOf;

  /// Whether the list is only as high as its rows.
  final bool shrinkWrap;

  /// The scroll controller.
  final ScrollController? controller;

  /// The space round the rows.
  final EdgeInsetsGeometry? padding;

  /// Its style, over [FrostedComponentThemes.listSection], for the surface
  /// round it, its text and its icons.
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
              decoration: RawBoxDecoration(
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

/// Marks the row that is dragged.
class _Lifted extends InheritedWidget {
  const _Lifted({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Lifted>() != null;

  @override
  bool updateShouldNotify(_Lifted oldWidget) => false;
}

/// The surface of a row, whose glass changes while it is dragged.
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

/// A list that is loaded again when it is pulled down at its top. A ring fills
/// with the pull and turns while [onRefresh] runs.
///
/// A screen reader has an action for it and reads when it begins and ends.
///
/// ```dart
/// FrostedRefreshIndicator(onRefresh: reload, child: ListView(children: rows))
/// ```
class FrostedRefreshIndicator extends StatelessWidget {
  /// A list that calls [onRefresh] when it is pulled down.
  const FrostedRefreshIndicator({
    required this.onRefresh,
    required this.child,
    this.style,
    super.key,
  });

  /// Loads the list again. The ring turns until it completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// Its style, over [FrostedComponentThemes.progress], for its surface, its
  /// size, its text and its icons.
  ///
  /// Also uses `overlayColor`.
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
        // It grows with the pull, whole: in less than its height it would be
        // pressed flat.
        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(8),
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
                              turning ||
                                  state.mode == RawRefreshIndicatorMode.done
                              ? (turning ? null : 1)
                              : state.progress.clamp(0.0, 1.0),
                          size: 20,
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
