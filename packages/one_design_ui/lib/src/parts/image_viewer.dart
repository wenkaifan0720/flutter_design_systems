import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/soft.dart';
import '../face/surface.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'app_bar.dart' show OneFloatingPiece;
import 'button.dart';
import 'common.dart';
import 'progress.dart' show OneSpinner;
import 'tooltip.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on there is room for buttons beside a picture.
const double _wideFrom = 700;

/// A small picture that opens the image viewer when it is pressed. It fills the
/// box it is in.
///
/// ```dart
/// const AspectRatio(
///   aspectRatio: 3 / 2,
///   child: OneThumbnail(
///     images: [
///       RawViewerImage(
///         AssetImage('images/walk.jpg'),
///         title: 'A path through birch trees',
///       ),
///     ],
///     index: 0,
///   ),
/// )
/// ```
///
/// {@category Containers}
class OneThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const OneThumbnail({
    super.key,
    required this.images,
    required this.index,
    this.child,
    this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The images of the viewer.
  final List<RawViewerImage> images;

  /// The number of the image that is shown here.
  final int index;

  /// A small picture of your own, in place of the image's.
  final Widget? child;

  /// Called when pressed; null opens the image viewer.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null reads the title of the image.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [OneThemeData.mediaStyle]: the corners.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).mediaStyle];
    final rest = OnePart(context, layers, const {});
    final radius =
        rest.look.borderRadius?.resolve(rest.direction).topLeft.x ??
        20 * rest.feel.corners!;
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: BorderRadius.circular(radius),
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () =>
              showOneImageViewer(context, images: images, initialIndex: index),
      builder: (context, states, picture) {
        final part = OnePart(context, layers, states);
        final clear = part.colors.wash.withValues(alpha: 0);
        return OneSurface(
          states: states,
          feel: part.feel,
          washes: false,
          sinks: true,
          face: OneFace(fill: clear, radius: radius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: child ?? picture,
              ),
              OneSurface(
                states: states,
                feel: part.feel,
                wash: const Color(0x40000000),
                face: OneFace(
                  fill: clear,
                  radius: radius,
                  line: part.isFocused ? 1 : 0,
                ),
                child: const SizedBox.expand(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('images', images.length))
      ..add(IntProperty('index', index))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// Shows [images] on the whole screen, one at a time, starting with the one
/// numbered [initialIndex]. They can be swiped and zoomed. Returns the number
/// of the last one shown.
///
/// An image opens out of its [OneThumbnail] if there is one on the page. For
/// buttons at the bottom, such as share, give [actionsBuilder].
///
/// ```dart
/// showOneImageViewer(
///   context,
///   images: photos,
///   actionsBuilder: (context, index) => [
///     OneIconButton.plain(
///       icon: const OneIcon(OneIcons.share),
///       semanticLabel: 'Share',
///       onPressed: () => share(photos[index]),
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
Future<int?> showOneImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget own(WidgetBuilder build) => themes.wrap(
    OneGround(
      kind: OneGroundKind.page,
      child: Builder(
        builder: (context) => DefaultTextStyle(
          style: OneTheme.of(context).textTheme.body,
          child: build(context),
        ),
      ),
    ),
  );
  final theme = OneTheme.of(context);
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      spacing: 20,
      paddingOf: (context, size) =>
          _paddingOf(context, size, theme, hasActions: actionsBuilder != null),
      loadingBuilder: (context, progress) =>
          own((context) => const OneSpinner(size: 30)),
      errorBuilder: (context, retry) => own((context) => _Failed(retry: retry)),
      layoutBuilder: (context, details, pictures) => own(
        (context) => _Layout(
          details: details,
          pictures: pictures,
          actionsBuilder: actionsBuilder,
        ),
      ),
    ),
  );
}

// The room at the top: its words grow with the reader's text.
double _barHeight(BuildContext context, OneThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) => scaler.scale(style.fontSize!) * style.height!;
  return math.max(
    64,
    line(theme.textTheme.title) + line(theme.textTheme.secondary) + 16,
  );
}

// The bar at the foot, and the room under it.
const double _foot = 56, _underFoot = 23;

// On a phone a picture has the whole screen, as high as it is, and the buttons
// lie over a tall one. In a wide window it stands between them.
EdgeInsets _paddingOf(
  BuildContext context,
  Size size,
  OneThemeData theme, {
  required bool hasActions,
}) {
  final edge = MediaQuery.paddingOf(context);
  if (size.width <= _wideFrom) {
    return EdgeInsets.only(left: edge.left, right: edge.right);
  }
  return EdgeInsets.fromLTRB(
    math.max(84, edge.left),
    edge.top + _barHeight(context, theme) + _WayOut.under,
    math.max(84, edge.right),
    edge.bottom + (hasActions ? _foot + _underFoot + 20 : 32),
  );
}

class _Layout extends StatelessWidget {
  const _Layout({
    required this.details,
    required this.pictures,
    required this.actionsBuilder,
  });

  final RawImageViewerDetails details;
  final Widget pictures;
  final List<Widget> Function(BuildContext context, int index)? actionsBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final part = OnePart(context, [theme.imageViewerStyle], const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    final image = details.image;
    final place = [
      if (details.count > 1)
        words.positionLabel(details.index + 1, details.count),
      ?image.caption,
    ].join(' · ');
    final actions = actionsBuilder?.call(context, details.index) ?? const [];
    // The buttons come in as the viewer opens and go when they are not wanted.
    Widget shown(Widget child) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: OneSprung(
          value: details.showsControls ? 1 : 0,
          motion: OneMotion.colour,
          effects: true,
          builder: (context, t, child) =>
              Opacity(opacity: t.clamp(0, 1), child: child),
          child: child,
        ),
      ),
    );
    // As in the look's bars, buttons grow by a third at most in large text.
    Widget inBar(Widget button) =>
        MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: button);
    Widget button(String label, RawGlyph glyph, VoidCallback? press) =>
        OneTooltip(
          message: label,
          child: inBar(
            OneIconButton.plain(
              icon: OneTheme.glyph(context, glyph),
              semanticLabel: label,
              onPressed: press,
              style: theme.imageViewerStyle,
            ),
          ),
        );
    // Buttons on one round face, as over a page.
    Widget floating(List<Widget> buttons) => OneFloatingPiece(
      part: part,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(mainAxisSize: MainAxisSize.min, children: buttons),
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        _Backdrop(details: details, color: c.page),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            CustomPaint(
              painter: _WayOut(c.page),
              child: Padding(
                padding: EdgeInsets.only(
                  left: edge.left + 12,
                  right: edge.right + 12,
                  top: edge.top,
                  bottom: _WayOut.under,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: _barHeight(context, theme),
                  ),
                  child: Row(
                    children: [
                      floating([
                        button(
                          words.closeButtonLabel,
                          RawGlyph.back,
                          details.close,
                        ),
                      ]),
                      const SizedBox(width: 14),
                      Expanded(
                        // The picture says both to a screen reader.
                        child: ExcludeSemantics(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (image.title case final title?)
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.title,
                                ),
                              if (place.isNotEmpty)
                                Text(
                                  place,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.secondary,
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (details.hasMouse) ...[
                        const SizedBox(width: 14),
                        floating([
                          button(
                            words.zoomOutTooltip,
                            RawGlyph.remove,
                            details.zoomOut,
                          ),
                          button(
                            words.zoomInTooltip,
                            RawGlyph.add,
                            details.zoomIn,
                          ),
                        ]),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (details.hasMouse && wide && details.count > 1) ...[
          PositionedDirectional(
            start: 20,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                floating([
                  button(
                    words.previousImageTooltip,
                    RawGlyph.chevronStart,
                    details.previous,
                  ),
                ]),
              ),
            ),
          ),
          PositionedDirectional(
            end: 20,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                floating([
                  button(
                    words.nextImageTooltip,
                    RawGlyph.chevronEnd,
                    details.next,
                  ),
                ]),
              ),
            ),
          ),
        ],
        if (actions.isNotEmpty)
          Positioned(
            left: math.max(24, edge.left),
            right: math.max(24, edge.right),
            bottom: edge.bottom + _underFoot,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: actions.length * 78 + 12),
                child: shown(
                  OneFloatingPiece(
                    part: part,
                    through: OneFace.barThrough,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: _foot),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          children: [
                            for (final action in actions)
                              Expanded(child: Center(child: inBar(action))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// The ground comes back behind the words at the top, so that they read over any
// picture, and goes out below them.
class _WayOut extends CustomPainter {
  const _WayOut(this.page);

  final Color page;

  static const double under = 40;

  @override
  void paint(Canvas canvas, Size size) {
    final foot = 1 - under / size.height;
    onePaintRows(canvas, Offset.zero & size, [
      for (final (at, share) in const [
        (0.0, 0.92),
        (0.35, 0.66),
        (0.7, 0.22),
        (1.0, 0.0),
      ]) ...[
        if (at == 0) (0, page.withValues(alpha: share)),
        (foot + (1 - foot) * at, page.withValues(alpha: share)),
      ],
    ]);
  }

  // A finger there is on the picture.
  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_WayOut old) => page != old.page;
}

// What a picture stands on: black once a tap has taken the buttons away.
class _Backdrop extends StatefulWidget {
  const _Backdrop({required this.details, required this.color});

  final RawImageViewerDetails details;
  final Color color;

  @override
  State<_Backdrop> createState() => _BackdropState();
}

class _BackdropState extends State<_Backdrop> {
  bool _bare = false;

  @override
  void didUpdateWidget(_Backdrop old) {
    super.didUpdateWidget(old);
    if (widget.details.showsControls) {
      _bare = false;
    } else if (old.details.showsControls) {
      // The buttons go as a picture is pulled away too, and there the page comes
      // through.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || widget.details.showsControls) return;
        // Nor does it turn black as it begins to close.
        if (widget.details.presence.isCompleted) setState(() => _bare = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: widget.details.presence,
    child: OneSprung(
      value: _bare ? 1 : 0,
      motion: OneMotion.colour,
      effects: true,
      builder: (context, t, _) => ColoredBox(
        color: Color.lerp(
          widget.color,
          const Color(0xFF000000),
          t.clamp(0, 1),
        )!,
        child: const SizedBox.expand(),
      ),
    ),
  );
}

// What stands in the place of a picture that did not load.
class _Failed extends StatelessWidget {
  const _Failed({required this.retry});

  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return OneGround(
      kind: OneGroundKind.sheet,
      child: OneSurface(
        face: OneFace(
          fill: theme.colors.sheet,
          radius: 26,
          smooth: OneFace.running,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(words.imageErrorLabel, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              OneButton(
                onPressed: retry,
                size: OneButtonSize.medium,
                child: Text(words.retryButtonLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
