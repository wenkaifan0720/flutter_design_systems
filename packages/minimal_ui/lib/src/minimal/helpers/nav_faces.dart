/// The cells of a place in Minimal's navigation (a bar's tab, a rail's
/// cell, a sidebar's row), shared by the standalone bar, rail and sidebar
/// and by the app shell, which paints them for the states it hands over.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import 'slots.dart';
import 'styled.dart';
import '../theme.dart';
import 'cap_label.dart';
import 'face.dart';
import '../components/nav_item.dart';

/// The rail's cell side for [items] at the text size in force: the 56 px
/// cell, wider when a label's longest word outgrows it at a large text size
/// (up to half the window).
double minimalRailCellWidth(BuildContext context, List<MinimalNavItem> items) {
  const cell = 56.0;
  final t = context.minimalTheme;
  const fontSize = MinimalChromeMetrics.tabLabel;
  final scaler = MediaQuery.textScalerOf(context);
  var cellWidth = cell;
  if (scaler.scale(fontSize) > fontSize) {
    final caption = t.caption.copyWith(fontSize: fontSize).medium;
    for (final item in items) {
      for (final word
          in item.label?.split(RegExp(r'\s+')) ?? const <String>[]) {
        final wordWidth = TextPainter.computeWidth(
          text: TextSpan(text: word, style: caption),
          textScaler: scaler,
          textDirection: Directionality.of(context),
          maxLines: 1,
        ).ceilToDouble();
        if (wordWidth > cellWidth) cellWidth = wordWidth;
      }
    }
    cellWidth = cellWidth.clamp(
      cell,
      math.max(cell, MediaQuery.sizeOf(context).width / 2),
    );
  }
  return cellWidth;
}

/// A bar's tab: the 20 px glyph over its 10.5 px label, the text colour when
/// [selected], the quiet text colour otherwise, fading between them.
class MinimalTabCell extends StatelessWidget {
  /// The tab cell of [item].
  const MinimalTabCell({
    super.key,
    required this.item,
    required this.selected,
    this.styles = const [],
  });

  /// The place.
  final MinimalNavItem item;

  /// Whether it is the current place.
  final bool selected;

  /// The bar's styles, first winning: their `foreground`, `iconColor`,
  /// `iconSize` and `textStyle` for the place's state.
  final List<MinimalStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(styles, {if (selected) WidgetState.selected});
    final inkTo =
        so.foregroundColor ?? (selected ? t.foreground : t.mutedForeground);
    final label = item.label;
    return MinimalAnimatedBox(
      height: MinimalChromeMetrics.tabHeight,
      foregroundColor: inkTo,
      builder: (context, lerped) {
        final ink = lerped ?? inkTo;
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            minimalGlyph(
              item.icon,
              size: so.iconSize ?? MinimalChromeMetrics.tabIcon,
              color: so.iconColor ?? ink,
            ),
            if (label != null) ...[
              const SizedBox(height: MinimalChromeMetrics.tabLabelGap),
              // The control announces the label.
              ExcludeSemantics(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: so.text(
                    t.caption.medium.copyWith(
                      fontSize: MinimalChromeMetrics.tabLabel,
                      height: MinimalChromeMetrics.tabLabelLeading,
                    ),
                    ink,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// A rail's cell: the glyph over its label in a cell [width] wide and at
/// least 56 px tall, the label at medium weight when [selected].
class MinimalRailCell extends StatelessWidget {
  /// The rail cell of [item].
  const MinimalRailCell({
    super.key,
    required this.item,
    required this.selected,
    required this.width,
    this.styles = const [],
  });

  /// The place.
  final MinimalNavItem item;

  /// Whether it is the current place.
  final bool selected;

  /// The cell's width ([minimalRailCellWidth]).
  final double width;

  /// The rail's styles, first winning: their `foreground`, `iconColor`,
  /// `iconSize` and `textStyle` for the place's state.
  final List<MinimalStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(styles, {if (selected) WidgetState.selected});
    final inkTo =
        so.foregroundColor ?? (selected ? t.foreground : t.mutedForeground);
    final label = item.label;
    final caption = t.caption.copyWith(fontSize: MinimalChromeMetrics.tabLabel);
    return MinimalAnimatedBox(
      width: width,
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s8),
      foregroundColor: inkTo,
      builder: (context, lerped) {
        final ink = lerped ?? inkTo;
        return ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              minimalGlyph(
                item.icon,
                size: so.iconSize ?? MinimalChromeMetrics.tabIcon,
                color: so.iconColor ?? ink,
              ),
              if (label != null) ...[
                const SizedBox.square(
                  dimension: MinimalChromeMetrics.tabLabelGap,
                ),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: so.text(selected ? caption.medium : caption, ink),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// A sidebar's row: a 16 px glyph and the label on one line, a control
/// tall, the label at medium weight when [selected].
class MinimalSidebarRow extends StatelessWidget {
  /// The sidebar cell of [item].
  const MinimalSidebarRow({
    super.key,
    required this.item,
    required this.selected,
    this.styles = const [],
  });

  /// The place.
  final MinimalNavItem item;

  /// Whether it is the current place.
  final bool selected;

  /// The sidebar's styles, first winning: their `foreground`,
  /// `iconColor`, `iconSize` and `textStyle` for the place's state.
  final List<MinimalStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(styles, {if (selected) WidgetState.selected});
    final inkTo =
        so.foregroundColor ?? (selected ? t.foreground : t.mutedForeground);
    final label = item.label ?? item.semanticLabel ?? '';
    return MinimalAnimatedBox(
      height: t.density.height(MinimalChromeMetrics.control),
      padding: const EdgeInsets.symmetric(horizontal: MinimalSpacing.s8),
      foregroundColor: inkTo,
      builder: (context, lerped) {
        final ink = lerped ?? inkTo;
        return Row(
          children: [
            minimalGlyph(
              item.icon,
              size: so.iconSize ?? MinimalIconSize.i16,
              color: so.iconColor ?? ink,
            ),
            const SizedBox.square(dimension: MinimalSpacing.s8),
            Expanded(
              child: minimalCapLabel(
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: so.text(selected ? t.body.medium : t.body, ink),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A bar's tab; the same as [MinimalTabCell].
@Deprecated('Use MinimalTabCell. This was deprecated in minimal_ui 4.1.0.')
class MinimalTabFace extends MinimalTabCell {
  /// The tab cell of [item].
  const MinimalTabFace({
    super.key,
    required super.item,
    required super.selected,
    super.styles,
  });
}

/// A rail's cell; the same as [MinimalRailCell].
@Deprecated('Use MinimalRailCell. This was deprecated in minimal_ui 4.1.0.')
class MinimalRailFace extends MinimalRailCell {
  /// The rail cell of [item].
  const MinimalRailFace({
    super.key,
    required super.item,
    required super.selected,
    required super.width,
    super.styles,
  });
}

/// A sidebar's row; the same as [MinimalSidebarRow].
@Deprecated('Use MinimalSidebarRow. This was deprecated in minimal_ui 4.1.0.')
class MinimalSidebarFace extends MinimalSidebarRow {
  /// The sidebar row of [item].
  const MinimalSidebarFace({
    super.key,
    required super.item,
    required super.selected,
    super.styles,
  });
}
