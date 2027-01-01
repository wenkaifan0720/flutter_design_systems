import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind, kTouchSlop;
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawImageViewerDetails,
        RawImageViewerRoute,
        RawMotion,
        RawThumbnail,
        RawViewerImage,
        RawWidgetsLocalizations;

import 'bar.dart';
import 'button.dart';
import 'carousel.dart' show PageChevron;
import 'glass.dart';
import 'hover.dart' show presentsAsPhone;
import 'over_all.dart' show deviceApart;
import 'presence.dart';
import 'progress.dart';
import 'ring.dart';
import 'run.dart';
import 'scroll_edge.dart' show NoScrollEdge;
import 'sizes.dart';
import 'squircle.dart';
import 'tones.dart';

// Apple's Photos on an iPhone (iOS 27.2), measured on screen; doc/provenance.md has the list. What it doesn't show is ours, and says so there.

// It opens on a spring of 258 ms that goes a little past, and closes on one of 195 ms that doesn't.
const _opens = RawMotion.spring(dampingRatio: .92, stiffness: 593);
const _closes = RawMotion.spring(dampingRatio: 1, stiffness: 1038);
// Let go of, a picture has a third of its way left after every 100 ms.
const _turns = RawMotion.spring(dampingRatio: 1, stiffness: 200);
// A double tap's zoom: 340 ms, slow at both ends.
const _zooms = RawMotion.timed(duration: Duration(milliseconds: 340));
// The page goes black, and the strip goes, within 90 ms of a tap.
const _clears = Duration(milliseconds: 90);

// The page behind a picture.
const _page = Tones(
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
);

// From this width on the app's own buttons stand in the bar at the top.
const double _wide = 600;

/// A small picture that opens the image viewer at itself: one of [images], in the box it is given.
///
/// The viewer opens out of it, and closes into the small picture of the image shown last, wherever that stands on the page.
///
/// ```dart
/// AspectRatio(aspectRatio: 1, child: GlassThumbnail(images: photos, index: 0))
/// ```
///
/// It is a picture, so there is no glass on it. For a button of your own that opens the viewer, see [showGlassImageViewer].
class GlassThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const GlassThumbnail({
    super.key,
    required this.images,
    required this.index,
    this.child,
    this.onPressed,
    this.cornerRadius = 0,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(index >= 0),
       assert(cornerRadius >= 0);

  /// The images the viewer turns through.
  final List<RawViewerImage> images;

  /// Which of them this is.
  final int index;

  /// Your own small picture, in place of the image's.
  final Widget? child;

  /// What a press does; null: it opens the viewer.
  final VoidCallback? onPressed;

  /// How round its corners are: 0, as in Photos' grid, unless you say so. The picture leaves with them and comes back to them.
  final double cornerRadius;

  /// What a screen reader says; null: the image's own label or title, else its place among the images.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(cornerRadius);
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: corners,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => unawaited(
            showGlassImageViewer(context, images: images, initialIndex: index),
          ),
      child: child,
      builder: (context, states, picture) => Ring(
        shown: states.contains(WidgetState.focused),
        shape: GlassShape.rounded(cornerRadius),
        // In a grid the next picture starts at its edge.
        lap: Ring.wide,
        child: RoundClip(
          borderRadius: corners,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              // Until the picture is there.
              const Positioned.fill(
                child: ColoredBox(color: Color(0x1F787880)),
              ),
              picture,
              // A held one is a little darker; Photos' shows nothing.
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: states.contains(WidgetState.pressed) ? 1 : 0,
                    duration: _clears,
                    child: const ColoredBox(color: Color(0x24000000)),
                  ),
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
      ..add(IntProperty('images', images.length))
      ..add(IntProperty('index', index))
      ..add(DoubleProperty('cornerRadius', cornerRadius, defaultValue: 0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<VoidCallback>(
          'onPressed',
          onPressed,
          ifPresent: 'own press',
        ),
      );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th on, as Photos does. Completes with the index of the image shown
/// last.
///
/// It opens out of the image's [GlassThumbnail], where one is on the page, and closes into that of the image shown last; without one it fades.
/// A swipe turns the images, a pinch, a double tap or the wheel zooms, a pull down puts the image away with the page coming through. A tap
/// takes the bars away and leaves the image alone on black. The arrow keys turn too, + and − zoom, 0 shows the whole image, and Escape and
/// Space close.
///
/// At the top there are a button back and the image's title and place on glass; at the foot a strip of all the images, which a finger can run
/// along. An image's caption stands on glass over the strip.
///
/// [actionsBuilder] adds your own buttons for the image shown, as the children of a [GlassToolbar]: [GlassButtonGroup]s, with
/// [GlassBarSpacer]s between them. On a phone they stand at the foot; from 600 points on they stand at the end of the bar at the top.
///
/// With a Mac's sizes ([GlassDevice]) the image stands between the bar and the strip, and there are buttons that zoom; under a pointer buttons
/// come at the sides that turn the images.
///
/// ```dart
/// await showGlassImageViewer(
///   context,
///   images: photos,
///   actionsBuilder: (context, index) => [
///     GlassButtonGroup(items: [GlassBarItem(icon: const Icon(Symbols.ios_share), semanticLabel: 'Share', onPressed: () => share(photos[index]))]),
///     const GlassBarSpacer(),
///     GlassButtonGroup(items: [GlassBarItem(icon: const Icon(Symbols.delete), semanticLabel: 'Delete', onPressed: () => delete(photos[index]))]),
///   ],
/// );
/// ```
Future<int?> showGlassImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
  Brightness? brightness,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context),
      device = deviceApart(context, navigator.context);
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      motion: _opens,
      closeMotion: _closes,
      turnMotion: _turns,
      zoomMotion: _zooms,
      spacing: 40,
      doubleTapScale: null,
      pullShrink: .31,
      closesPast: .08,
      // On an iPhone a picture has the whole screen, with the bars over it.
      paddingOf: (context, size) =>
          (device ?? GlassDevice.of(context)) == GlassDevice.desktop
          ? MediaQuery.paddingOf(context) +
                const EdgeInsets.only(top: _macBar, bottom: _macFoot)
          : EdgeInsets.zero,
      loadingBuilder: (context, progress) =>
          GlassSpinner(size: GlassSpinnerSize.large, brightness: brightness),
      errorBuilder: (context, retry) =>
          _Failed(retry: retry, brightness: brightness),
      layoutBuilder: (context, details, pictures) => themes.wrap(
        NoScrollEdge(
          child: _Layout(
            details: details,
            pictures: pictures,
            actionsBuilder: actionsBuilder,
            brightness: brightness,
          ),
        ),
      ),
    ),
  );
}

