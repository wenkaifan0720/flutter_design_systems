/// Filled, elevated and outlined cards.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../color.dart';
import '../component_themes.dart';
import '../elevation.dart';
import '../parts/corners.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/elevated_card_tokens.g.dart';
import '../internal/tokens/filled_card_tokens.g.dart';
import '../internal/tokens/outlined_card_tokens.g.dart';
import '../motion.dart';
import '../parts/style_side.dart';
import '../states.dart';
import '../theme.dart';
import '../parts/style_layers.dart';
import '../internal/card_taps.dart';

/// A card's three styles (Compose's `ElevatedCard`, `Card`, `OutlinedCard`).
enum ExpressiveCardVariant {
  /// `surfaceContainerLow`, casting a level-1 shadow: separation from a busy
  /// or patterned background.
  elevated,

  /// `surfaceContainerHighest`, flat: the default card (Compose's `Card`).
  filled,

  /// `surface` with a 1dp `outlineVariant` stroke: the quietest card.
  outlined,
}

/// A card's colours (Compose's `CardColors`, plus the outlined card's
/// stroke from `CardDefaults.outlinedCardBorder`).
@immutable
class ExpressiveCardColors with Diagnosticable {
  /// A card's colours for its container, content and outline, enabled and disabled.
  const ExpressiveCardColors({
    required this.container,
    required this.content,
    required this.disabledContainer,
    required this.disabledContent,
    this.outline,
    this.disabledOutline,
  });

  /// The variant's colours in [colors] (`CardDefaults.*CardColors()` and
  /// `CardDefaults.outlinedCardBorder`).
  factory ExpressiveCardColors.of(
    ExpressiveCardVariant variant,
    ExpressiveColorScheme colors,
  ) {
    Color contentOn(Color container) =>
        colors.contentColorFor(container) ?? colors.onSurface;
    Color dim(Color content) =>
        content.withValues(alpha: ExpressiveCardBehavior.disabledContentAlpha);
    switch (variant) {
      case ExpressiveCardVariant.elevated:
        final container = colors.role(
          ExpressiveElevatedCardTokens.containerColor,
        );
        final disabled = colors.role(
          ExpressiveElevatedCardTokens.disabledContainerColor,
        );
        return ExpressiveCardColors(
          container: container,
          content: contentOn(container),
          disabledContainer: Color.alphaBlend(
            disabled.withValues(
              alpha: ExpressiveElevatedCardTokens.disabledContainerOpacity,
            ),
            disabled,
          ),
          disabledContent: dim(contentOn(container)),
        );
      case ExpressiveCardVariant.filled:
        final container = colors.role(
          ExpressiveFilledCardTokens.containerColor,
        );
        return ExpressiveCardColors(
          container: container,
          content: contentOn(container),
          disabledContainer: Color.alphaBlend(
            colors
                .role(ExpressiveFilledCardTokens.disabledContainerColor)
                .withValues(
                  alpha: ExpressiveFilledCardTokens.disabledContainerOpacity,
                ),
            container,
          ),
          disabledContent: dim(contentOn(container)),
        );
      case ExpressiveCardVariant.outlined:
        final container = colors.role(
          ExpressiveOutlinedCardTokens.containerColor,
        );
        return ExpressiveCardColors(
          container: container,
          content: contentOn(container),
          disabledContainer: container,
          disabledContent: dim(contentOn(container)),
          outline: colors.role(ExpressiveOutlinedCardTokens.outlineColor),
          disabledOutline: Color.alphaBlend(
            colors
                .role(ExpressiveOutlinedCardTokens.disabledOutlineColor)
                .withValues(
                  alpha: ExpressiveOutlinedCardTokens.disabledOutlineOpacity,
                ),
            colors.role(ExpressiveElevatedCardTokens.containerColor),
          ),
        );
    }
  }

  /// The container colour.
  final Color container;

  /// The content colour: text and icons inherit it.
  final Color content;

