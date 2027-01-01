/// Breadcrumbs and pagination.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons.dart';
import '../internal/tokens/behavior.g.dart' show ExpressiveButtonBehavior;
import '../spacing.dart';
import '../strings.dart';
import '../theme.dart';
import 'buttons.dart';
import 'icon_buttons.dart';
import 'menus.dart';
import '../parts/child_widgets.dart';
import '../parts/part_style.dart';
import '../component_themes.dart';

import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';

/// A step of an [ExpressiveBreadcrumb].
@immutable
class ExpressiveBreadcrumbItem {
  /// A step with [label].
  const ExpressiveBreadcrumbItem(this.label, {this.onPressed, this.icon});

  /// The label.
  final Widget label;

  /// Called when pressed. The last step can't be pressed.
  final VoidCallback? onPressed;

  /// An icon before the label; null for none.
  final Widget? icon;
}

/// The arrow between two steps.
class _Chevron extends StatelessWidget {
  const _Chevron({this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ExpressiveGlyph(
      RawGlyph.chevronEnd,
      size: ExpressiveSpacing.s20,
      color: color ?? context.expressiveTheme.colors.onSurfaceVariant,
    ),
  );
}

/// The path from the first page to the current one, with a button for each
/// page.
///
/// When there are more than [maxShown], or too little room, those in the middle
/// are in a menu.
///
/// ```dart
/// ExpressiveBreadcrumb(items: [ExpressiveBreadcrumbItem(const Text('Home'), onPressed: goHome), ExpressiveBreadcrumbItem(const Text('Orders'), onPressed: goOrders), const ExpressiveBreadcrumbItem(Text('#1042'))])
/// ```
class ExpressiveBreadcrumb extends StatelessWidget {
  /// A path with [items].
  const ExpressiveBreadcrumb({
    required this.items,
    this.maxShown = 4,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(maxShown >= 3);

  /// The steps, the current page last.
  final List<ExpressiveBreadcrumbItem> items;

  /// The most steps to show, at least 3.
  final int maxShown;

  /// The name for a screen reader; "Breadcrumbs" in the app's language when
  /// null.
  final String? semanticLabel;

  /// Its style, over [ExpressiveThemeData.breadcrumbTheme].
  ///
  /// The current page is `WidgetState.selected`, and `outline` is for the
  /// arrows. Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final t = context.expressiveTheme;
    final strings = ExpressiveLocalizations.of(context);
    final own = ExpressivePartStyle(
      t.breadcrumbTheme,
      style,
      const <WidgetState>{WidgetState.selected},
    );
    final steps = own.forParts;
    final chevron = own.outline;
    final last = items.length - 1;
    final scaler = MediaQuery.textScalerOf(context);
    double textWidth(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: own.text(t.type.labelLarge)),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    // A step's width: its words, a glyph and its gap, and the extra-small
    // button's sides (an ancestor never under a button's least width).
    double stepWidth(ExpressiveBreadcrumbItem item, {required bool current}) {
      final content =
          textWidth(expressiveChildText(item.label) ?? '') +
          (item.icon == null
              ? 0
              : ExpressiveSpacing.s20 + ExpressiveSpacing.s8) +
          ExpressiveSpacing.s24;
      return current
          ? content
          : math.max(ExpressiveButtonBehavior.minWidth, content);
    }

    // Shown with [shown] steps: the root, the fold (when any step folds)
    // and the last shown − 2 steps.
    ({
      List<ExpressiveBreadcrumbItem> folded,
      List<ExpressiveBreadcrumbItem> tail,
    })
    fold(int shown) {
      if (items.length <= shown) {
        return (
          folded: const <ExpressiveBreadcrumbItem>[],
          tail: items.skip(1).toList(),
        );
      }
      return (
        folded: items.sublist(1, items.length - (shown - 2)),
        tail: items.sublist(items.length - (shown - 2)),
      );
    }

    double widthOf(int shown) {
      final f = fold(shown);
      var width = stepWidth(items.first, current: last == 0);
      if (f.folded.isNotEmpty) {
        width += ExpressiveSpacing.s20 + ExpressiveSpacing.s48;
      }
      for (final item in f.tail) {
        width +=
            ExpressiveSpacing.s20 +
            stepWidth(item, current: identical(item, items[last]));
      }
      return width;
    }

    Widget step(ExpressiveBreadcrumbItem item, {required bool current}) {
      if (!current) {
        return ExpressiveTextButton(
          icon: item.icon,
          size: ExpressiveButtonSize.extraSmall,
          onPressed: item.onPressed,
          style: steps,
          child: item.label,
        );
      }
      final words = own.text(t.type.labelLarge, color: t.colors.onSurface);
      final color = words.color ?? t.colors.onSurface;
      return Semantics(
        label: expressiveChildText(item.label),
        selected: true,
        excludeSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: ExpressiveSpacing.s48),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: ExpressiveSpacing.s12,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: ExpressiveSpacing.s8,
              children: <Widget>[
                if (item.icon case final icon?)
                  expressivePlainIconChild(
                    icon,
                    size: ExpressiveSpacing.s20,
                    color: color,
                  ),
                expressiveTextChild(item.label, maxLines: 1, style: words),
              ],
            ),
          ),
        ),
      );
    }

    Widget more(List<ExpressiveBreadcrumbItem> folded) => Builder(
      builder: (context) => ExpressiveIconButton(
        const Icon(ExpressiveSymbols.moreHoriz),
        size: ExpressiveIconButtonSize.extraSmall,
        semanticLabel: strings.moreBreadcrumbs,
        onPressed: () {
          final box = context.findRenderObject()! as RenderBox;
          showExpressiveMenu(
            context,
            anchor: box.localToGlobal(Offset.zero) & box.size,
            entries: <ExpressiveMenuEntry>[
              for (final item in folded)
                ExpressiveMenuItem(
                  item.label,
                  icon: item.icon,
                  onPressed: item.onPressed,
                ),
            ],
          );
        },
      ),
    );

    Widget trail(int shown) {
      final f = fold(shown);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          step(items.first, current: last == 0),
          if (f.folded.isNotEmpty) ...<Widget>[
            _Chevron(color: chevron),
            more(f.folded),
          ],
          for (final item in f.tail) ...<Widget>[
            _Chevron(color: chevron),
            step(item, current: identical(item, items[last])),
          ],
        ],
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel ?? strings.breadcrumbs,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // The most steps that fit, no more than maxShown, no fewer than 3.
          var shown = math.min(maxShown, items.length);
          while (shown > 3 && widthOf(shown) > constraints.maxWidth) {
            shown--;
          }
          // Scrolled from its end, so a trail too wide keeps the current
          // page in view; one that fits stands at its start, where a reversed
          // scroll would push it to the end of its space.
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: constraints.hasBoundedWidth
                ? ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: 1,
                      child: trail(shown),
                    ),
                  )
                : trail(shown),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveBreadcrumbItem>('items', items))
      ..add(IntProperty('maxShown', maxShown, defaultValue: 4))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Buttons for the pages of a long list, and for the previous and the next one.