// The room a Mac's bar and strip take.
const double _macBar = 52, _macFoot = 52;

class _Layout extends StatefulWidget {
  const _Layout({
    required this.details,
    required this.pictures,
    required this.actionsBuilder,
    required this.brightness,
  });

  final RawImageViewerDetails details;
  final Widget pictures;
  final List<Widget> Function(BuildContext context, int index)? actionsBuilder;
  final Brightness? brightness;

  @override
  State<_Layout> createState() => _LayoutState();
}

class _LayoutState extends State<_Layout> with TickerProviderStateMixin {
  RawImageViewerDetails get _details => widget.details;

  // The glass at the foot, which comes and goes as one.
  late final GlassPresence _foot = GlassPresence(this, shown: false);

  // Whether the bars were tapped away: the page is black then. They are gone too while a picture opens, closes or is pulled, and there the
  // page stays as it is.
  bool _alone = false;

  // Where each finger came down, and whether one has moved: a pull, no tap.
  final Map<int, Offset> _down = {};
  bool _moved = false;

  // A mouse over the pictures.
  bool _pointer = false;

  @override
  void didUpdateWidget(_Layout old) {
    super.didUpdateWidget(old);
    if (_details.showsControls == old.details.showsControls) return;
    _alone =
        !_details.showsControls &&
        !(_down.isNotEmpty && _moved) &&
        !_details.presence.status.isDismissedOrReverse;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lead();
  }

  void _lead() => _foot.go(
    shown: _details.showsControls,
    still: Moves.of(context) == Moves.none,
  );

