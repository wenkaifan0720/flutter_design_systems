/// Avatars, the meter and the carousel.
library;

import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'controls.dart';
import 'localizations.dart';
import 'moves.dart';
import 'press.dart';
import 'theme.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'layout.dart';
import 'tell.dart';
import 'parts/lettering.dart';
import 'parts/style_guard.dart';
import 'parts/content.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/glyph.dart';

import 'parts/corners.dart';

Size _avatarSize(double size, ComicStyleOf look) {
  return Size(
    comicSideOf(look, size, vertical: false),
    comicSideOf(look, size, vertical: true),
  );
}

/// The size of [initials], and how far their letters reach from the middle.
(Size, Size) _measure(
  String initials,
  TextStyle style,
  TextScaler scaler,
  TextDirection direction,
) {
  final painter = TextPainter(
    text: TextSpan(text: initials, style: style),
    textDirection: direction,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
  final line = painter.size;
  var glyphs = Offset.zero & line;
  for (final box in painter.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: initials.length),
  )) {
    glyphs = glyphs.expandToInclude(box.toRect());
  }
  painter.dispose();
  final cx = line.width / 2, cy = line.height / 2;
  return (
    line,
    Size(
      math.max(cx - glyphs.left, glyphs.right - cx),
      math.max(cy - glyphs.top, glyphs.bottom - cy),
    ),
  );
}

