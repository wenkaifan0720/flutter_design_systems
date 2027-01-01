import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/glyph_slot.dart';
import '../../parts/link_target.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';
import '../link/link.dart';

/// Links to the pages of a long list: the previous and the next page, and the
/// numbers between them.
///
/// ```dart
/// CivicPagination(
///   pageCount: 12,
///   selectedIndex: page,
///   onPageChanged: (index) => setState(() => page = index),
///   urlOf: (index) => Uri.parse('/streets?page=${index + 1}'),
/// )
/// ```
class CivicPagination extends StatelessWidget {
  /// Links to [pageCount] pages.
  const CivicPagination({
    super.key,
    required this.pageCount,
    required this.selectedIndex,
    required this.onPageChanged,
    this.urlOf,
    this.previousLabel,
    this.nextLabel,
    this.style,
  }) : assert(pageCount > 0),
       assert(selectedIndex >= 0 && selectedIndex < pageCount);

  /// The number of pages.
  final int pageCount;

  /// The index of the current page. The first is 0.
  final int selectedIndex;

  /// Called with the index of the page to show; null disables it.
  final ValueChanged<int>? onPageChanged;

  /// The address of a page, such as `(i) => Uri.parse('/streets?page=${i +
  /// 1}')`. It makes the numbers links for the browser and a screen reader;
  /// without it they are buttons.
  final Uri Function(int index)? urlOf;

  /// The label of the link back; "Previous page" in the app's language when
  /// null.
  final String? previousLabel;

  /// The label of the link forward; "Next page" in the app's language when
  /// null.
  final String? nextLabel;

  /// The style of the numbers, over [CivicThemeData.paginationStyle]. The other
  /// two links use [CivicThemeData.linkStyle].
  ///
  /// Uses only `fill`, `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
  final CivicStyle? style;