  @override
  void dispose() {
    _foot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _lead();
    final details = _details,
        desk = macSizesAt(context),
        size = MediaQuery.sizeOf(context),
        safe = MediaQuery.paddingOf(context),
        wide = desk || size.width >= _wide,
        words = RawWidgetsLocalizations.of(context),
        image = details.image,
        place = details.count > 1
            ? words.positionLabel(details.index + 1, details.count)
            : null,
        actions =
            widget.actionsBuilder?.call(context, details.index) ??
            const <Widget>[],
        shown = details.showsControls,
        foot = !wide && actions.isNotEmpty;
    final still = Moves.of(context) == Moves.none;

    Widget arrow({required bool next}) {
      final turn = next ? details.next : details.previous;
      return PositionedDirectional(
        start: next ? null : 20,
        end: next ? 20 : null,
        top: 0,
        bottom: 0,
        child: Center(
          child: MediaQuery.withNoTextScaling(
            child: GlassButton.round(
              diameter: 32,
              shown: shown && _pointer && turn != null,
              onPressed: () => turn?.call(),
              brightness: widget.brightness,
              semanticLabel: next
                  ? words.nextImageTooltip
                  : words.previousImageTooltip,
              icon: PageChevron(next: next),
            ),
          ),
        ),
      );
    }

    final body = TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final ink = Color.lerp(
          const Color(0xFF000000),
          const Color(0xFFFFFFFF),
          dark,
        )!;
        return DefaultTextStyle.merge(
          style: TextStyle(color: ink, decoration: TextDecoration.none),
          child: IconTheme.merge(
            data: IconThemeData(color: ink),
            child: Stack(
              children: [
                Positioned.fill(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: _alone ? 1 : 0),
                    duration: still ? Duration.zero : _clears,
                    builder: (context, alone, _) {
                      final page = Color.lerp(
                        _page.at(dark, strong),
                        const Color(0xFF000000),
                        alone,
                      )!;
                      return AnimatedBuilder(
                        animation: details.presence,
                        builder: (context, _) => ColoredBox(
                          color: page.withValues(alpha: details.presence.value),
                        ),
                      );
                    },
                  ),
                ),
                widget.pictures,
                // An iPhone has no pointer: a mouse is a finger there.
                if (details.hasMouse &&
                    details.count > 1 &&
                    !presentsAsPhone(context)) ...[
                  arrow(next: false),
                  arrow(next: true),
                ],
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: GlassNavigationBar(
                    shown: shown,
                    scrollEdge: false,
                    brightness: widget.brightness,
                    leading: [
                      GlassButtonGroup(
                        brightness: widget.brightness,
                        items: [
                          GlassBarItem.back(
                            semanticLabel: words.closeButtonLabel,
                            onPressed: details.close,
                          ),
                        ],
                      ),
                    ],
                    title: desk
                        ? switch (image.title ?? place) {
                            final title? => Text(title),
                            null => null,
                          }
                        : _Name(
                            title: image.title,
                            place: place,
                            shown: shown,
                            brightness: widget.brightness,
                          ),
                    subtitle: desk && image.title != null && place != null
                        ? Text(place)
                        : null,
                    trailing: [
                      if (desk)
                        GlassButtonGroup(
                          brightness: widget.brightness,
                          items: [
                            GlassBarItem(
                              icon: const _Sign(plus: false),
                              semanticLabel: words.zoomOutTooltip,
                              onPressed: details.zoomOut,
                            ),
                            GlassBarItem(
                              icon: const _Sign(plus: true),
                              semanticLabel: words.zoomInTooltip,
                              onPressed: details.zoomIn,
                            ),
                          ],
                        ),
                      if (wide) ...actions.where((it) => it is! GlassBarSpacer),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ExcludeFocus(
                    excluding: !shown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (image.caption case final caption?)
                          Padding(
                            padding: EdgeInsets.only(
                              left: math.max(safe.left, 16),
                              right: math.max(safe.right, 16),
                              bottom: details.count > 1 ? 5 : 12,
                            ),
                            child: GlassLed(
                              presence: _foot,
                              child: _Caption(
                                caption,
                                brightness: widget.brightness,
                              ),
                            ),
                          ),
                        if (details.count > 1)
                          IgnorePointer(
                            ignoring: !shown,
                            child: AnimatedOpacity(
                              opacity: shown ? 1 : 0,
                              duration: still ? Duration.zero : _clears,
                              child: _Strip(details),
                            ),
                          ),
                        if (foot)
                          Padding(
                            padding: EdgeInsets.only(
                              top: details.count > 1 ? 11 : 0,
                            ),
                            child: GlassLed(
                              presence: _foot,
                              child: GlassToolbar(children: actions),
                            ),
                          )
                        else
                          SizedBox(
                            height: desk
                                ? (_macFoot - _Strip.high) / 2
                                : math.max(safe.bottom - 7, 12),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    final night =
        _alone ||
        (widget.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: night ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Listener(
        onPointerDown: (event) {
          if (_down.isEmpty) _moved = false;
          _down[event.pointer] = event.position;
        },
        onPointerMove: (event) {
          final from = _down[event.pointer];
          if (from != null &&
              (event.position - from).distance > kTouchSlop / 2) {
            _moved = true;
          }
        },
        onPointerUp: (event) => _down.remove(event.pointer),
        onPointerCancel: (event) => _down.remove(event.pointer),
        child: MouseRegion(
          opaque: false,
          onEnter: (event) =>
              setState(() => _pointer = event.kind == PointerDeviceKind.mouse),
          onExit: (_) => setState(() => _pointer = false),
          child: body,
        ),
      ),
    );
  }
}

extension on AnimationStatus {
  bool get isDismissedOrReverse =>
      this == AnimationStatus.dismissed || this == AnimationStatus.reverse;
}

// The image's name over its place, on a glass as high as the bar's buttons and 160 wide at least. The viewer says both to a screen reader as an
// image comes.
class _Name extends StatelessWidget {
  const _Name({
    required this.title,
    required this.place,
    required this.shown,
    required this.brightness,
  });

  final String? title, place;
  final bool shown;
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final first = title ?? place, second = title == null ? null : place;
    if (first == null) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: Glass(
        shown: shown,
        brightness: brightness,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 160,
            minHeight: GlassBarPlace.top.height,
            maxHeight: GlassBarPlace.top.height,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  first,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 17 / 15,
                    leadingDistribution: TextLeadingDistribution.even,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (second != null)
                  Text(
                    second,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 13 / 11,
                      leadingDistribution: TextLeadingDistribution.even,
                      fontWeight: FontWeight.w400,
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

// An image's caption, on glass so that it reads over any picture: ours.
class _Caption extends StatelessWidget {
  const _Caption(this.words, {required this.brightness});

  final String words;
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: Glass(
      brightness: brightness,
      shape: const GlassShape.rounded(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        child: Text(
          words,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            height: 18.2 / 13,
            leadingDistribution: TextLeadingDistribution.even,
          ),
        ),
      ),
    ),
  );
}

// All the images small in a row, the one shown in the middle and wider, apart from its neighbours. A finger that runs along it turns them. It is
// one more way for a finger or a pointer: the keyboard and a screen reader have the picture itself for it.
class _Strip extends StatefulWidget {
  const _Strip(this.details);

  final RawImageViewerDetails details;

  // As high as a finger needs, the pictures in the middle of it.
  static const high = 44.0;

  @override
  State<_Strip> createState() => _StripState();
}

// The pictures 20 by 30 and 3 apart; the one shown 30 wide with 13 on each side.
const double _small = 20, _tall = 30, _apart = 3, _more = 10, _clear = 10;
const double _pitch = _small + _apart;

class _StripState extends State<_Strip> with SingleTickerProviderStateMixin {
  // The place in the row that is in the middle.
  late final AnimationController _at = AnimationController.unbounded(
    vsync: this,
    value: widget.details.index.toDouble(),
  );
  bool _held = false;

  @override
  void didUpdateWidget(_Strip old) {
    super.didUpdateWidget(old);
    if (!_held && widget.details.index != old.details.index) {
      _go(widget.details.index);
    }
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  void _go(int to, {double velocity = 0}) {
    if (Moves.of(context) != Moves.all) {
      _at.value = to.toDouble();
      return;
    }
    _at.animateWith(
      SpringSimulation(
        SpringDescription.withDampingRatio(mass: 1, stiffness: 200),
        _at.value,
        to.toDouble(),
        velocity,
      ),
    );
  }

  int get _last => widget.details.count - 1;

  // How many pictures a finger's way of [dx] is.
  double _by(double dx) =>
      (Directionality.of(context) == TextDirection.rtl ? dx : -dx) / _pitch;

  void _drag(DragUpdateDetails drag) {
    _at.value = (_at.value + _by(drag.delta.dx)).clamp(0, _last.toDouble());
    _show(_at.value.round());
  }

  void _let(DragEndDetails end) {
    final speed = _by(end.velocity.pixelsPerSecond.dx),
        to = (_at.value + speed * .15).round().clamp(0, _last);
    _held = false;
    _show(to);
    _go(to, velocity: speed);
  }

  void _show(int index) {
    if (index != widget.details.index) widget.details.goTo(index);
  }

  // How much of the shown one's width and room picture [i] has.
  double _opened(int i) => math.max(0, 1 - (i - _at.value).abs());

  // Where picture [i] starts, from the middle of the strip on.
  double _start(int i) {
    final low = _at.value.floor(), part = _at.value - low;
    // The middle, from the start of picture [low]'s room.
    const wide = _pitch + _more + 2 * _clear;
    final middle = wide / 2 + part * _pitch;
    var x = (i - low) * _pitch - middle;
    if (i > low) x += _opened(low) * (wide - _pitch);
    if (i > low + 1) x += _opened(low + 1) * (wide - _pitch);
    return x + _apart / 2 + _opened(i) * _clear;
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, room) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (tap) {
            final rtl = Directionality.of(context) == TextDirection.rtl,
                x = (tap.localPosition.dx - room.maxWidth / 2) * (rtl ? -1 : 1);
            for (var i = 0; i <= _last; i++) {
              final start = _start(i), wide = _small + _opened(i) * _more;
              if (x >= start - _apart && x <= start + wide + _apart) {
                _show(i);
                return;
              }
            }
          },
          onHorizontalDragStart: (_) {
            _held = true;
            _at.stop();
          },
          onHorizontalDragUpdate: _drag,
          onHorizontalDragEnd: _let,
          onHorizontalDragCancel: () => _held = false,
          child: SizedBox(
            height: _Strip.high,
            width: double.infinity,
            child: ClipRect(
              child: AnimatedBuilder(
                animation: _at,
                builder: (context, _) {
                  final half = room.maxWidth / 2,
                      reach = (half / _pitch).ceil() + 1,
                      at = _at.value.round();
                  return Stack(
                    children: [
                      for (
                        var i = math.max(0, at - reach);
                        i <= math.min(_last, at + reach);
                        i++
                      )
                        PositionedDirectional(
                          key: ValueKey(i),
                          start: half + _start(i),
                          top: (_Strip.high - _tall) / 2,
                          width: _small + _opened(i) * _more,
                          height: _tall,
                          child: RoundClip(
                            borderRadius: BorderRadius.circular(3),
                            child: ColoredBox(
                              color: const Color(0x33787880),
                              child: widget.details.thumbnail(i),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

// What stands in the place of a picture that did not load.
class _Failed extends StatelessWidget {
  const _Failed({required this.retry, required this.brightness});

  final VoidCallback retry;
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Text(
            words.imageErrorLabel,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              height: 22 / 17,
              leadingDistribution: TextLeadingDistribution.even,
            ),
          ),
          GlassButton(
            onPressed: retry,
            brightness: brightness,
            child: Text(words.retryButtonLabel),
          ),
        ],
      ),
    );
  }
}

// A minus or a plus, in the ink of a bar's icons.
class _Sign extends StatelessWidget {
  const _Sign({required this.plus});

  final bool plus;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(icon.size ?? 24),
      painter: _SignPainter(icon.color ?? const Color(0xFF000000), plus: plus),
    );
  }
}

class _SignPainter extends CustomPainter {
  const _SignPainter(this.color, {required this.plus});

  final Color color;
  final bool plus;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero),
        r = size.shortestSide * .32,
        pen = Paint()
          ..color = color
          ..strokeWidth = size.shortestSide / 12
          ..strokeCap = StrokeCap.round;
    canvas.drawLine(c - Offset(r, 0), c + Offset(r, 0), pen);
    if (plus) canvas.drawLine(c - Offset(0, r), c + Offset(0, r), pen);
  }

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.color != color || old.plus != plus;
}
