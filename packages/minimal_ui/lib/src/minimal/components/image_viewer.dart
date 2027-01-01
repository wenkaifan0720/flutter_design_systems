/// Pictures over the whole app, one at a time.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/image_failed.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../shapes.dart';
import '../theme.dart';
import 'feedback.dart';
import 'icon_button.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on there is room for buttons beside a picture.
const double _wideFrom = 700;

/// A small picture that opens [images] over the whole app when it is pressed,
/// starting with this one. It is as large as the space it gets.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: MinimalThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class MinimalThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const MinimalThumbnail({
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

  /// The pictures to open.
  final List<RawViewerImage> images;

  /// The index of the picture it shows.
  final int index;

  /// Something else to show in place of the picture.
  final Widget? child;

  /// Called when pressed; null opens [images].
  final VoidCallback? onPressed;

  /// The name for a screen reader; the title of the picture when null.
  final String? semanticLabel;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// Its style, over [MinimalComponentThemes.media]. `backgroundColor` is
  /// behind the picture.
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `shape`, `borderRadius`,
  /// `corners`, `depth` and `shadows`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.media], const {});
    final shape = so.outlineOr(t, RawCorner.small, t.shapes.small);
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: BorderRadius.circular(MinimalShapes.radiusOf(shape)),
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showMinimalImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => Container(
        decoration: minimalFrame(
          shape.copyWith(side: BorderSide.none),
          shadows: so.lift(t, null),
        ),
        // The edge is drawn over the picture: a hairline, the ink's under a
        // pointer.
        foregroundDecoration: states.contains(WidgetState.focused)
            ? minimalStateLayer(
                t,
                shape,
                states,
                gapColor: minimalBackgroundColor(context),
              )
            : minimalFrame(
                shape,
                fill: states.contains(WidgetState.pressed)
                    ? t.foreground.withValues(alpha: .12)
                    : null,
                side: states.contains(WidgetState.hovered)
                    ? minimalLineSide(t.foreground, t.borderWidth)
                    : so.side ??
                          minimalLineSide(so.sideColor ?? t.border, t.hairline),
              ),
        child: minimalClip(
          shape,
          child: SizedBox.expand(
            child: ColoredBox(
              color: so.backgroundColor ?? t.muted,
              child: child ?? picture,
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
      ..add(IterableProperty<RawViewerImage>('images', images))
      ..add(IntProperty('index', index))
      ..add(DiagnosticsProperty<Widget>('child', child, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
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
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// Opens [images] over the whole app, one at a time, starting with
/// [initialIndex]. They can be turned and zoomed. Returns the index of the last
/// one shown.
///
/// [actionsBuilder] adds buttons for the picture that shows, such as one to
/// share it.
///
/// ```dart
/// showMinimalImageViewer(context, images: photos, actionsBuilder: (context, index) => [MinimalIconButton(const Icon(LucideIcons.share), semanticLabel: 'Share', onPressed: () {})])
/// ```
Future<int?> showMinimalImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final t = context.minimalTheme;
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) => themes.wrap(
    DefaultTextStyle(
      style: t.body.c(t.foreground),
      child: MinimalBackgroundFill(fill: t.background, child: child),
    ),
  );
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, t),
      loadingBuilder: (context, progress) =>
          dressed(MinimalCircularProgressIndicator(value: progress, size: 24)),
      errorBuilder: (context, retry) =>
          dressed(MinimalImageFailed(retry: retry)),
      layoutBuilder: (context, details, pictures) => dressed(
        _Layout(
          details: details,
          pictures: pictures,
          actionsBuilder: actionsBuilder,
        ),
      ),
    ),
  );
}

// The upper bar's height: its words grow with the reader's text.
double _barHeight(BuildContext context, MinimalThemeData t) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 14) * (style.height ?? 1.5);
  return math.max(
    MinimalChromeMetrics.barHeight,
    line(t.bodySmall) + line(t.mono) + MinimalSpacing.s16,
  );
}

double _thumbHeight(bool wide) => wide ? 40 : 34;

