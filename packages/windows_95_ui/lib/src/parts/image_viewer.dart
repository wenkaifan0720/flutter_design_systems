import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'icon.dart';
import 'icon_button.dart';
import 'button.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

/// A small picture that opens in a viewer as large as the app.
///
/// ```dart
/// final photos = [
///   for (final name in names) RawViewerImage(AssetImage(name), title: name),
/// ];
/// // In a grid:
/// Win95Thumbnail(images: photos, index: 0)
/// ```
///
/// {@category Containers}
class Win95Thumbnail extends StatelessWidget {
  /// Shows the picture at [index] of [images].
  const Win95Thumbnail({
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

  /// The pictures that the viewer goes through.
  final List<RawViewerImage> images;

  /// Which of them this is.
  final int index;

  /// What is shown instead of the picture, smaller or cut.
  final Widget? child;

  /// Called instead of [showWin95ImageViewer].
  final VoidCallback? onPressed;

  /// What a screen reader says for it.
  final String? semanticLabel;

  /// The focus node, if another is needed than its own.
  final FocusNode? focusNode;

  /// Whether it has the focus as it appears.
  final bool autofocus;

  /// How it looks where it differs from [Win95ThemeData.mediaStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) => RawThumbnail(
    images: images,
    index: index,
    semanticLabel: semanticLabel,
    focusNode: focusNode,
    autofocus: autofocus,
    onPressed:
        onPressed ??
        () =>
            showWin95ImageViewer(context, images: images, initialIndex: index),
    builder: (context, states, picture) =>
        _Framed(states: states, style: style, child: child ?? picture),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('index', index))
      ..add(IntProperty('images', images.length))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

class _Framed extends StatelessWidget {
  const _Framed({
    required this.states,
    this.isOpen = false,
    this.style,
    required this.child,
  });

  final Set<WidgetState> states;
  final bool isOpen;
  final Win95Style? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.mediaStyle], states);
    return Win95Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        win95ListFrame(canvas, c, ground: look.backgroundColor);
        if (isOpen) {
          canvas
            ..outline(-2, -2, w + 4, h + 4, c.selection)
            ..outline(-1, -1, w + 2, h + 2, c.selection);
        }
      },
      foregroundPainter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (states.contains(WidgetState.pressed)) {
          // Every second pixel in the colour of the selection, as on an icon.
          canvas.chequer(
            2,
            2,
            w - 4,
            h - 4,
            c.selection,
            const Color(0x00000000),
          );
        }
        if (states.contains(WidgetState.focused)) {
          canvas.dots(
            2,
            2,
            w - 4,
            h - 4,
            const Color(0xFF000000),
            const Color(0xFFFFFFFF),
          );
        }
      },
      child: Padding(
        padding: EdgeInsets.all(Win95Grid.of(context).size(2)),
        child: ClipRect(child: child),
      ),
    );
  }
}

/// Shows [images] one at a time, as large as the app.
///
/// A finger turns from one to the next and spreads a picture; arrow keys and
/// buttons do the same. Gives back which one was open at the end.
///
/// {@category Containers}
Future<int?> showWin95ImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final grid = Win95Grid.of(context);
  Widget own(WidgetBuilder build) => themes.wrap(
    Builder(
      builder: (context) {
        final theme = Win95Theme.of(context);
        return DefaultTextStyle(
          style: theme.textTheme.body.copyWith(color: theme.colors.text),
          child: Builder(builder: build),
        );
      },
    ),
  );
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 140),
        curve: Curves.easeOut,
        exact: true,
      ),
      paddingOf: (context, size) {
        final edge = MediaQuery.paddingOf(context);
        final wide = size.width > _wideFrom;
        final side = grid.size(wide ? 56 : 8);
        return EdgeInsets.fromLTRB(
          math.max(side, edge.left),
          edge.top + grid.size(wide ? 44 : 64),
          math.max(side, edge.right),
          edge.bottom + grid.size(images.length > 1 ? 76 : 12),
        );
      },
      loadingBuilder: (context, progress) =>
          own((context) => const Win95WorkMark(state: RawWorkState.working)),
      errorBuilder: (context, retry) => own(
        (context) => Column(
          mainAxisSize: MainAxisSize.min,
          spacing: grid.size(10),
          children: [
            Text(RawWidgetsLocalizations.of(context).imageErrorLabel),
            Win95Button(
              onPressed: retry,
              child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
            ),
          ],
        ),
      ),
      layoutBuilder: (context, details, pictures) => own(
        (context) => _Viewer(
          details: details,
          pictures: pictures,
          actionsBuilder: actionsBuilder,
        ),
      ),
    ),
  );
}

const double _wideFrom = 600;

class _Viewer extends StatelessWidget {
  const _Viewer({
    required this.details,
    required this.pictures,
    required this.actionsBuilder,
  });

