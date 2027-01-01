/// The panel that a menu, a list and a popover share, and the row of a menu.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../display.dart' show CarbonSpinner;
import '../icons.dart';
import '../layer.dart';
import '../popovers.dart' show CarbonMenuItem;
import '../theme.dart';
import 'choice_faces.dart';
import 'styled.dart';
import 'words.dart';

/// The least width of a menu.
const double carbonMenuMinWidth = 160;

/// The greatest width of a menu at the normal text size.
const double carbonMenuMaxWidth = 288;

/// The height an open list can have when [available] is free: at most the `maximumSize` of [menu], or [own] without
/// one, and never less than 120.
double carbonMenuHeight(
  RawStyleOf menu,
  double available, [
  double own = 360,
]) => math.max(120, math.min(available, menu.maximumSize?.height ?? own));

/// A panel with a shadow, over the page. When [child] is higher than [maxHeight] it scrolls.
class CarbonPanel extends StatelessWidget {
  /// A panel around [child].
  const CarbonPanel({
    super.key,
    required this.child,
    this.maxHeight,
    this.padding = const EdgeInsets.symmetric(
      vertical: CarbonSpacing.spacing02,
    ),
    this.style,
  });

  /// What it shows.
  final Widget child;

  /// Its greatest height; null for no limit.
  final double? maxHeight;

  /// The space inside.
  final EdgeInsetsGeometry padding;

  /// Its style, already resolved.
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = style ?? const RawStyleOf([], {});
    final body = Padding(padding: padding, child: child);
    final tallest = maxHeight;
    return carbonSized(
      layered,
      CarbonFrame(
        decoration: carbonStyledDecoration(
          theme,
          layered,
          // Carbon's `$layer` under a floating menu, on its one shadow.
          CarbonDecoration(
            fill: c.layer01,
            edge: c.layer01,
            shadows: c.dropShadow,
          ),
          corners: const RawCorners.all(RawCorner.none),
          size: const Size(240, 200),
        ),
        child: tallest == null
            ? body
            : ConstrainedBox(
                constraints: BoxConstraints(maxHeight: tallest),
                child: SingleChildScrollView(child: body),
              ),
      ),
    );
  }
}

/// The animation of a panel that opens.
class CarbonPanelReveal extends StatelessWidget {
  /// [child] opening with [animation].
  const CarbonPanelReveal({
    super.key,
    required this.animation,
    required this.child,
    this.below = true,
  });

  /// How far it is open, from 0 to 1.
  final Animation<double> animation;

  /// What opens.
  final Widget child;

  /// Whether it is below what opened it, and not above.
  final bool below;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = animation.value.clamp(0.0, 1.0);
      return Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * (below ? -6 : 6)),
          child: child,
        ),
      );
    },
  );
}

/// A row of a menu or a list, with an icon, a text and something at its end.
class CarbonMenuRow extends StatelessWidget {
  /// A row labelled [label].
  const CarbonMenuRow({
    super.key,
    required this.label,
    this.enabled = true,
    this.highlighted = false,
    this.hovered = false,
    this.focused = false,
    this.isOption = false,
    this.selected = false,
    this.hasCheckbox = false,
    this.checked,
    this.isDestructiveAction = false,
    this.divider = false,
    this.leading,
    this.trailing,
    this.content,
    this.styles = const [],
  });

  /// Its label.
  final String label;

  /// What it shows in place of [label].
  final Widget? content;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether it is the row that Enter or a press chooses.
  final bool highlighted;

  /// Whether only the mouse is over it while another row is [highlighted].
  final bool hovered;

  /// Whether it has the focus of the keyboard.
  final bool focused;

  /// Whether it is an option in the list of a field, and not an item of a menu.
  final bool isOption;

  /// Whether it is the chosen option: it has a checkmark at its end.
  final bool selected;

  /// Whether several can be [selected]: it has a checkbox at its start in place
  /// of the checkmark.
  final bool hasCheckbox;