  /// The container colour of a disabled clickable card.
  final Color disabledContainer;

  /// The content colour of a disabled clickable card.
  final Color disabledContent;

  /// The outline stroke's colour (outlined only).
  final Color? outline;

  /// The outline stroke's colour when disabled (outlined only).
  final Color? disabledOutline;

  /// A copy with the given colours in place of these (Compose's
  /// `CardColors.copy`).
  ExpressiveCardColors copyWith({
    Color? container,
    Color? content,
    Color? disabledContainer,
    Color? disabledContent,
    Color? outline,
    Color? disabledOutline,
  }) => ExpressiveCardColors(
    container: container ?? this.container,
    content: content ?? this.content,
    disabledContainer: disabledContainer ?? this.disabledContainer,
    disabledContent: disabledContent ?? this.disabledContent,
    outline: outline ?? this.outline,
    disabledOutline: disabledOutline ?? this.disabledOutline,
  );

  @override
  bool operator ==(Object other) =>
      other is ExpressiveCardColors &&
      other.container == container &&
      other.content == content &&
      other.disabledContainer == disabledContainer &&
      other.disabledContent == disabledContent &&
      other.outline == outline &&
      other.disabledOutline == disabledOutline;

  @override
  int get hashCode => Object.hash(
    container,
    content,
    disabledContainer,
    disabledContent,
    outline,
    disabledOutline,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('container', container))
      ..add(ColorProperty('content', content))
      ..add(ColorProperty('disabledContainer', disabledContainer))
      ..add(ColorProperty('disabledContent', disabledContent))
      ..add(ColorProperty('outline', outline, defaultValue: null))
      ..add(
        ColorProperty('disabledOutline', disabledOutline, defaultValue: null),
      );
  }
}

/// A variant's shadow elevation by interaction (Compose's
/// `CardDefaults.cardElevation`, `elevatedCardElevation`,
/// `outlinedCardElevation`: the outlined card keeps its rest level while
/// pressed, focused and hovered).
ExpressiveStateElevation expressiveCardElevation(
  ExpressiveCardVariant variant,
) => switch (variant) {
  ExpressiveCardVariant.elevated => const ExpressiveStateElevation(
    rest: ExpressiveElevatedCardTokens.containerElevation,
    pressed: ExpressiveElevatedCardTokens.pressedContainerElevation,
    focused: ExpressiveElevatedCardTokens.focusContainerElevation,
    hovered: ExpressiveElevatedCardTokens.hoverContainerElevation,
    dragged: ExpressiveElevatedCardTokens.draggedContainerElevation,
    disabled: ExpressiveElevatedCardTokens.disabledContainerElevation,
  ),
  ExpressiveCardVariant.filled => const ExpressiveStateElevation(
    rest: ExpressiveFilledCardTokens.containerElevation,
    pressed: ExpressiveFilledCardTokens.pressedContainerElevation,
    focused: ExpressiveFilledCardTokens.focusContainerElevation,
    hovered: ExpressiveFilledCardTokens.hoverContainerElevation,
    dragged: ExpressiveFilledCardTokens.draggedContainerElevation,
    disabled: ExpressiveFilledCardTokens.disabledContainerElevation,
  ),
  ExpressiveCardVariant.outlined => const ExpressiveStateElevation(
    rest: ExpressiveOutlinedCardTokens.containerElevation,
    pressed: ExpressiveOutlinedCardTokens.containerElevation,
    focused: ExpressiveOutlinedCardTokens.containerElevation,
    hovered: ExpressiveOutlinedCardTokens.containerElevation,
    dragged: ExpressiveOutlinedCardTokens.draggedContainerElevation,
    disabled: ExpressiveOutlinedCardTokens.disabledContainerElevation,
  ),
};

