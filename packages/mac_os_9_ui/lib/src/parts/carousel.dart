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
import 'list.dart';
import 'page_dots.dart';

/// Turns the pages of a [MacOs9CarouselView].
///
/// {@category Lists}
typedef MacOs9CarouselController = RawCarouselController;

/// Pages side by side in a frame, with arrows and a dot for each below.
///
/// ```dart
/// MacOs9CarouselView(
///   height: 160,
///   semanticLabel: 'Pictures',
///   children: pictures,
/// )
/// ```
///
/// {@category Lists}
class MacOs9CarouselView extends StatelessWidget {
  /// Creates a frame for [children].
  const MacOs9CarouselView({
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
  final MacOs9CarouselController? controller;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Whether there are arrows and dots below.
  final bool showControls;

  /// The focus of the pages. The arrow keys turn them.
  final FocusNode? focusNode;

  /// Whether the pages take the focus when they appear.
  final bool autofocus;

  /// How it differs from the theme's [MacOs9ThemeData.carouselStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.carouselStyle], const {});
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
          final window = MacOs9Paint(
            painter: (canvas) => macOs9ListFrame(
              canvas,
              c,
              ground: look.backgroundColor ?? c.list,
            ),
            foregroundPainter: controls.focused
                ? (canvas) => macOs9FocusLines(
                    canvas,
                    0,
                    0,
                    canvas.width,
                    canvas.height,
                    c.focus,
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
        MacOs9IconButton(
          icon: const MacOs9Icon(MacOs9Icons.previous),
          semanticLabel: words.previousPageTooltip,
          onPressed: controls.previous,
        ),
        Flexible(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: MacOs9PageDots(
                pageCount: controls.count,
                page: controls.page,
                onPageChanged: pressable ? controls.goToPage : null,
              ),
            ),
          ),
        ),
        MacOs9IconButton(
          icon: const MacOs9Icon(MacOs9Icons.next),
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
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