/// The scale at which the initials fit into [shape]; null when it can't be
/// known for that shape.
(double, Size, double)? _initialsScale(
  OutlinedBorder shape,
  Size box,
  (Size, Size) text,
  double rim,
  TextDirection direction,
) {
  // The glyph box grown by 4 px on every side must stay inside the contour.
  const gap = ComicSpace.tight;
  final (line, reach) = text;
  final half = box.shortestSide / 2;
  final double outer;
  if (shape is CircleBorder || shape is StadiumBorder) {
    outer = half + rim;
  } else if (shape is RoundedRectangleBorder) {
    final r = shape.borderRadius.resolve(direction);
    outer = math.min(
      half + rim,
      [
        r.topLeft.x,
        r.topLeft.y,
        r.topRight.x,
        r.topRight.y,
        r.bottomLeft.x,
        r.bottomLeft.y,
        r.bottomRight.x,
        r.bottomRight.y,
      ].reduce(math.max),
    );
  } else {
    return null;
  }
  final width = box.width / 2, height = box.height / 2;
  final radius = math.max(0.0, outer - rim);
  if (width <= gap || height <= gap || reach.isEmpty) {
    return (0, Size.zero, 0);
  }
  bool fits(double s) {
    final a = reach.width * s + gap, b = reach.height * s + gap;
    if (a > width || b > height) return false;
    final cx = width - radius, cy = height - radius;
    if (a <= cx || b <= cy) return true;
    final dx = a - cx, dy = b - cy;
    return dx * dx + dy * dy <= radius * radius;
  }

  var scale = 1.0;
  if (!fits(1)) {
    var lo = 0.0, hi = 1.0;
    for (var i = 0; i < 24; i++) {
      final mid = (lo + hi) / 2;
      if (fits(mid)) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    scale = lo;
  }
  return (scale, line * scale, reach.height * 2 * scale);
}

// What a box of [frame] in [outline] shows of [initials], and how large it is
// drawn. Initials take the largest size, up to the title's, at which their
// glyphs keep 4 px clear of the box's own outline: measured against the circle
// or rounded rectangle itself rather than a square inscribed in it, which
// shrank a small avatar's letters to a speck. Where two letters would stand
// under 10 px, the first stands alone, larger.
(String, (double, Size, double)?) _fitted(
  String initials,
  TextStyle style,
  OutlinedBorder outline,
  Size frame,
  double rim,
  TextScaler scaler,
  TextDirection direction,
) {
  final box = Size(frame.width - rim * 2, frame.height - rim * 2);
  (double, Size, double)? fit(String letters) => _initialsScale(
    outline,
    box,
    _measure(letters, style, scaler, direction),
    rim,
    direction,
  );
  final scale = fit(initials);
  if (scale != null &&
      scale.$3 < 10 &&
      initials.characters.length > 1 &&
      // A count is its figure, however small.
      !initials.startsWith('+')) {
    final first = initials.characters.first;
    return (first, fit(first));
  }
  return (initials, scale);
}

/// A person's picture, or their initials while there is none.
///
/// ```dart
/// ComicAvatar('NW', name: 'Nia Walker', image: NetworkImage(url))
/// ```
class ComicAvatar extends StatelessWidget {
  /// An avatar with [initials].
  const ComicAvatar(
    this.initials, {
    super.key,
    this.style,
    this.image,
    this.name,
    this.size = 40,
    this.selected = false,
  }) : assert(size > 0);

  /// Its style, over [ComicComponentThemes.avatarStyle].
  ///
  /// Doesn't use `padding`.
  final ComicStyle? style;

  /// The initials, usually two letters. In a small avatar with large text only
  /// the first shows.
  final String initials;

  /// The picture; null shows the initials.
  final ImageProvider? image;

  /// The person's name for a screen reader; [initials] when null.
  final String? name;

  /// The width and height, unless the style sets them.
  final double size;

  /// Whether it is selected, which gives it the yellow of captions.
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = ComicTheme.of(context).colors;
    final look = comicStyleOf([
          style,
          t.components.avatarStyle,
        ], comicStates(selected: selected)),
        rim = comicBorderSide(
          t,
          comicStyleOf([
            style,
            t.components.avatarStyle,
          ], comicStates(selected: selected)),
          c.darkModeLine,
        );
    final frame = _avatarSize(size, look);
    Widget fallback(OutlinedBorder? shape) {
      final direction = Directionality.of(context);
      final fill =
          look.backgroundColor ??
          (selected
              ? c.caption
              : c.dark
              ? c.card
              : c.control);
      // The box keeps its own fill inside a filled ground (a chosen row's caption), whose rescoped inks are
      // for that ground, not this box: the letters read on the box itself.
      final ink = t.type.title
          .merge(look.textStyle)
          .copyWith(
            color:
                look.foregroundColor ??
                comicColorOn(
                  fill,
                  selected
                      ? c.onCaption
                      : c.dark
                      ? c.text
                      : c.onPaper,
                  [c.onPaper, c.paper, c.onCaption, c.caption],
                ),
          );
      final (shown, scale) = _fitted(
        initials,
        ink,
        shape ?? t.shapes.full,
        frame,
        rim.width,
        MediaQuery.textScalerOf(context),
        direction,
      );
      final text = Text(
        shown,
        maxLines: 1,
        softWrap: false,
        // A count reads "+2" in either direction.
        textDirection: shown.startsWith('+') ? TextDirection.ltr : null,
        style: ink,
      );
      final Widget letters;
      if (scale != null) {
        letters = Center(
          child: SizedBox.fromSize(
            size: scale.$2,
            child: FittedBox(child: text),
          ),
        );
      } else {
        // Another outline (a burst): fit to the square its corners leave.
        letters = Padding(
          padding: (shape?.dimensions ?? EdgeInsets.zero).add(
            EdgeInsets.all(
              4 +
                  comicCornerInset(
                    shape,
                    direction,
                    shortestSide: frame.shortestSide - rim.width * 2,
                  ),
            ),
          ),
          child: Center(
            child: FittedBox(fit: BoxFit.scaleDown, child: text),
          ),
        );
      }
      return ColoredBox(color: fill, child: letters);
    }

    return Semantics(
      image: true,
      label: name ?? initials,
      child: ExcludeSemantics(
        child: comicOwnSize(
          width: frame.width,
          height: frame.height,
          child: AnimatedComicShape(
            shape: comicShapeOr(look, t.shapes.full, t, RawCorner.full),
            builder: (context, shape) => DecoratedBox(
              decoration: ShapeDecoration(
                color:
                    look.backgroundColor ??
                    (selected
                        ? c.caption
                        : c.dark
                        ? c.card
                        : c.control),
                shape: (shape ?? const RoundedRectangleBorder()).copyWith(
                  side: rim,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(rim.width),
                child: ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: comicInsetShape(shape ?? t.shapes.full, rim.width),
                  ),
                  child: image == null
                      ? fallback(shape)
                      : Image(
                          image: image!,
                          fit: BoxFit.cover,
                          frameBuilder:
                              (context, picture, frame, synchronous) =>
                                  frame == null && !synchronous
                                  ? fallback(shape)
                                  : picture,
                          errorBuilder: (_, _, _) => fallback(shape),
                        ),
                ),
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
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('initials', initials))
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(StringProperty('name', name, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 40))
      ..add(
        FlagProperty(
          'selected',
          value: selected,
          ifTrue: 'selected',
          defaultValue: false,
        ),
      );
  }
}

/// A person in a [ComicAvatarGroup].
@immutable
class ComicAvatarGroupMember {
  /// A person with [initials].
  const ComicAvatarGroupMember(this.initials, {this.image, this.name});

  /// The initials.
  final String initials;

  /// The picture; null shows the initials.
  final ImageProvider? image;

  /// The person's name for a screen reader; [initials] when null.
  final String? name;
  @override
  bool operator ==(Object other) =>
      other is ComicAvatarGroupMember &&
      other.initials == initials &&
      other.image == image &&
      other.name == name;
  @override
  int get hashCode => Object.hash(initials, image, name);
}

/// The avatars of several people, partly on top of each other, with a number
/// for the rest.
///
/// ```dart
/// ComicAvatarGroup([ComicAvatarGroupMember('NW'), ComicAvatarGroupMember('AK')], semanticLabel: 'Contributors')
/// ```
class ComicAvatarGroup extends StatelessWidget {
  /// A group with [members].
  const ComicAvatarGroup(
    this.members, {
    super.key,
    this.style,
    this.max = 4,
    this.size = 36,
    this.semanticLabel,
  }) : assert(max >= 0),
       assert(size > 0);

  /// Its style, over [ComicComponentThemes.avatarStyle].
  ///
  /// Doesn't use `padding`, `depth` and `shadows`.
  final ComicStyle? style;

  /// The people, in order.
  final List<ComicAvatarGroupMember> members;

  /// How many are shown before the rest are counted.
  final int max;

  /// The width and height of an avatar, unless the style sets them.
  final double size;

  /// The name for a screen reader, instead of those of the avatars.
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final frame = _avatarSize(
      size,
      comicStyleOf([style, t.components.avatarStyle], const {}),
    );
    final shown = members.take(max).toList(),
        rest = members.length - members.take(max).length;
    final n = shown.length + (rest > 0 ? 1 : 0);
    // The first on top, each over a quarter of the next, less where its line
    // would reach a letter there: every name stays whole.
    final look = comicStyleOf([style, t.components.avatarStyle], const {});
    final rim = comicBorderSide(t, look, t.colors.darkModeLine);
    var step = frame.width * .75;
    for (final initials in [
      for (final (i, member) in shown.indexed)
        if (i > 0 && member.image == null) member.initials,
      if (rest > 0)
        '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
    ]) {
      final scale = _fitted(
        initials,
        t.type.title.merge(look.textStyle),
        comicShapeOr(look, t.shapes.full, t, RawCorner.full),
        frame,
        rim.width,
        MediaQuery.textScalerOf(context),
        Directionality.of(context),
      ).$2;
      if (scale == null) continue;
      step = math.max(step, (frame.width + scale.$2.width) / 2 + 1);
    }
    return Semantics(
      label:
          semanticLabel ??
          members.map((box) => box.name ?? box.initials).join(', '),
      child: ExcludeSemantics(
        child: comicOwnSize(
          width: n == 0 ? 0 : frame.width + step * (n - 1),
          height: frame.height,
          child: Stack(
            children: [
              if (rest > 0)
                PositionedDirectional(
                  start: shown.length * step,
                  child: ComicAvatar(
                    style: style,
                    '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
                    size: size,
                  ),
                ),
              for (var i = shown.length - 1; i >= 0; i--)
                PositionedDirectional(
                  start: i * step,
                  child: ComicAvatar(
                    style: style,
                    shown[i].initials,
                    name: shown[i].name,
                    image: shown[i].image,
                    size: size,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<ComicAvatarGroupMember>('members', members))
      ..add(IntProperty('max', max, defaultValue: 4))
      ..add(DoubleProperty('size', size, defaultValue: 36))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A value with a bar that shows how much it is of [max], such as used storage.
///
/// A screen reader doesn't read [max]. When it matters, write it into
/// [valueLabel], such as "118 h of 160 h".
///
/// ```dart
/// ComicMeter(label: Text('Capacity'), value: 35, max: 100, unit: 'pages')
/// ```
class ComicMeter extends StatelessWidget {
  /// A meter at [value].
  const ComicMeter({
    super.key,
    this.style,
    required this.label,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.unit,
    this.valueLabel,
  }) : assert(max > min);

  /// Its style, over [ComicComponentThemes.meterStyle].
  ///
  /// Uses only `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final ComicStyle? style;

  /// What it measures.
  final Widget label;

  /// The value.
  final double value;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// A unit after the value, such as "h".
  final String? unit;

  /// The value as a widget, in place of [value] with its [unit].
  final Widget? valueLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context),
        look = comicStyleOf([style, t.components.meterStyle], const {}),
        reading = valueLabel,
        figure = RawWidgetsLocalizations.of(context).formatDecimal(value),
        words = reading == null
            ? '$figure${unit == null ? '' : ' $unit'}'
            : comicTextOf(reading);
    return comicSized(
      look,
      RawValueSemantics(
        label: comicTextOf(label),
        value: words,
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: ComicSpace.near,
                runSpacing: ComicSpace.tight,
                children: [
                  comicText(label, comicTextStyle(t.type.title, look)),
                  if (reading == null)
                    Text(words!, style: comicTextStyle(t.type.body, look))
                  else
                    comicText(reading, comicTextStyle(t.type.body, look)),
                ],
              ),
              const SizedBox(height: ComicSpace.close),
              ComicLinearProgressIndicator(
                value: ((value - min) / (max - min)).clamp(0, 1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(StringProperty('unit', unit, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'valueLabel',
          valueLabel,
          defaultValue: null,
        ),
      );
  }
}

/// Slides beside each other, turned with a swipe, the arrow keys, the dots or,
/// on a desktop, two buttons.
///
/// The next slide shows at the edge.
///
/// ```dart
/// ComicCarouselView(semanticLabel: 'This week', children: [for (final p in picks) ComicPictureCard(image: p.image, title: Text(p.title))])
/// ```
class ComicCarouselView extends StatefulWidget {
  /// A carousel of [children].
  const ComicCarouselView({
    super.key,
    this.style,
    required this.semanticLabel,
    required this.children,
    this.height = 220,
    this.itemWidth,
    this.initialIndex = 0,
    this.controller,
    this.onChanged,
    this.focusNode,
    this.autofocus = false,
  }) : assert(
         controller == null || initialIndex == 0,
         'Give the controller its initialPage: '
         'RawCarouselController(initialPage: ...).',
       );

  /// Its style, over [ComicComponentThemes.cardStyle].
  final ComicStyle? style;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The items, in order.
  final List<Widget> children;

  /// The height of the slides.
  final double height;

  /// The width of a slide; when null, 86% of the width on a phone and 40% on a
  /// desktop.
  final double? itemWidth;

  /// The index of the slide that shows first.
  final int initialIndex;

  /// Turns the slides from elsewhere, as a [PageController] does for a
  /// [PageView].
  ///
  /// Set the first slide in the controller, not in [initialIndex]. Dispose it
  /// yourself.
  ///
  /// ```dart
  /// ComicCarouselView(
  ///   controller: pager,
  ///   semanticLabel: 'Photos',
  ///   children: const [Text('One'), Text('Two'), Text('Three')],
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the index of the new slide.
  final ValueChanged<int>? onChanged;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  State<ComicCarouselView> createState() => _ComicCarouselState();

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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('height', height, defaultValue: 220))
      ..add(DoubleProperty('itemWidth', itemWidth, defaultValue: null))
      ..add(IntProperty('initialIndex', initialIndex, defaultValue: 0))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _ComicCarouselState extends State<ComicCarouselView> {
  late int _index = widget.controller?.page ?? widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([widget.style, t.components.cardStyle], const {});
    final words = ComicLocalizations.of(context);
    final motion = ComicMotion.of(context);
    final count = widget.children.length;
    if (count == 0) return const SizedBox.shrink();
    return comicSized(
      look,
      LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth.isFinite ? box.maxWidth : 390.0;
          final share = widget.itemWidth == null
              ? (t.desk ? .4 : .86)
              : (widget.itemWidth! / width).clamp(.2, 1.0);
          // The item in view starts on the column's edge and the next peeks at its end: the page view is
          // laid out wider than the column, by the room it keeps before a centred page, with that room standing
          // outward and cut at the column's edge.
          final item = share * width;
          final viewport = 2 * width - item;
          final fraction = item / viewport;
          return RawCarousel(
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            // ui_core's page view keeps the fraction it was built with.
            key: ValueKey(fraction),
            itemCount: count,
            // With a controller, the carousel starts on its page.
            initialPage: widget.controller == null ? _index : 0,
            controller: widget.controller,
            viewportFraction: fraction,
            semanticLabel: widget.semanticLabel,
            slideLabel: (index, total) => words.page(index + 1, total),
            motion: motion.state == Duration.zero
                ? RawMotion.none
                : RawMotion.timed(
                    duration: motion.travel,
                    curve: Curves.easeInOutCubic,
                  ),
            onPageChanged: (i) {
              setState(() => _index = i);
              widget.onChanged?.call(i);
            },
            // A neighbour peeking at the edge is a glimpse, not a target: a sliver of it is too narrow to press, and a
            // screen reader reaches it through the dots and the steps. It takes presses once it settles in view.
            itemBuilder: (context, i) => IgnorePointer(
              ignoring: i != _index,
              child: ExcludeSemantics(
                excluding: i != _index,
                child: Padding(
                  padding:
                      look.padding(Directionality.of(context)) ??
                      const EdgeInsetsDirectional.only(end: ComicSpace.near),
                  child: _slide(t, look, widget.children[i]),
                ),
              ),
            ),
            layoutBuilder: (context, pages, controls) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: widget.height,
                  child: ComicHighlight(
                    states: controls.focused
                        ? const <WidgetState>{WidgetState.focused}
                        : const <WidgetState>{},
                    shape: comicShapeOr(
                      look,
                      t.shapes.medium,
                      t,
                      RawCorner.medium,
                    ),
                    tint: false,
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: AlignmentDirectional.centerEnd,
                        minWidth: viewport,
                        maxWidth: viewport,
                        child: pages,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: ComicSpace.tight),
                // The dots centre under the slides, as every look's do; on a wide window the steps stand at either end.
                Row(
                  spacing: ComicSpace.gap,
                  children: [
                    if (t.desk)
                      ComicIconButton(
                        const ComicGlyph(RawGlyph.chevronStart),
                        semanticLabel: words.previous,
                        // On the item's start keyline, its target growing toward the dots.
                        targetAlignment: AlignmentDirectional.centerStart,
                        onPressed: controls.previous,
                      ),
                    Expanded(
                      child: Center(
                        child: ComicPageDots(
                          pageCount: controls.count,
                          selectedIndex: controls.page,
                          semanticLabel: widget.semanticLabel,
                          onPageChanged: controls.goToPage,
                        ),
                      ),
                    ),
                    if (t.desk)
                      ComicIconButton(
                        const ComicGlyph(RawGlyph.chevronEnd),
                        semanticLabel: words.next,
                        // On the carousel's end keyline, its target growing toward the dots.
                        targetAlignment: AlignmentDirectional.centerEnd,
                        onPressed: controls.next,
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// A slide with the background and the outline of a panel.
  Widget _slide(ComicThemeData t, ComicStyleOf look, Widget item) {
    final shape = comicShapeOr(look, t.shapes.medium, t, RawCorner.medium);
    Widget lettered = item;
    if (look.foregroundColor != null) {
      lettered = ComicLetteringScope(look.foregroundColor!, child: lettered);
    }
    if (look.textStyle != null) {
      lettered = DefaultTextStyle.merge(
        style: look.textStyle!,
        child: lettered,
      );
    }
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(
        shape: shape.copyWith(
          side: comicBorderSide(t, look, t.colors.darkModeLine, 3),
        ),
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(
          shape: shape,
          textDirection: Directionality.of(context),
        ),
        child: ColoredBox(
          color: look.backgroundColor ?? t.colors.card,
          child: lettered,
        ),
      ),
    );
  }
}