  /// Whether it is checked, in a menu with choices; null in a menu without them.
  final bool? checked;

  /// Whether it deletes something: it is red under the mouse.
  final bool isDestructiveAction;

  /// Whether there is a line above it.
  final bool divider;

  /// Something before the label, such as an icon.
  final Widget? leading;

  /// Something after the label, such as a shortcut.
  final Widget? trailing;

  /// The styles of the menu, the first over the last.
  final List<RawStyle?> styles;

  // As a [CarbonCheckbox].
  Widget _box(BuildContext context, CarbonThemeData theme) {
    final c = theme.colors;
    return SizedBox.square(
      dimension: CarbonMetrics.of(context).checkSide,
      child: CarbonFrame(
        decoration: CarbonDecoration(
          fill: selected ? (enabled ? c.iconPrimary : c.iconDisabled) : null,
          edge: selected
              ? null
              : enabled
              ? c.iconPrimary
              : c.iconDisabled,
          radii: BorderRadiusDirectional.circular(
            math.min(theme.shapes.corners.extraSmall, 5),
          ),
        ),
        child: CarbonChoiceTick(value: selected, color: c.iconInverse),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (highlighted || hovered) WidgetState.hovered,
      if (selected) WidgetState.selected,
    };
    final layered = RawStyleOf(styles, states);
    // Carbon's menu row: text-secondary, text-primary on layer-hover under
    // the pointer; a destructive row fills with the danger button's red and
    // turns text-on-color there; a chosen one stands on layer-selected, on
    // layer-selected-hover under the pointer or the keys.
    final pointed = enabled && (highlighted || hovered);
    final strong = pointed || selected || focused && isOption;
    final danger = isDestructiveAction && pointed;
    final ink = !enabled
        ? c.textDisabled
        : danger
        ? c.textOnColor
        : layered.foregroundColor ?? (strong ? c.textPrimary : c.textSecondary);
    final glyph = !enabled || danger
        ? ink
        : layered.iconColor ?? (strong ? c.iconPrimary : c.iconSecondary);
    final words = theme.textTheme.bodyCompact01
        .merge(layered.textStyle)
        .copyWith(color: ink);
    final row = ConstrainedBox(
      constraints: carbonConstraints(layered, minHeight: 40),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: !enabled
              ? null
              : layered.overlayColor?.resolve(states) ??
                    (danger
                        ? c.buttonDangerPrimary
                        : selected && pointed
                        ? c.layerSelectedHover01
                        : highlighted
                        ? c.layerHover01
                        : hovered
                        // The pointer alone where the keys stand on another
                        // row: half the hover wash.
                        ? Color.lerp(c.layer01, c.layerHover01, 0.5)
                        : selected
                        ? c.layerSelected01
                        : null),
          borderRadius: layered.borderRadius,
        ),
        child: CarbonFocusBorder(
          shown: focused && enabled,
          child: Padding(
            padding: carbonPadding(
              layered,
              context,
              const EdgeInsets.symmetric(
                horizontal: CarbonSpacing.spacing05,
                vertical: CarbonSpacing.spacing03,
              ),
            ),
            child: Row(
              children: [
                if (hasCheckbox) ...[
                  _box(context, theme),
                  const SizedBox(width: CarbonSpacing.spacing03),
                ],
                if (checked case final on?) ...[
                  SizedBox.square(
                    dimension: layered.iconSize ?? 16,
                    child: on
                        ? CarbonIcon(
                            CarbonIcons.checkmark,
                            size: layered.iconSize ?? 16,
                            color: glyph,
                          )
                        : null,
                  ),
                  const SizedBox(width: CarbonSpacing.spacing03),
                ],
                if (leading != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(
                      size: layered.iconSize ?? 18,
                      color: glyph,
                    ),
                    child: leading!,
                  ),
                  const SizedBox(width: CarbonSpacing.spacing04),
                ],
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: switch (content) {
                      null => RawCapCenter(
                        capHeightFactor: theme.textTheme.textCapHeightFactor,
                        child: Text(
                          label,
                          style: words,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      final Text given => RawCapCenter(
                        capHeightFactor: theme.textTheme.textCapHeightFactor,
                        child: carbonText(given, style: words),
                      ),
                      final shown => carbonText(shown, style: words),
                    },
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: CarbonSpacing.spacing06),
                  DefaultTextStyle(
                    style: theme.textTheme.helperText01.copyWith(
                      color: enabled ? c.textSecondary : c.textDisabled,
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: layered.iconSize ?? 18,
                        color: layered.iconColor ?? c.interactive,
                      ),
                      child: trailing!,
                    ),
                  ),
                ] else if (selected && !hasCheckbox) ...[
                  const SizedBox(width: CarbonSpacing.spacing06),
                  CarbonIcon(
                    CarbonIcons.checkmark,
                    size: layered.iconSize ?? 16,
                    color: layered.iconColor ?? c.textPrimary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (!divider) return row;
    return Stack(
      children: [
        row,
        PositionedDirectional(
          top: 0,
          start: 0,
          end: 0,
          height: 1,
          child: ColoredBox(color: c.borderSubtle01),
        ),
      ],
    );
  }
}

/// What to give [CarbonMenuRow.checked] for [item] in a menu of [items].
bool? carbonMenuMark(List<CarbonMenuItem> items, CarbonMenuItem? item) =>
    items.any((other) => other.checked != null) ? item?.checked ?? false : null;

/// The row of [entry] in a menu of [items].
Widget carbonMenuEntryRow(
  RawMenuEntry entry,
  Set<WidgetState> states, {
  required List<CarbonMenuItem> items,
  List<RawStyle?> styles = const [],
}) {
  final item = entry.data is CarbonMenuItem
      ? entry.data! as CarbonMenuItem
      : null;
  return CarbonMenuRow(
    label: entry.label,
    enabled: entry.enabled,
    leading: item?.icon == null ? null : carbonIconSlot(item!.icon!),
    trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
    checked: carbonMenuMark(items, item),
    isDestructiveAction: entry.isDestructiveAction,
    styles: styles,
    focused: states.contains(WidgetState.focused),
    // Carbon's Menu: focus draws the rule alone; the pointer lights the row.
    highlighted:
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed),
  );
}

/// What a list shows while a search for its options runs.
Widget carbonSearchLoading(BuildContext context) => _SearchLine(
  child: Row(
    spacing: CarbonSpacing.spacing04,
    children: [
      const CarbonSpinner(size: 16),
      Flexible(child: Text(RawWidgetsLocalizations.of(context).loadingLabel)),
    ],
  ),
);

/// What a list shows when the search for its options failed: a message, and a
/// row that tries again.
Widget carbonSearchFailed(
  BuildContext context,
  RawSearchError error, [
  List<RawStyle?> styles = const [],
]) {
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // The list says it as it appears; the row would say it twice.
      ExcludeSemantics(
        child: _SearchLine(child: Text(words.searchFailedMessage)),
      ),
      ExcludeFocus(
        child: RawButton(
          onPressed: error.retry,
          semanticLabel: words.retryButtonLabel,
          builder: (context, states, _) => CarbonMenuRow(
            styles: styles,
            label: words.retryButtonLabel,
            highlighted: error.focused || states.contains(WidgetState.hovered),
          ),
        ),
      ),
    ],
  );
}

class _SearchLine extends StatelessWidget {
  const _SearchLine({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: CarbonSpacing.spacing05,
        vertical: CarbonSpacing.spacing03,
      ),
      child: DefaultTextStyle.merge(
        style: theme.textTheme.bodyCompact01.copyWith(
          color: theme.colors.textSecondary,
        ),
        child: child,
      ),
    );
  }
}
