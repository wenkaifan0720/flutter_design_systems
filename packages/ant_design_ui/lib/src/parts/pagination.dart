import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Buttons for the pages of a long list, and for the previous and the next one.
///
/// Without space for all pages it leaves some out.
///
/// ```dart
/// AntPagination(
///   page: page,
///   pageCount: 12,
///   onChanged: (next) => setState(() => page = next),
/// )
/// ```
///
/// {@category Navigation}
class AntPagination extends StatelessWidget {
  /// Buttons for [pageCount] pages.
  const AntPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onChanged,
    this.size = AntSize.middle,
    this.semanticLabel,
    this.style,
  });

  /// The current page; the first is 0.
  final int page;

  /// The number of pages.
  final int pageCount;

  /// Called with the page to open; null disables it.
  final ValueChanged<int>? onChanged;

  /// The size of the buttons.
  final AntSize size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the buttons, over [AntThemeData.paginationStyle].
  ///
  /// Doesn't use `iconSize`, `padding`, `minimumSize` and `mouseCursor`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, AntTheme.of(context).paginationStyle];
    final part = AntPart(context, layers, const {}, size: size);
    final gap = part.size == AntSize.small ? 4.0 : part.metrics.xs;
    final figures = part.words;
    // The last page's number is the widest.
    final widest = TextPainter(
      text: TextSpan(
        text: words.formatDecimal(pageCount),
        style: figures.copyWith(fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final side = math.max(part.height, widest.height);
    final wide = math.max(side, widest.width + 14);
    widest.dispose();
    return LayoutBuilder(
      builder: (context, box) => RawPagination(
        page: page,
        count: pageCount,
        onChanged: onChanged,
        semanticLabel: semanticLabel,
        window: _windowFor(box.maxWidth, wide, side, gap),
        itemBuilder: (context, details) {
          final item = details.item;
          if (item.isGap) {
            return SizedBox(
              width: side,
              height: side,
              child: Center(
                child: Text(
                  '•••',
                  maxLines: 1,
                  softWrap: false,
                  style: part.type.base.copyWith(
                    color: part.colors.textQuaternary,
                    fontSize: 10,
                    letterSpacing: 2,
                    height: 1,
                  ),
                ),
              ),
            );
          }
          return _number(
            AntPart(context, layers, details.states, size: size),
            words.formatDecimal(item.first + 1),
            open: details.current,
            box: Size(wide, side),
          );
        },
        stepBuilder: (context, details) => _arrow(
          AntPart(context, layers, details.states, size: size),
          details.step,
          side,
        ),
        layoutBuilder: (context, parts) => Row(
          mainAxisSize: MainAxisSize.min,
          spacing: gap,
          children: [?parts.previous, ...parts.items, ?parts.next],
        ),
      ),
    );
  }

  AntFace _face(AntPart part) => AntFace(
    fill: part.isDisabled
        ? part.colors.fillSecondary.withValues(alpha: 0)
        : part.pick(
            part.colors.fillSecondary.withValues(alpha: 0),
            part.colors.fillSecondary,
            part.colors.fill,
          ),
    radius: part.radius,
  );

  Widget _number(
    AntPart part,
    String written, {
    required bool open,
    required Size box,
  }) {
    final c = part.colors;
    final off = part.isDisabled && onChanged == null;
    final tone = part.isHovered ? c.primary.hover : c.primary.base;
    return AntPressable(
      minSize: Size.zero,
      child: part.surface(
        !open
            ? _face(part)
            : AntFace(
                fill: off ? c.fill : c.container,
                line: off ? c.border : tone,
                radius: part.radius,
              ),
        child: SizedBox.fromSize(
          size: box,
          child: Center(
            child: Text(
              written,
              maxLines: 1,
              style: part.text(
                open
                    ? part.words.copyWith(fontWeight: FontWeight.w600)
                    : part.words,
                part.ink(
                  off
                      ? c.textQuaternary
                      : open
                      ? tone
                      : c.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _arrow(AntPart part, RawPageStep step, double side) => AntPressable(
    minSize: Size.zero,
    child: part.surface(
      _face(part),
      child: SizedBox.square(
        dimension: side,
        child: Center(
          child: AntIcon(
            step == RawPageStep.next
                ? AntIcons.rightOutlined
                : AntIcons.leftOutlined,
            size: part.type.small.fontSize,
            color: part.iconInk(part.inkOwn),
          ),
        ),
      ),
    ),
  );

  RawPageWindow _windowFor(double width, double wide, double side, double gap) {
    const windows = [
      RawPageWindow.from(_usual),
      RawPageWindow(),
      RawPageWindow(siblings: 0),
      RawPageWindow(siblings: 0, boundaries: 0),
      RawPageWindow.from(_openOnly),
    ];
    if (!width.isFinite) return windows.first;
    for (final window in windows) {
      final items = window.itemsFor(page, pageCount);
      var row = 2 * side + (items.length + 1) * gap;
      for (final item in items) {
        row += item.isGap ? side : wide;
      }
      if (row <= width) return window;
    }
    return windows.last;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('page', page))
      ..add(IntProperty('pageCount', pageCount))
      ..add(EnumProperty<AntSize>('size', size))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// Two pages at either side of the open one, five at the least, with the first
// and the last where they are far.
List<RawPageItem> _usual(int page, int count) {
  if (count <= 7) {
    return [for (var i = 0; i < count; i++) RawPageItem.page(i)];
  }
  final last = count - 1;
  final from = last - page <= 2 ? last - 4 : math.max(0, page - 2);
  final to = page <= 2 ? 4 : math.min(last, page + 2);
  return [
    if (from > 0) const RawPageItem.page(0),
    if (from > 1) RawPageItem.gap(1, from - 1),
    for (var i = from; i <= to; i++) RawPageItem.page(i),
    if (to < last - 1) RawPageItem.gap(to + 1, last - 1),
    if (to < last) RawPageItem.page(last),
  ];
}

List<RawPageItem> _openOnly(int page, int count) => [
  if (count > 0) RawPageItem.page(page),
];

/// Dots that show which of a few pages is open.
///
/// With [onPageChanged], a press on a dot opens its page.
///
/// ```dart
/// AntPageIndicator(
///   pageCount: 3,
///   page: page,
///   onPageChanged: (next) => pages.jumpToPage(next),
/// )
/// ```
///
/// {@category Navigation}
class AntPageIndicator extends StatelessWidget {
  /// A dot for each of [pageCount] pages. That of [page] is longer.
  const AntPageIndicator({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.onPicture = false,
    this.pageLabel,
    this.style,
  });

  /// The number of pages.
  final int pageCount;

  /// The current page; the first is 0.
  final int page;

  /// Called with the page of the pressed dot; when null, the dots only show the
  /// page.
  final ValueChanged<int>? onPageChanged;

  /// Whether it is over a picture. The dots are then white.
  final bool onPicture;

  /// The name of a dot for a screen reader; such as "Page 2 of 5" in the app's
  /// language when null.
  final String Function(int index, int count)? pageLabel;

  /// The style of the dots, over [AntThemeData.pageIndicatorStyle]. It can
  /// differ for [WidgetState.selected].
  ///
  /// Uses only `backgroundColor`, the border, `borderRadius`, `shadows` and
  /// `mouseCursor`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).pageIndicatorStyle];
    final change = onPageChanged;
    String label(int index) =>
        pageLabel?.call(index, pageCount) ??
        RawWidgetsLocalizations.of(context)
            .carouselSlideLabel(index, pageCount);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: change == null ? 3 : 0,
        children: [
          for (var index = 0; index < pageCount; index++)
            if (change == null)
              Semantics(
                label: label(index),
                selected: index == page,
                child: _dot(context, layers, const {}, open: index == page),
              )
            else
              RawButton(
                onPressed: () => change(index),
                semanticLabel: label(index),
                semanticSelected: index == page,
                mouseCursor: AntPart.cursor(layers),
                builder: (context, states, _) {
                  final reach = RawTapTargets.of(context).sizeOn();
                  // The room between two dots is part of them, so that a finger
                  // finds them.
                  return SizedBox(
                    height: reach.height,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: math.max(1.5, (reach.width - 13) / 2),
                      ),
                      child: Center(
                        widthFactor: 1,
                        child: _dot(
                          context,
                          layers,
                          states,
                          open: index == page,
                        ),
                      ),
                    ),
                  );
                },
              ),
        ],
      ),
    );
  }

  Widget _dot(
    BuildContext context,
    List<AntStyle?> layers,
    Set<WidgetState> states, {
    required bool open,
  }) {
    final part = AntPart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    const white = Color(0xFFFFFFFF);
    return AntSurface(
      face: part.face(
        AntFace(
          fill: open
              ? (onPicture ? white : c.primary.base)
              : onPicture
              ? white.withValues(alpha: 0.5)
              : part.isHovered
              ? c.textTertiary
              : c.textQuaternary,
          radius: 1,
        ),
      ),
      child: AnimatedContainer(
        duration: rawReduceMotionOf(context) ? Duration.zero : antSlow,
        curve: antEaseInOut,
        width: open ? 13 : 3,
        height: 3,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
