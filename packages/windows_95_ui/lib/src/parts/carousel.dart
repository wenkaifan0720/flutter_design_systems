import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'icon.dart';
import 'icon_button.dart';
import 'page_dots.dart';

/// Turns the pages of a [Win95CarouselView].
///
/// {@category Lists}
typedef Win95CarouselController = RawCarouselController;

/// Pages side by side in a frame, with arrows and a dot for each below.
///
/// ```dart
/// Win95CarouselView(
///   height: 160,
///   semanticLabel: 'Pictures',
///   children: pictures,
/// )
/// ```
///
/// {@category Lists}
class Win95CarouselView extends StatelessWidget {
  /// Creates a frame for [children].
  const Win95CarouselView({
    super.key,
    required this.children,
    this.height,
    this.viewportFraction = 1,
    this.loop = false,
    this.autoplay,
    this.initialPage = 0,
    this.onPageChanged,
    this.controller,
    this.semanticLabel,
    this.showControls = true,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The pages.
  final List<Widget> children;

  /// The height of a page. Without it, the frame fills the height it gets, or
  /// is 180 high where there is no end to it.
  final double? height;

  /// How much of the frame a page fills. With less than 1 its neighbours show.
  final double viewportFraction;

  /// Whether the first page follows the last.
  final bool loop;

  /// The time after which the next page comes by itself.
  final Duration? autoplay;

  /// The page that shows first.
  final int initialPage;

  /// Called with the page that shows.
  final ValueChanged<int>? onPageChanged;

  /// Turns the pages from elsewhere.
  final Win95CarouselController? controller;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Whether there are arrows and dots below.
  final bool showControls;

  /// The focus of the pages. The arrow keys turn them.
  final FocusNode? focusNode;

  /// Whether the pages take the focus when they appear.
  final bool autofocus;

  /// How it differs from the theme's [Win95ThemeData.carouselStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.carouselStyle], const {});
    return RawCarousel(
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
      controller: controller,
      initialPage: initialPage,
      viewportFraction: viewportFraction,
      loop: loop,
      autoplayInterval: autoplay,
      onPageChanged: onPageChanged,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      slidePadding: EdgeInsets.symmetric(
        horizontal: viewportFraction < 1 ? grid.size(4) : 0,
      ),
      layoutBuilder: (context, pages, controls) => LayoutBuilder(
        builder: (context, room) {
          final tall = height ?? (room.hasBoundedHeight ? null : 180.0);
          final window = Win95Paint(
            painter: (canvas) => win95ListFrame(
              canvas,
              c,
              ground: look.backgroundColor ?? c.field,
            ),
            foregroundPainter: controls.focused
                ? (canvas) => win95FocusDots(
                    canvas,
                    c,
                    3,
                    3,
                    canvas.width - 6,
                    canvas.height - 6,
                  )
                : null,
            child: Padding(padding: EdgeInsets.all(grid.size(2)), child: pages),
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (tall == null)
                Expanded(child: window)
              else
                SizedBox(height: math.max(0, tall), child: window),
              if (showControls) ...[
                SizedBox(height: grid.size(6)),
                _controls(context, controls, room.maxWidth),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _controls(
    BuildContext context,
    RawCarouselDetails controls,
    double width,
  ) {
    final words = RawWidgetsLocalizations.of(context);
    final target = RawTapTargets.of(context).sizeOn().width;
    final pressable = controls.count * math.max(18, target) <= width - 2 * 60;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Win95IconButton(
          icon: const Win95Icon(Win95Icons.previous),
          semanticLabel: words.previousPageTooltip,
          onPressed: controls.previous,
        ),
        Flexible(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Win95PageDots(
                pageCount: controls.count,
                page: controls.page,
                onPageChanged: pressable ? controls.goToPage : null,
              ),
            ),
          ),
        ),
        Win95IconButton(
          icon: const Win95Icon(Win95Icons.next),
          semanticLabel: words.nextPageTooltip,
          onPressed: controls.next,
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pages', children.length))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(
        DoubleProperty('viewportFraction', viewportFraction, defaultValue: 1),
      )
      ..add(FlagProperty('loop', value: loop, ifTrue: 'loops'))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