  final RawImageViewerDetails details;
  final Widget pictures;
  final List<Widget> Function(BuildContext context, int index)? actionsBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    final image = details.image;
    final place = [
      if (details.count > 1)
        words.positionLabel(details.index + 1, details.count),
      ?image.caption,
    ].join(' · ');

    Widget shown(Widget child) => Visibility(
      visible: details.showsControls,
      maintainState: true,
      child: child,
    );
    Widget button(String label, Win95IconData icon, VoidCallback? press) =>
        Win95IconButton(
          onPressed: press,
          icon: Win95Icon(icon),
          semanticLabel: label,
        );
    Widget strip(Widget child, {required bool isTop}) => Win95Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(0, 0, w, h, c.face)
          ..rect(0, isTop ? h - 2 : 1, w, 1, isTop ? c.shadow : c.light)
          ..rect(0, isTop ? h - 1 : 0, w, 1, isTop ? c.darkShadow : c.face);
      },
      child: Padding(
        padding: EdgeInsets.only(
          left: edge.left + grid.size(8),
          top: (isTop ? edge.top : 0) + grid.size(6),
          right: edge.right + grid.size(8),
          bottom: (isTop ? 0 : edge.bottom) + grid.size(6),
        ),
        child: child,
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(
            color: c.isDark ? const Color(0xFF202022) : c.shadow,
          ),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            strip(
              isTop: true,
              Row(
                children: [
                  button(
                    words.closeButtonLabel,
                    Win95Icons.close,
                    details.close,
                  ),
                  SizedBox(width: grid.size(10)),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (image.title case final title?)
                            win95Label(
                              context,
                              Text(title),
                              style: theme.textTheme.body,
                              color: c.text,
                            ),
                          if (place.isNotEmpty)
                            win95Label(
                              context,
                              Text(place),
                              style: theme.textTheme.caption,
                              color: c.text,
                            ),
                        ],
                      ),
                    ),
                  ),
                  for (final action
                      in actionsBuilder?.call(context, details.index) ??
                          const <Widget>[]) ...[
                    SizedBox(width: grid.size(6)),
                    action,
                  ],
                  if (details.hasMouse) ...[
                    SizedBox(width: grid.size(6)),
                    button(
                      words.zoomOutTooltip,
                      Win95Icons.remove,
                      details.zoomOut,
                    ),
                    SizedBox(width: grid.size(2)),
                    button(words.zoomInTooltip, Win95Icons.add, details.zoomIn),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (details.hasMouse && wide && details.count > 1)
          for (final isNext in const [false, true])
            PositionedDirectional(
              start: isNext ? null : grid.size(14),
              end: isNext ? grid.size(14) : null,
              top: 0,
              bottom: 0,
              child: Win95Align(
                child: shown(
                  button(
                    isNext
                        ? words.nextImageTooltip
                        : words.previousImageTooltip,
                    isNext ? Win95Icons.next : Win95Icons.previous,
                    isNext ? details.next : details.previous,
                  ),
                ),
              ),
            ),
        if (details.count > 1)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: shown(
              strip(
                isTop: false,
                Center(heightFactor: 1, child: _Strip(details: details)),
              ),
            ),
          ),
      ],
    );
  }
}

// The small pictures at the foot, the open one always in sight.
class _Strip extends StatefulWidget {
  const _Strip({required this.details});

  final RawImageViewerDetails details;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final List<GlobalKey> _keys = [];

  @override
  void initState() {
    super.initState();
    _show();
  }

  @override
  void didUpdateWidget(_Strip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.details.index != widget.details.index) _show();
  }

  void _show() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final open = _keys[widget.details.index].currentContext;
    if (open != null) Scrollable.ensureVisible(open, alignment: .5).ignore();
  });

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    final details = widget.details;
    while (_keys.length < details.count) {
      _keys.add(GlobalKey());
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: win95Padding(
        context,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < details.count; i++) ...[
              if (i > 0) SizedBox(width: grid.size(8)),
              SizedBox(
                key: _keys[i],
                width: grid.size(60),
                height: grid.size(44),
                child: RawButton(
                  onPressed: () => details.goTo(i),
                  semanticLabel:
                      details.images[i].semanticLabel ??
                      details.images[i].title ??
                      RawWidgetsLocalizations.of(context)
                          .positionLabel(i + 1, details.count),
                  semanticSelected: i == details.index,
                  excludeSemantics: true,
                  builder: (context, states, _) => _Framed(
                    states: states,
                    isOpen: i == details.index,
                    child: details.thumbnail(i),
                  ),
                ),
              ),
            ],
          ],
        ),
        start: 4,
        top: 4,
        end: 4,
        bottom: 4,
      ),
    );
  }
}