EdgeInsets _paddingOf(BuildContext context, Size size, MinimalThemeData t) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 72.0 : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + _barHeight(context, t) + (wide ? MinimalSpacing.s16 : 0),
    math.max(side, edge.right),
    edge.bottom +
        _thumbHeight(wide) +
        2 * MinimalSpacing.s8 +
        (wide ? MinimalSpacing.s16 : 0),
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
    final t = context.minimalTheme;
    final so = RawStyleOf([t.components.imageViewer], const {});
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    final image = details.image;
    final place = [
      if (details.count > 1)
        words.positionLabel(details.index + 1, details.count),
      ?image.caption,
    ].join(' · ');
    final ground = so.backgroundColor ?? t.background;
    final motion = MinimalMotion.of(context);
    // The bars slide off the screen when they are not wanted, and in as the
    // viewer opens.
    Widget shown(Widget child, {required double from}) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: details.showsControls ? 1 : 0),
          duration: motion.slow,
          curve: motion.curve,
          child: child,
          builder: (context, in_, child) => Opacity(
            opacity: in_,
            child: Transform.translate(
              offset: Offset(0, from * (1 - in_)),
              child: child,
            ),
          ),
        ),
      ),
    );
    Widget button(
      String label,
      RawGlyph glyph,
      VoidCallback? press, {
      MinimalIconButtonVariant variant = MinimalIconButtonVariant.ghost,
    }) => MinimalIconButton(
      MinimalGlyph(glyph),
      semanticLabel: label,
      variant: variant,
      onPressed: press,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: ground),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            from: -MinimalSpacing.s8,
            DecoratedBox(
              decoration: BoxDecoration(
                color: ground,
                border: Border(bottom: so.rule(t.rule)),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  MinimalChromeMetrics.barInsetStart,
                  edge.top,
                  MinimalSpacing.s8,
                  0,
                ),
                child: SizedBox(
                  height: _barHeight(context, t),
                  child: Row(
                    children: [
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
                                  style: so.text(
                                    t.bodySmall.semibold,
                                    so.foregroundColor ?? t.foreground,
                                  ),
                                ),
                              if (place.isNotEmpty)
                                Text(
                                  place,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.mono.c(t.mutedForeground),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox.square(dimension: MinimalSpacing.s8),
                      ...?actionsBuilder?.call(context, details.index),
                      if (details.hasMouse) ...[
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
                      ],
                      button(
                        words.closeButtonLabel,
                        RawGlyph.close,
                        details.close,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (details.hasMouse && wide && details.count > 1) ...[
          PositionedDirectional(
            start: MinimalSpacing.s20,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                from: 0,
                button(
                  words.previousImageTooltip,
                  RawGlyph.chevronStart,
                  details.previous,
                  variant: MinimalIconButtonVariant.outline,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: MinimalSpacing.s20,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                from: 0,
                button(
                  words.nextImageTooltip,
                  RawGlyph.chevronEnd,
                  details.next,
                  variant: MinimalIconButtonVariant.outline,
                ),
              ),
            ),
          ),
        ],
        if (details.count > 1)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: shown(
              from: MinimalSpacing.s8,
              DecoratedBox(
                decoration: BoxDecoration(
                  color: ground,
                  border: Border(top: so.rule(t.rule)),
                ),
                child: Padding(
                  padding: EdgeInsets.only(bottom: edge.bottom),
                  child: _Strip(details: details, wide: wide),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// All the images small, in the lower bar; the one shown is framed in the ink,
// and is kept in view.
class _Strip extends StatefulWidget {
  const _Strip({required this.details, required this.wide});

  final RawImageViewerDetails details;
  final bool wide;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final ScrollController _controller = ScrollController();

  double get _height => _thumbHeight(widget.wide);
  double get _width => widget.wide ? 56 : 48;
  static const double _gap = MinimalSpacing.s4;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(now: true));
  }

  @override
  void didUpdateWidget(_Strip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.details.index != widget.details.index) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _show());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // The one shown in the middle, as far as the row goes.
  void _show({bool now = false}) {
    if (!mounted || !_controller.hasClients) return;
    final position = _controller.position;
    final to =
        (widget.details.index * (_width + _gap) +
                _width / 2 +
                MinimalSpacing.s8 -
                position.viewportDimension / 2)
            .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (now || context.minimalStill) {
      position.jumpTo(to);
    } else {
      final motion = context.minimalTheme.motion;
      position
          .animateTo(to, duration: motion.slow, curve: motion.curve)
          .ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final details = widget.details;
    final words = RawWidgetsLocalizations.of(context);
    final motion = MinimalMotion.of(context);
    final shape = t.shapes.mark;
    return Center(
      heightFactor: 1,
      child: SizedBox(
        height: _height + 2 * MinimalSpacing.s8,
        width: details.count * (_width + _gap) - _gap + 2 * MinimalSpacing.s8,
        child: ListView.builder(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.only(
            start: MinimalSpacing.s8,
            end: MinimalSpacing.s8 - _gap,
          ),
          itemExtent: _width + _gap,
          itemCount: details.count,
          itemBuilder: (context, i) {
            final chosen = i == details.index;
            return Align(
              alignment: AlignmentDirectional.centerStart,
              child: RawButton(
                onPressed: () => details.goTo(i),
                semanticLabel:
                    details.images[i].semanticLabel ??
                    details.images[i].title ??
                    words.positionLabel(i + 1, details.count),
                semanticSelected: chosen,
                excludeSemantics: true,
                builder: (context, states, _) => SizedBox(
                  width: _width,
                  height: _height,
                  child: AnimatedOpacity(
                    opacity:
                        chosen ||
                            states.contains(WidgetState.hovered) ||
                            states.contains(WidgetState.focused)
                        ? 1
                        : 0.55,
                    duration: motion.base,
                    child: DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: states.contains(WidgetState.focused)
                          ? minimalStateLayer(t, shape, states)
                          : minimalFrame(
                              shape,
                              side: minimalLineSide(
                                chosen ? t.foreground : t.border,
                                chosen ? 2 : t.hairline,
                              ),
                            ),
                      child: minimalClip(
                        shape,
                        // The quiet fill shows where no picture came.
                        child: ColoredBox(
                          color: t.muted,
                          child: SizedBox.expand(child: details.thumbnail(i)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// What stands in the place of a picture that did not load.
