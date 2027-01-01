/// Pictures over the whole screen.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import '../primitives/control.dart';
import '../primitives/spring.dart';
import '../primitives/words.dart';
import '../style.dart';
import '../theme.dart';
import 'button.dart';
import 'containers.dart' show termRowShade;
import 'feedback.dart';
import 'route_theme.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

/// A small picture that opens the image viewer.
///
/// ```dart
/// AspectRatio(aspectRatio: 3 / 2, child: TermThumbnail(images: photos, index: 0))
/// ```
class TermThumbnail extends StatelessWidget {
  /// The picture at [index] of [images].
  const TermThumbnail({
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

  /// The pictures the viewer shows.
  final List<RawViewerImage> images;

  /// The index of this picture.
  final int index;

  /// What is shown in place of the picture.
  final Widget? child;

  /// Called when pressed; null opens the viewer.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null reads the picture's title.
  final String? semanticLabel;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// {@macro term.autofocus}
  final bool autofocus;

  /// Its style, over [TermComponentThemes.imageViewer]. It is that of the line with the title, which a mouse or the
  /// focus shows.
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final title =
        images[index].title ??
        RawWidgetsLocalizations.of(context)
            .positionLabel(index + 1, images.length);
    return RawThumbnail(
      images: images,
      index: index,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () =>
              showTermImageViewer(context, images: images, initialIndex: index),
      builder: (context, states, picture) {
        final own = RawStyleOf([style, theme.components.imageViewer], states);
        final focused = states.contains(WidgetState.focused);
        final pressed = states.contains(WidgetState.pressed);
        final shown =
            focused || pressed || states.contains(WidgetState.hovered);
        return ColoredBox(
          color: termRowShade(theme),
          child: Stack(
            fit: StackFit.expand,
            children: [
              child ?? picture,
              Align(
                alignment: Alignment.bottomCenter,
                child: TermSpring(
                  target: shown ? 1 : 0,
                  token: theme.motion.press,
                  focus: focused,
                  builder: (context, t, child) => t <= 0.01
                      ? const SizedBox.shrink()
                      : Opacity(opacity: t.clamp(0, 1), child: child),
                  child: Container(
                    height: grid.lineHeight,
                    width: double.infinity,
                    color: pressed
                        ? theme.foreground
                        : focused
                        ? theme.accent
                        : own.backgroundColor ?? theme.surface,
                    padding: grid.cells(1),
                    child: Text(
                      title,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textStyle
                          .merge(own.textStyle)
                          .copyWith(
                            color: pressed
                                ? theme.background
                                : focused
                                ? theme.onAccent
                                : own.foregroundColor ?? theme.foreground,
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('images', images.length))
      ..add(IntProperty('index', index))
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
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

/// Shows [images] over the whole screen, beginning with the one at [initialIndex]. The result is the index of the last
/// one shown.
///
/// [actionsBuilder] adds buttons for the picture that is shown, such as one to share it.
///
/// ```dart
/// await showTermImageViewer(
///   context,
///   images: photos,
///   actionsBuilder: (context, index) => [
///     TermButton(label: const Text('share'), onPressed: () => share(photos[index])),
///   ],
/// );
/// ```
Future<int?> showTermImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final theme = TermTheme.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final dressed = termRouteTheme(context);
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      motion: RawMotion.spring(
        dampingRatio: theme.motion.move.dampingRatio,
        stiffness: theme.motion.move.stiffness / 2,
      ),
      paddingOf: (context, size) {
        final edge = MediaQuery.paddingOf(context);
        final grid = TermGrid.of(context, theme.grid);
        final foot = _Foot.of(
          context,
          grid,
          images,
          size.width - edge.horizontal,
          hasActions: actionsBuilder != null,
        );
        return edge +
            EdgeInsets.only(
              top: grid.lineHeight,
              bottom: grid.lines(foot.lines + 1),
            );
      },
      loadingBuilder: (context, progress) =>
          dressed(_Loading(progress: progress)),
      errorBuilder: (context, retry) => dressed(_Failed(retry: retry)),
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

// How the foot is laid out: the words beside the buttons where the longest fit
// there, else over them; the same for every image, so that none of it moves as
// they turn.
class _Foot {
  const _Foot({
    required this.beside,
    required this.words,
    required this.controls,
    required this.strip,
  });

  factory _Foot.of(
    BuildContext context,
    TermGrid grid,
    List<RawViewerImage> images,
    double width, {
    required bool hasActions,
  }) {
    final touch = termForFingers(context);
    double wide(RawViewerImage image) =>
        grid.widthOf([?image.title, ?image.caption].join('  '));
    final longest = images.map(wide).fold(0.0, math.max);
    // The place, five buttons and the app's own.
    final rest = grid.cols(36 + (hasActions ? 24 : 0));
    final beside = longest + rest <= width;
    final room = math.max(1, grid.colsIn(width) - 2);
    int linesOf(String? text) =>
        text == null ? 0 : (grid.widthOf(text) / grid.cols(room)).ceil();
    final words = images
        .map((image) => linesOf(image.title) + linesOf(image.caption))
        .fold(0, math.max);
    return _Foot(
      beside: beside,
      words: beside ? 0 : math.min(words, 4),
      controls: touch ? 2 : 1,
      strip: images.length > 1 ? 3 : 0,
    );
  }

  final bool beside;
  final int words;
  final int controls;
  final int strip;

  int get lines => words + controls + strip;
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
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([theme.components.imageViewer], const {});
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final image = details.image;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final foot = _Foot.of(
      context,
      grid,
      details.images,
      MediaQuery.sizeOf(context).width - edge.horizontal,
      hasActions: actionsBuilder != null,
    );
    final ink = theme.textStyle
        .merge(own.textStyle)
        .copyWith(color: own.foregroundColor ?? theme.foreground);
    Widget button(String label, String glyph, VoidCallback? press) =>
        TermIconButton(
          glyph: Text(glyph),
          semanticLabel: label,
          onPressed: press,
        );
    final title = image.title;
    final caption = image.caption;
    // The picture says both to a screen reader.
    final said = ExcludeSemantics(
      child: Text.rich(
        TextSpan(
          children: [
            if (title != null) TextSpan(text: title),
            if (title != null && caption != null)
              TextSpan(text: foot.beside ? '  ' : '\n'),
            if (caption != null)
              TextSpan(
                text: caption,
                style: TextStyle(color: theme.dim),
              ),
          ],
        ),
        maxLines: foot.beside ? 1 : math.max(1, foot.words),
        overflow: TextOverflow.ellipsis,
        style: ink,
      ),
    );
    final controls = SizedBox(
      height: grid.lines(foot.controls),
      child: Row(
        children: [
          if (details.count > 1)
            ExcludeSemantics(
              child: Container(
                color: theme.accent,
                height: grid.lineHeight,
                padding: grid.cells(1),
                child: Text(
                  termSmall(
                    context,
                    words.positionLabel(details.index + 1, details.count),
                  ),
                  maxLines: 1,
                  softWrap: false,
                  style: theme.boldStyle.copyWith(color: theme.onAccent),
                ),
              ),
            ),
          SizedBox(width: grid.cellWidth),
          Expanded(child: foot.beside ? said : const SizedBox.shrink()),
          for (final action
              in actionsBuilder?.call(context, details.index) ??
                  const <Widget>[]) ...[
            action,
            SizedBox(width: grid.cellWidth),
          ],
          if (details.hasMouse) ...[
            button(words.zoomOutTooltip, '-', details.zoomOut),
            SizedBox(width: grid.cellWidth),
            button(words.zoomInTooltip, '+', details.zoomIn),
            SizedBox(width: grid.cellWidth),
            if (details.count > 1) ...[
              button(
                words.previousImageTooltip,
                rtl ? theme.glyphs.chevronEnd : theme.glyphs.chevronStart,
                details.previous,
              ),
              SizedBox(width: grid.cellWidth),
              button(
                words.nextImageTooltip,
                rtl ? theme.glyphs.chevronStart : theme.glyphs.chevronEnd,
                details.next,
              ),
              SizedBox(width: grid.cellWidth),
            ],
          ],
          button(words.closeButtonLabel, theme.glyphs.close, details.close),
          SizedBox(width: grid.cellWidth),
        ],
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: theme.background),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            ignoring: !details.showsControls,
            child: ExcludeFocus(
              excluding: !details.showsControls,
              child: TermSpring(
                target: details.showsControls ? 1 : 0,
                token: theme.motion.press,
                builder: (context, t, child) =>
                    Opacity(opacity: t.clamp(0, 1), child: child),
                child: ColoredBox(
                  color: own.backgroundColor ?? theme.surface,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: edge.left,
                      right: edge.right,
                      bottom: edge.bottom,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (details.count > 1) _Strip(details: details),
                        if (foot.words > 0)
                          Container(
                            height: grid.lines(foot.words),
                            padding: grid.cells(1),
                            alignment: AlignmentDirectional.bottomStart,
                            child: said,
                          ),
                        controls,
                      ],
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

// The images in a row, two lines tall, over a line that marks the one shown.
class _Strip extends StatefulWidget {
  const _Strip({required this.details});

  final RawImageViewerDetails details;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  static const int _cols = 7;

  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _show());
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

  // The one shown in the middle, as far as the row goes, in whole cells and at
  // once, as a terminal scrolls.
  void _show() {
    if (!mounted || !_controller.hasClients) return;
    final grid = context.termGrid;
    final position = _controller.position;
    final to =
        grid.cols(widget.details.index * (_cols + 1) + 1 + _cols / 2) -
        position.viewportDimension / 2;
    position.jumpTo(
      grid
          .cols((to / grid.cellWidth).round())
          .clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final details = widget.details;
    final words = RawWidgetsLocalizations.of(context);
    return SizedBox(
      height: grid.lines(3),
      child: LayoutBuilder(
        builder: (context, box) {
          final all = grid.cols(details.count * (_cols + 1) - 1);
          final side = (box.maxWidth - all) / 2;
          return ListView.builder(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(
              horizontal: math.max(
                grid.cellWidth,
                grid.cols(grid.colsIn(math.max(0, side))),
              ),
            ),
            itemExtent: grid.cols(_cols + 1),
            itemCount: details.count,
            itemBuilder: (context, i) {
              final chosen = i == details.index;
              return RawButton(
                onPressed: () => details.goTo(i),
                semanticLabel:
                    details.images[i].semanticLabel ??
                    details.images[i].title ??
                    words.positionLabel(i + 1, details.count),
                semanticSelected: chosen,
                excludeSemantics: true,
                builder: (context, states, _) {
                  final focused = states.contains(WidgetState.focused);
                  final hovered = states.contains(WidgetState.hovered);
                  return Align(
                    alignment: AlignmentDirectional.topStart,
                    child: SizedBox(
                      width: grid.cols(_cols),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: grid.lines(2),
                            child: Opacity(
                              opacity: chosen || focused
                                  ? 1
                                  : hovered
                                  ? .85
                                  : .55,
                              child: ClipRect(child: details.thumbnail(i)),
                            ),
                          ),
                          // The one shown has a bar under it, the keyboard's the
                          // whole line.
                          Container(
                            height: grid.lineHeight * (focused ? .75 : .25),
                            color: chosen || focused
                                ? theme.accent
                                : hovered
                                ? theme.rule
                                : null,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

// The wait for a picture: the spinner, and how much of it is here.
class _Loading extends StatelessWidget {
  const _Loading({required this.progress});

  final double? progress;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final share = progress;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const TermSpinner(),
        if (share != null) ...[
          SizedBox(width: grid.cellWidth),
          Text(
            RawWidgetsLocalizations.of(context).formatPercent(share),
            style: theme.dimStyle,
          ),
        ],
      ],
    );
  }
}

// What stands in the place of a picture that did not load.
class _Failed extends StatelessWidget {
  const _Failed({required this.retry});

  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${theme.glyphs.cross} ${termSmall(context, words.imageErrorLabel)}',
          textAlign: TextAlign.center,
          style: theme.textStyle.copyWith(color: theme.danger),
        ),
        SizedBox(height: grid.lineHeight),
        TermButton(
          label: Text(termSmall(context, words.retryButtonLabel)),
          onPressed: retry,
        ),
      ],
    );
  }
}