  /// The pages to show; null for a gap.
  static List<int?> _pagesFor(int count, int selected, {int around = 1}) {
    final shown = <int>{
      0,
      count - 1,
      for (var i = selected - around; i <= selected + around; i++)
        if (i >= 0 && i < count) i,
    }.toList()..sort();
    final out = <int?>[];
    for (final (n, page) in shown.indexed) {
      if (n > 0) {
        final gap = page - shown[n - 1];
        // A fold over one page would hide what fits in its place.
        if (gap == 2) out.add(page - 1);
        if (gap > 2) out.add(null);
      }
      out.add(page);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final words = RawWidgetsLocalizations.of(context);
    final go = onPageChanged;
    Widget arrow(RawGlyph glyph) =>
        CivicGlyph(glyph, size: _arrow, applyTextScaling: true);
    final previous = selectedIndex > 0
        ? CivicLink.quiet(
            onPressed: go == null ? null : () => go(selectedIndex - 1),
            url: go == null ? null : urlOf?.call(selectedIndex - 1),
            textStyle: context.civicText.label.copyWith(color: t.action),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CivicSpacing.s4,
              children: [
                arrow(RawGlyph.chevronStart),
                // Under large text the words wrap beside the arrow.
                Flexible(
                  child: Text(previousLabel ?? words.previousPageTooltip),
                ),
              ],
            ),
          )
        : null;
    final next = selectedIndex < pageCount - 1
        ? CivicLink.quiet(
            onPressed: go == null ? null : () => go(selectedIndex + 1),
            url: go == null ? null : urlOf?.call(selectedIndex + 1),
            textStyle: context.civicText.label.copyWith(color: t.action),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CivicSpacing.s4,
              children: [
                Flexible(child: Text(nextLabel ?? words.nextPageTooltip)),
                arrow(RawGlyph.chevronEnd),
              ],
            ),
          )
        : null;
    // A link keeps the focus bar's room under its words; as much over them
    // stands its words level with the numbers'.
    Widget level(Widget link) => Padding(
      padding: const EdgeInsets.only(top: CivicMetrics.bar),
      child: link,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      // The links and numbers stand 8 apart face to face, their targets
      // reaching into the room between (ui_core's RawChipGroup).
      child: RawChipGroup(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: CivicSpacing.s8,
        runSpacing: CivicSpacing.s8,
        children: [
          if (previous != null) level(previous),
          for (final page in _pagesFor(pageCount, selectedIndex, around: 1))
            if (page == null)
              ExcludeSemantics(
                child: SizedBox(
                  width: CivicSpacing.s24,
                  child: Text(
                    '…',
                    textAlign: TextAlign.center,
                    style: context.civicText.label,
                  ),
                ),
              )
            else
              _PageNumber(
                key: ValueKey(page),
                number: page + 1,
                semanticLabel: words.positionLabel(page + 1, pageCount),
                selected: page == selectedIndex,
                onPressed: go == null ? null : () => go(page),
                url: urlOf?.call(page),
                style: style,
              ),
          if (next != null) level(next),
        ],
      ),
    );
  }

  static const double _arrow = 20;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      )
      ..add(StringProperty('previousLabel', previousLabel, defaultValue: null))
      ..add(StringProperty('nextLabel', nextLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// The number of a page.
class _PageNumber extends StatelessWidget {
  const _PageNumber({
    super.key,
    required this.number,
    required this.semanticLabel,
    required this.selected,
    required this.onPressed,
    required this.url,
    required this.style,
  });

  final int number;
  final String semanticLabel;
  final bool selected;
  final VoidCallback? onPressed;
  final Uri? url;
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final styles = [style, t.paginationStyle];
    final text = context.civicText.copyWith(
      label: context.civicText.label.merge(
        RawStyleOf(styles, const {}).textStyle,
      ),
    );
    // A page's square: the control height each way, or an app's size.
    final rest = RawStyleOf(styles, const {});
    Widget square({required Color fill, required Widget child}) => ColoredBox(
      color: fill,
      child: ConstrainedBox(
        constraints: civicAsksSize(rest)
            ? civicAskedBox(rest, own: Size.square(t.controlHeight))
            : BoxConstraints(
                minWidth: t.controlHeight,
                minHeight: t.controlHeight,
              ),
        child: Padding(
          padding:
              rest.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(horizontal: CivicSpacing.s8),
          child: Center(widthFactor: 1, heightFactor: 1, child: child),
        ),
      ),
    );
    final address = url;
    // The page shown goes nowhere when pressed, and keeps the focus of the key
    // that opened it.
    final pressed = selected && onPressed != null ? () {} : onPressed;
    final shown = RawStyleOf(styles, const {WidgetState.selected});
    Widget face(VoidCallback? onPressed, {required bool link}) =>
        RawTapTargetPadding(
          minSize: civicTapTarget(context, RawStyleOf(styles, const {})),
          child: RawButton(
            onPressed: onPressed,
            // A link to its page when it has an address; else a button.
            role: link
                ? RawButtonRole.link
                : onPressed != null
                ? RawButtonRole.button
                : RawButtonRole.none,
            semanticLabel: semanticLabel,
            semanticSelected: selected ? true : null,
            excludeSemantics: true,
            mouseCursor: onPressed == null || selected
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click,
            builder: (context, states, _) {
              final disabled = states.contains(WidgetState.disabled);
              // A page's number is a link: a pointer over it thickens its
              // line and deepens its colour, a press takes it to the ink.
              final held = !selected && states.contains(WidgetState.pressed)
                  ? 1.0
                  : 0.0;
              final touched =
                  held == 1 ||
                  !selected && states.contains(WidgetState.hovered);
              return CivicSpringValue(
                value: touched ? 1 : 0,
                role: CivicMotionRole.press,
                builder: (context, press, _) => CivicSpringValue(
                  value: states.contains(WidgetState.focused) ? 1 : 0,
                  role: CivicMotionRole.focus,
                  effects: true,
                  builder: (context, focus, _) {
                    final so = RawStyleOf(styles, states);
                    final deep = Color.lerp(
                      so.foregroundColor ?? t.action,
                      t.textPrimary,
                      0.45 * press.clamp(0.0, 1.0) + 0.55 * held,
                    )!;
                    final ink = selected
                        ? Color.lerp(
                            shown.foregroundColor ?? t.onAction,
                            t.onFocus,
                            focus,
                          )!
                        : disabled
                        ? so.foregroundColor ?? t.textDisabled
                        : Color.lerp(deep, t.onFocus, focus)!;
                    return CustomPaint(
                      painter: CivicSurfacePainter(
                        fill: selected
                            ? shown.backgroundColor ?? t.action
                            : t.focus.withValues(alpha: 0),
                        edgeColor: t.onFocus,
                        edgeHeight: 0,
                        press: 0,
                        focus: focus,
                        focusColor: t.focus,
                        barColor: t.focusBar,
                      ),
                      child: square(
                        fill: t.focus.withValues(alpha: 0),
                        child: Text(
                          RawWidgetsLocalizations.of(context)
                              .formatDecimal(number),
                          style: text.label.copyWith(
                            color: ink,
                            decoration: disabled || selected
                                ? TextDecoration.none
                                : TextDecoration.underline,
                            // Under the focus the ink bar is the one line:
                            // the underline fades as the plate comes, as a
                            // link's does.
                            decorationColor: disabled
                                ? ink
                                : Color.lerp(
                                    t.underline.colorAt(deep, press),
                                    t.onFocus.withValues(alpha: 0),
                                    focus,
                                  ),
                            decorationThickness: t.underline.thicknessAt(press),
                            decorationStyle: t.underline.style,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        );
    if (address == null || pressed == null || selected) {
      return face(pressed, link: false);
    }
    return CivicLinkTarget(
      url: address,
      onPressed: pressed,
      builder: (context, press) => face(press, link: true),
    );
  }
}
