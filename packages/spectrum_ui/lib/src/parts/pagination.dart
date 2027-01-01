import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Buttons for the pages of a long list, and for the previous and the next one.
///
/// Without space for all pages it leaves some out.
///
/// ```dart
/// SpectrumPagination(
///   page: page,
///   pageCount: 12,
///   onChanged: (next) => setState(() => page = next),
/// )
/// ```
///
/// {@category Navigation}
class SpectrumPagination extends StatelessWidget {
  /// Buttons for [pageCount] pages.
  const SpectrumPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The current page; the first is 0.
  final int page;

  /// The number of pages.
  final int pageCount;

  /// Called with the page to open; null disables it.
  final ValueChanged<int>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.paginationStyle].
  ///
  /// Doesn't use `iconSize`, `padding`, `minimumSize` and `mouseCursor`.
  final SpectrumStyle? style;

  // As between Spectrum's own buttons in a row: the ring round one keeps off the
  // next.
  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, SpectrumTheme.of(context).paginationStyle];
    final part = SpectrumPart(context, layers, const {});
    final figures = spectrumWeight(
      part.words,
      500,
    ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    // The last page's number is the widest, as the figures are all as wide.
    final widest = TextPainter(
      text: TextSpan(text: words.formatDecimal(pageCount), style: figures),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = part.height;
    final wide = math.max(height, widest.width + 18);
    final tall = math.max(height, widest.height + 8);
    widest.dispose();
    return LayoutBuilder(
      builder: (context, box) => RawPagination(
        page: page,
        count: pageCount,
        onChanged: onChanged,
        semanticLabel: semanticLabel,
        window: _windowFor(box.maxWidth, wide, tall),
        itemBuilder: (context, details) {
          final item = details.item;
          if (item.isGap) {
            return SizedBox(
              width: height,
              height: tall,
              child: Center(
                child: Text(
                  '…',
                  style: figures.copyWith(color: part.colors.subdued),
                ),
              ),
            );
          }
          return _number(
            SpectrumPart(context, layers, details.states),
            figures,
            words.formatDecimal(item.first + 1),
            open: details.current,
            size: Size(wide, tall),
          );
        },
        stepBuilder: (context, details) => _arrow(
          SpectrumPart(context, layers, details.states),
          details.step,
          tall,
        ),
        layoutBuilder: (context, parts) => Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _gap,
          children: [?parts.previous, ...parts.items, ?parts.next],
        ),
      ),
    );
  }

  Widget _number(
    SpectrumPart part,
    TextStyle figures,
    String written, {
    required bool open,
    required Size size,
  }) {
    final c = part.colors;
    final over = part.isActive, off = part.isDisabled;
    return SpectrumPressable(
      minSize: Size.zero,
      child: part.surface(
        SpectrumFace(
          fill: open
              ? off
                    ? c.gray[100]
                    : over
                    ? c.heading
                    : c.body
              : c.gray[part.isPressed ? 200 : 100].withValues(
                  alpha: part.isActive ? null : 0,
                ),
          radius: part.corners.control,
        ),
        child: SizedBox.fromSize(
          size: size,
          child: Center(
            child: SpectrumWords(
              maxLines: 1,
              style: part.text(
                figures,
                part.ink(
                  off
                      ? c.disabled
                      : open
                      ? c.gray[25]
                      : over
                      ? c.body
                      : c.subdued,
                ),
              ),
              child: Text(written),
            ),
          ),
        ),
      ),
    );
  }

  Widget _arrow(SpectrumPart part, RawPageStep step, double size) =>
      SpectrumPressable(
        minSize: Size.zero,
        child: part.surface(
          SpectrumFace(
            fill: part.colors.gray[100].withValues(
              alpha: part.isActive ? null : 0,
            ),
            radius: part.corners.control,
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: SpectrumIcon(
                step == RawPageStep.next
                    ? SpectrumIcons.chevronRight
                    : SpectrumIcons.chevronLeft,
                size: part.line,
                color: part.iconInk(
                  part.isDisabled
                      ? part.colors.disabled
                      : part.isActive
                      ? part.colors.body
                      : part.colors.subdued,
                ),
              ),
            ),
          ),
        ),
      );

  RawPageWindow _windowFor(double width, double wide, double tall) {
    const windows = [
      RawPageWindow(),
      RawPageWindow(siblings: 0),
      RawPageWindow(siblings: 0, boundaries: 0),
      RawPageWindow.from(_openOnly),
    ];
    if (!width.isFinite) return windows.first;
    for (final window in windows) {
      final items = window.itemsFor(page, pageCount);
      var row = 2 * tall + (items.length + 1) * _gap;
      for (final item in items) {
        row += item.isGap ? tall : wide;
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
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

List<RawPageItem> _openOnly(int page, int count) => [
  if (count > 0) RawPageItem.page(page),
];

/// Dots that show which of a few pages is the current one.
///
/// ```dart
/// SpectrumPageDots(
///   pageCount: 3,
///   page: page,
///   onPageChanged: (next) => pages.jumpToPage(next),
/// )
/// ```
///
/// {@category Navigation}
class SpectrumPageDots extends StatelessWidget {
  /// Dots for [pageCount] pages.
  const SpectrumPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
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

  /// The name of a dot for a screen reader; such as "Page 2 of 5" in the app's
  /// language when null.
  final String Function(int index, int count)? pageLabel;

  /// Its style, over [SpectrumThemeData.pageDotsStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `borderRadius`,
  /// `shadows` and `mouseCursor`.
  final SpectrumStyle? style;

  static const double _size = 8;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).pageDotsStyle];
    final change = onPageChanged;
    final reach = change == null
        ? const Size(18, 24)
        : RawTapTargets.of(context).sizeOn();
    String label(int index) =>
        pageLabel?.call(index, pageCount) ??
        RawWidgetsLocalizations.of(context)
            .carouselSlideLabel(index, pageCount);
    // The room between two dots is part of them, so that a finger finds them;
    // it is the same between any two.
    final beside = (math.max(18, reach.width) - _size) / 2;
    Widget cell(int index, Set<WidgetState> states) => Padding(
      padding: EdgeInsets.symmetric(
        horizontal: beside,
        vertical: (reach.height - _size) / 2,
      ),
      child: _dot(context, layers, states, open: index == page),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < pageCount; index++)
            if (change == null)
              Semantics(
                label: label(index),
                selected: index == page,
                child: cell(index, const {}),
              )
            else
              RawButton(
                onPressed: () => change(index),
                semanticLabel: label(index),
                semanticSelected: index == page,
                mouseCursor: SpectrumPart.cursor(layers),
                builder: (context, states, _) => cell(index, states),
              ),
        ],
      ),
    );
  }

  Widget _dot(
    BuildContext context,
    List<SpectrumStyle?> layers,
    Set<WidgetState> states, {
    required bool open,
  }) {
    final part = SpectrumPart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    return SpectrumSurface(
      face: part.face(
        SpectrumFace(
          fill: open ? c.body : c.gray[part.isActive ? 600 : 500],
          radius: _size / 2,
        ),
      ),
      child: AnimatedContainer(
        duration: RawMotionScope.of(context) == RawMotionMode.full
            ? const Duration(milliseconds: 300)
            : Duration.zero,
        curve: spectrumEase,
        width: _size,
        height: _size,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
