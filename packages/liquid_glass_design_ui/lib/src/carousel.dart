import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawCarousel, RawCarouselController, RawWidgetsLocalizations;

import 'button.dart';
import 'glass.dart';
import 'hover.dart' show presentsAsDesktop;
import 'nav.dart' show GlassPageDots, GlassPageDotsBackground;
import 'ring.dart';
import 'sizes.dart';
import 'squircle.dart';
import 'tones.dart';

// The other pages' dots: the words' colour at 25 %, 40 % with more contrast.
const _dots = Tones(
  Color(0x40000000),
  Color(0x40FFFFFF),
  Color(0x66000000),
  Color(0x66FFFFFF),
);

/// A row of pictures, a name under each and the next one showing at the end, that turns a page at a time.
///
/// ```dart
/// GlassCarousel(
///   itemCount: places.length,
///   itemBuilder: (context, i) => Image.asset(places[i].photo, fit: BoxFit.cover),
///   titleBuilder: (context, i) => Text(places[i].name),
/// )
/// ```
///
/// Each picture is [itemSize] with corners of 14, the first 16 points in from the start and each 12 after the one before; the names under them
/// grow with the text and the pictures keep their size. A finger swipes it a page at a time. On a desktop, under a pointer, round glass buttons come at its
/// ends, none back on the first page, nor on to after the last. It is one stop for the keyboard: the ring goes round the picture now and the
/// arrow keys turn it. The page dots under it show where it is and turn it. A turn runs 350 ms; with Reduce Motion it is there at once. A
/// screen reader hears it as a carousel and each slide as its place among them ("Slide 2 of 3") with its name. It runs from the side the
/// words start on.
class GlassCarousel extends StatefulWidget {
  /// Creates it.
  const GlassCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.titleBuilder,
    this.itemSize = const Size(200, 120),
    this.controller,
    this.onPageChanged,
    this.semanticLabel,
    this.brightness,
  }) : assert(itemCount >= 0);

  /// How many pictures there are.
  final int itemCount;

  /// Builds picture `index`; it is cut to [itemSize] with corners of 14.
  final IndexedWidgetBuilder itemBuilder;

  /// Builds the name under picture `index`, on one line; none when null.
  final IndexedWidgetBuilder? titleBuilder;

  /// How big each picture is; on a narrow screen less wide, so that the next one still shows.
  final Size itemSize;

  /// Turns it from outside and follows it.
  final RawCarouselController? controller;

  /// Called when the page shown changes.
  final ValueChanged<int>? onPageChanged;

  /// What a screen reader calls it; "Carousel" in the app's language when null.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassCarousel> createState() => _GlassCarouselState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(
        DiagnosticsProperty<Size>(
          'itemSize',
          itemSize,
          defaultValue: const Size(200, 120),
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// The first picture's room from the start, and the room between two.
const _inset = 16.0, _gap = 12.0;

// The name under a picture.
TextStyle _name(BuildContext context) => TextStyle(
  fontSize: Sizes.of(context).words,
  height: wordsLineHeight,
  leadingDistribution: TextLeadingDistribution.even,
);

// The name's line as it lays out: with some fonts a little taller than its size times its height (19.5 comes out 20 in IBM Plex Sans).
double _nameLine(BuildContext context, TextScaler scaler) {
  final around = DefaultTextStyle.of(context);
  final painter = TextPainter(
    text: TextSpan(text: ' ', style: around.style.merge(_name(context))),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
    textHeightBehavior: around.textHeightBehavior,
    maxLines: 1,
  )..layout();
  final line = painter.height;
  painter.dispose();
  return line;
}

class _GlassCarouselState extends State<GlassCarousel> {
  RawCarouselController? _own;
  RawCarouselController get _controller =>
      widget.controller ?? (_own ??= RawCarouselController());
  bool _pointer = false;

  // Where the keyboard is, as the carousel last said: its pictures read it as they are built.
  bool _focused = false;
  int _page = 0;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget, scaler = MediaQuery.textScalerOf(context);
    return TonesChange(
      brightness: w.brightness,
      builder: (context, dark, strong) {
        final ink = pageInk(context).at(dark, strong);
        final slides = LayoutBuilder(
          builder: (context, room) {
            final width = room.maxWidth.isFinite
                ? room.maxWidth
                : w.itemSize.width + 2 * _inset + _gap;
            // On a narrow screen a picture leaves room for the next to show.
            final item = Size(
              clampDouble(width - 2 * _inset - _gap, 0, w.itemSize.width),
              w.itemSize.height,
            );
            final page = item.width + _gap;
            // A page view sets its first page in its middle: it is made wider by [shift] towards the start, past what is shown, so that the
            // first picture stands [_inset] from the start.
            final shift = width - page - 2 * _inset, wide = width + shift;
            final titled = w.titleBuilder != null;
            final height =
                item.height + (titled ? 6 + _nameLine(context, scaler) : 0);
            return RawCarousel(
              // A new width is a new share of the view for each page; the controller keeps the page.
              key: ValueKey(page / wide),
              controller: _controller,
              itemCount: w.itemCount,
              viewportFraction: page / wide,
              onPageChanged: w.onPageChanged,
              semanticLabel: w.semanticLabel,
              clipBehavior: Clip.none,
              itemBuilder: (context, i) => Align(
                alignment: AlignmentDirectional.topStart,
                child: SizedBox(
                  width: item.width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Ring(
                        shown: _focused && i == _page,
                        shape: const GlassShape.rounded(14),
                        child: RoundClip(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox.fromSize(
                            size: item,
                            child: w.itemBuilder(context, i),
                          ),
                        ),
                      ),
                      if (w.titleBuilder case final title?)
                        DefaultTextStyle.merge(
                          style: _name(context).copyWith(color: ink),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          child: title(context, i),
                        ),
                    ],
                  ),
                ),
              ),
              layoutBuilder: (context, viewport, details) {
                _focused = details.focused;
                _page = details.page;
                final words = RawWidgetsLocalizations.of(context);
                Widget arrow(bool next) {
                  final turn = next ? details.next : details.previous;
                  return PositionedDirectional(
                    start: next ? null : 8,
                    end: next ? 8 : null,
                    top: item.height / 2 - 16,
                    // The pointer's way through the pictures, apart from the keyboard's and a screen reader's.
                    child: ExcludeFocus(
                      child: ExcludeSemantics(
                        child: MediaQuery.withNoTextScaling(
                          child: GlassButton.round(
                            diameter: 32,
                            shown: _pointer && turn != null,
                            // Always set, so that a turn past the first page doesn't fade a hidden button's ink from off to on, which would build
                            // it again on every frame inside the layout builder; it shows only where there is a turn to take.
                            onPressed: () => turn?.call(),
                            brightness: w.brightness,
                            semanticLabel: next
                                ? words.nextPageTooltip
                                : words.previousPageTooltip,
                            icon: PageChevron(next: next),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return SizedBox(
                  width: width,
                  height: height,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ClipRect(
                          clipper: const _Room(),
                          child: OverflowBox(
                            alignment: AlignmentDirectional.centerEnd,
                            minWidth: wide,
                            maxWidth: wide,
                            child: viewport,
                          ),
                        ),
                      ),
                      arrow(false),
                      arrow(true),
                    ],
                  ),
                );
              },
            );
          },
        );
        return MouseRegion(
          onEnter: (event) => setState(
            () => _pointer =
                event.kind == PointerDeviceKind.mouse &&
                presentsAsDesktop(context),
          ),
          onExit: (_) => setState(() => _pointer = false),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              slides,
              // Outside the layout builder, and painted apart: the dots fade from one page to the next after each turn, and a build inside
              // the layout builder would lay out and paint the page around it, so that every glass on the page would capture it again.
              ExcludeFocus(
                child: ExcludeSemantics(
                  child: RepaintBoundary(
                    child: ListenableBuilder(
                      listenable: _controller,
                      builder: (context, _) => GlassPageDots(
                        count: w.itemCount,
                        index: w.itemCount == 0
                            ? 0
                            : _controller.page.clamp(0, w.itemCount - 1),
                        onChanged: (page) =>
                            unawaited(_controller.animateToPage(page)),
                        background: GlassPageDotsBackground.minimal,
                        color: _dots.at(dark, strong),
                        currentColor: ink,
                        brightness: w.brightness,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A chevron towards the end ([next]) or the start, in the button's ink.
class PageChevron extends StatelessWidget {
  /// Points on, or back.
  const PageChevron({super.key, required this.next});

  /// Whether it points on.
  final bool next;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context), side = (icon.size ?? 16) * .9;
    final right = next == (Directionality.of(context) == TextDirection.ltr);
    return CustomPaint(
      size: Size.square(side),
      painter: _ChevronPainter(
        icon.color ?? const Color(0xFF000000),
        right: right,
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter(this.color, {required this.right});

  final Color color;
  final bool right;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero),
        d = right ? -1.0 : 1.0,
        s = size.shortestSide / 14;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx + 2.5 * s * d, c.dy - 6 * s)
        ..lineTo(c.dx - 3.5 * s * d, c.dy)
        ..lineTo(c.dx + 2.5 * s * d, c.dy + 6 * s),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter old) =>
      old.color != color || old.right != right;
}

// The pictures end at the sides; above and below there is room for the keyboard's ring round one.
class _Room extends CustomClipper<Rect> {
  const _Room();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -Ring.wide - 2, size.width, size.height + Ring.wide + 2);

  @override
  bool shouldReclip(_Room old) => false;
}