/// A card: related content and actions about one subject, on a contained
/// surface in one of three styles ([variant]; filled by default, as
/// Compose's `Card`). A card adds no padding of its own (Compose's card is
/// a bare `Column`): pass [padding], or lay the content out yourself —
/// media edge to edge, then text inset by the spacing scale's 16dp.
///
/// With [onPressed] (or [onLongPress]) the whole card is one button: state
/// layers, the ripple, focus and its elevation by interaction; without
/// them it is a plain surface. Keep actions inside a clickable card to a
/// minimum: it is already one tap target.
///
/// Never wrap one list row, one list section or one field in a card, and
/// never nest cards more than two deep.
///
/// ```dart
/// ExpressiveCard.elevated(onPressed: open, padding: EdgeInsets.all(ExpressiveSpacing.s16), child: Text('Ridge trail'))
/// ```
class ExpressiveCard extends StatelessWidget {
  /// A card around [child] in the given [variant].
  const ExpressiveCard({
    required this.child,
    this.style,
    this.variant = ExpressiveCardVariant.filled,
    this.onPressed,
    this.onLongPress,
    this.padding,
    this.semanticLabel,
    this.dragged = false,
    this.focusNode,
    super.key,
  });

  /// Compose's `ElevatedCard`.
  const ExpressiveCard.elevated({
    required this.child,
    this.style,
    this.onPressed,
    this.onLongPress,
    this.padding,
    this.semanticLabel,
    this.dragged = false,
    this.focusNode,
    super.key,
  }) : variant = ExpressiveCardVariant.elevated;

  /// Compose's `Card`.
  const ExpressiveCard.filled({
    required this.child,
    this.style,
    this.onPressed,
    this.onLongPress,
    this.padding,
    this.semanticLabel,
    this.dragged = false,
    this.focusNode,
    super.key,
  }) : variant = ExpressiveCardVariant.filled;

  /// Compose's `OutlinedCard`.
  const ExpressiveCard.outlined({
    required this.child,
    this.style,
    this.onPressed,
    this.onLongPress,
    this.padding,
    this.semanticLabel,
    this.dragged = false,
    this.focusNode,
    super.key,
  }) : variant = ExpressiveCardVariant.outlined;

  /// Stateful visual overrides before the card theme and global knobs.
  ///
  /// Reads every property.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `mouseCursor`, `elevation`, `shadows`,
  /// `tapTargetSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The card's content.
  final Widget child;

  /// The card's style.
  final ExpressiveCardVariant variant;

  /// What a tap on the card does; the card is not clickable when this and
  /// [onLongPress] are null.
  final VoidCallback? onPressed;

  /// What a long press on the card does.
  final VoidCallback? onLongPress;

  /// Whether it takes input: false when onPressed is null, as in Flutter.
  bool get enabled => clickable;

  /// Padding around [child]; none when null (Compose's card).
  final EdgeInsetsGeometry? padding;

  /// What a screen reader says for the card, over its content's own text.
  final String? semanticLabel;

  /// Whether the card is being dragged (a reorderable grid): the dragged
  /// elevation and state layer.
  final bool dragged;

  /// A clickable card's focus node; one is made when null.
  final FocusNode? focusNode;