///
/// Without room for all pages it leaves some out.
///
/// ```dart
/// ExpressivePagination(page: page, pageCount: 12, onChanged: (p) => setState(() => page = p))
/// ```
class ExpressivePagination extends StatelessWidget {
  /// Buttons for [pageCount] pages.
  const ExpressivePagination({
    required this.page,
    required this.pageCount,
    required this.onChanged,
    this.siblings = 1,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(pageCount >= 1),
       assert(page >= 1 && page <= pageCount),
       assert(siblings >= 0);

  /// The current page, counted from 1.
  final int page;

  /// The number of pages.
  final int pageCount;

  /// Called with the page to open.
  final ValueChanged<int> onChanged;

  /// How many pages it shows on each side of the current one.
  final int siblings;

  /// The name for a screen reader; "Pagination" in the app's language when
  /// null.
  final String? semanticLabel;

  /// Its style, over [ExpressiveThemeData.paginationTheme].
  ///
  /// The current page is `WidgetState.selected`. Also uses `mouseCursor` and
  /// `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The pages that are shown; null where some are left out.
  List<int?> get pages {
    final shown = <int>{
      1,
      pageCount,
      for (var p = page - siblings; p <= page + siblings; p++)
        if (p >= 1 && p <= pageCount) p,
    };
    // A fold that would hide a single page shows that page instead.
    final sorted = shown.toList()..sort();
    final out = <int?>[];
    for (final p in sorted) {
      if (out.isNotEmpty && out.last != null) {
        final gap = p - out.last!;
        if (gap == 2) {
          out.add(p - 1);
        } else if (gap > 2) {
          out.add(null);
        }
      }
      out.add(p);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final strings = ExpressiveLocalizations.of(context);
    final own = ExpressivePartStyle(t.paginationTheme, style);
    final buttons = own.forParts;
    // The pages' 32dp height, so the row shows one height on hover and
    // press (its target stays the minimum size). The chevrons mirror themselves right to
    // left.
    Widget arrow(RawGlyph glyph, String label, int to) => ExpressiveIconButton(
      ExpressiveGlyph(glyph),
      size: ExpressiveIconButtonSize.extraSmall,
      semanticLabel: label,
      onPressed: to < 1 || to > pageCount ? null : () => onChanged(to),
      style: buttons,
    );
    final previous = arrow(
      RawGlyph.chevronStart,
      strings.previousPage,
      page - 1,
    );
    final next = arrow(RawGlyph.chevronEnd, strings.nextPage, page + 1);
    final shown = pages;
    final ellipsis = ExcludeSemantics(
      child: SizedBox(
        width: ExpressiveSpacing.s24,
        child: Text(
          '…',
          textAlign: TextAlign.center,
          style: t.type.bodyMedium.copyWith(color: t.colors.onSurfaceVariant),
        ),
      ),
    );

    final digits = RawWidgetsLocalizations.of(context);
    Widget number(int p) {
      final label = digits.formatDecimal(p);
      final current = p == page;
      // The current page says so in its name ("Page 5 of 12"); the others
      // name the page they go to.
      return _PageButton(
        key: ValueKey(p),
        builder: (context, focusNode) => current
            ? ExpressiveFilledButton.tonal(
                size: ExpressiveButtonSize.extraSmall,
                focusNode: focusNode,
                semanticLabel: strings.pageOf(p, pageCount),
                onPressed: () {},
                style: own.forPartsIn(const <WidgetState>{
                  WidgetState.selected,
                }),
                child: Text(label),
              )
            : ExpressiveTextButton(
                size: ExpressiveButtonSize.extraSmall,
                focusNode: focusNode,
                semanticLabel: strings.goToPage(p),
                onPressed: () => onChanged(p),
                style: buttons,
                child: Text(label),
              ),
      );
    }

    // Leave room for the focus outline between adjacent page buttons.
    const gap = ExpressiveSpacing.s8;
    final full = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: <Widget>[
        previous,
        for (final p in shown) p == null ? ellipsis : number(p),
        next,
      ],
    );
    final compact = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        previous,
        Flexible(
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: ExpressiveSpacing.s8,
            ),
            child: Text(
              strings.pageOf(page, pageCount),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: own.text(t.type.bodyMedium, color: t.colors.onSurface),
            ),
          ),
        ),
        next,
      ],
    );
    // The row of pages when it fits (each page button its label plus the
    // extra-small button's sides, never under a button's 58dp least width;
    // each arrow its touch target, each ellipsis 24dp, the gaps, a margin for the
    // type's rounding); the page count otherwise.
    final labelStyle = own.text(t.type.labelLarge);
    final scaler = MediaQuery.textScalerOf(context);
    double labelWidth(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: labelStyle),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final needed =
        ExpressiveSpacing.s48 * 2 +
        ExpressiveSpacing.s24 +
        gap * (shown.length + 1) +
        <double>[
          for (final p in shown)
            p == null
                ? ExpressiveSpacing.s24
                : math.max(
                    ExpressiveButtonBehavior.minWidth,
                    labelWidth(digits.formatDecimal(p)) +
                        ExpressiveButtonBehavior.extraSmallContentPaddingStart +
                        ExpressiveButtonBehavior.extraSmallContentPaddingEnd,
                  ),
        ].fold(0.0, (a, b) => a + b);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel ?? strings.pagination,
      child: LayoutBuilder(
        builder: (context, constraints) =>
            needed <= constraints.maxWidth ? full : compact,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('page', page))
      ..add(IntProperty('pageCount', pageCount))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(IntProperty('siblings', siblings, defaultValue: 1))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A page's button, which keeps the focus as it becomes the current page's.
class _PageButton extends StatefulWidget {
  const _PageButton({super.key, required this.builder});

  final Widget Function(BuildContext context, FocusNode focusNode) builder;

  @override
  State<_PageButton> createState() => _PageButtonState();
}

class _PageButtonState extends State<_PageButton> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _focusNode);
}