  /// Whether the card is clickable.
  bool get clickable => onPressed != null || onLongPress != null;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final colors = ExpressiveCardColors.of(variant, theme.colors);
    final shape = theme.shapes.of(switch (variant) {
      ExpressiveCardVariant.elevated =>
        ExpressiveElevatedCardTokens.containerShape,
      ExpressiveCardVariant.filled => ExpressiveFilledCardTokens.containerShape,
      ExpressiveCardVariant.outlined =>
        ExpressiveOutlinedCardTokens.containerShape,
    });
    final active = !clickable || enabled;
    final outline = active ? colors.outline : colors.disabledOutline;
    final side = outline == null
        ? BorderSide.none
        : BorderSide(
            color: outline,
            width: ExpressiveOutlinedCardTokens.outlineWidth,
          );
    final elevation = expressiveCardElevation(variant);
    final resolved = theme.cardTheme.layeredUnder(style);
    final restingStates = expressiveComponentStates(enabled: active);
    final customShape = resolved.outlineIn(theme, restingStates);
    final shownShape =
        customShape ??
        expressiveCornersOver(
          theme,
          resolved.corners?.resolve(restingStates),
          shape,
        );
    final styledOutline = expressiveStyleOutline(
      resolved.outline,
      restingStates,
    );
    final shownSide =
        expressiveStyleSide(resolved.side, restingStates) ??
        side.copyWith(
          color: styledOutline,
          style: styledOutline == null ? null : BorderStyle.solid,
        );
    final Widget content = _StyledCardContent(
      fallback: resolved,
      states: restingStates,
      inherit: clickable,
      inset:
          customShape != null ||
              expressiveStyleSide(resolved.side, restingStates) != null ||
              styledOutline != null
          ? shownShape.copyWith(side: shownSide).dimensions
          : EdgeInsets.zero,
      padding: padding,
      child: child,
    );

    if (!clickable) {
      // Compose's non-clickable card: its rest elevation, no interactions.
      return Semantics(
        container: true,
        label: semanticLabel,
        child: ExpressiveSurface(
          shape: shownShape,
          color: Color.alphaBlend(
            resolved.overlayColor?.resolve(restingStates) ??
                expressiveTransparent,
            resolved.backgroundColor?.resolve(restingStates) ??
                colors.container,
          ),
          contentColor:
              resolved.foregroundColor?.resolve(restingStates) ??
              colors.content,
          side: shownSide,
          shadowElevation: elevation.rest,
          child: content,
        ),
      );
    }
    return ExpressivePressable(
      style: style,
      componentStyle: theme.cardTheme,
      shapes: ExpressivePressShapes.all(shape),
      // A card never morphs its shape; the key only names the spring.
      motion: ExpressiveMotionKey.defaultSpatial,
      color: enabled ? colors.container : colors.disabledContainer,
      contentColor: enabled ? colors.content : colors.disabledContent,
      side: side,
      elevation: elevation,
      dragged: dragged,
      onPressed: enabled ? onPressed : null,
      onLongPress: enabled ? onLongPress : null,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      child: onPressed == null && onLongPress == null
          ? content
          : ExpressiveCardTaps(child: content),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveCardVariant>(
          'variant',
          variant,
          defaultValue: ExpressiveCardVariant.filled,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onLongPress', onLongPress))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry?>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(FlagProperty('dragged', value: dragged, ifTrue: 'dragged'))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      );
  }
}

/// How many cards enclose a subtree.
class _StyledCardContent extends StatelessWidget {
  const _StyledCardContent({
    required this.fallback,
    required this.states,
    required this.inherit,
    required this.inset,
    required this.padding,
    required this.child,
  });
  final ExpressiveComponentThemeData fallback;
  final bool inherit;
  final Set<WidgetState> states;
  final EdgeInsetsGeometry inset;
  final EdgeInsetsGeometry? padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = inherit ? ExpressiveStyleScope.maybeOf(context) : null;
    final style = scope?.style ?? fallback;
    final active = scope?.states ?? states;
    final minimum = style.minimumSize?.resolve(active);
    final contentPadding =
        (style.padding?.resolve(active) ?? padding ?? EdgeInsets.zero).add(
          scope?.inset ?? inset,
        );
    Widget content = Padding(padding: contentPadding, child: child);
    final textStyle = style.textStyle?.resolve(active);
    if (textStyle != null) {
      content = DefaultTextStyle.merge(style: textStyle, child: content);
    }
    final iconSize = style.iconSize?.resolve(active);
    if (iconSize != null) {
      content = IconTheme.merge(
        data: IconThemeData(size: iconSize),
        child: content,
      );
    }
    if (minimum != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: minimum.width,
          minHeight: minimum.height,
        ),
        child: content,
      );
    }
    return content;
  }
}
