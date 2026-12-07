/// Assist, filter, input and suggestion chips.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../color.dart';
import '../component_themes.dart';
import '../elevation.dart';
import '../parts/cap_label.dart';
import '../internal/tokens/assist_chip_tokens.g.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/chips_tokens.g.dart';
import '../internal/tokens/filter_chip_tokens.g.dart';
import '../internal/tokens/input_chip_tokens.g.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/suggestion_chip_tokens.g.dart';
import '../motion.dart';
import '../spacing.dart';
import '../states.dart';
import '../parts/styled_content.dart';
import '../strings.dart';
import '../theme.dart';
import '../parts/child_widgets.dart';

import '../glyphs.dart';

/// Nothing: the fill of a container Compose leaves `Color.Transparent`.
const Color _clear = expressiveTransparent;

enum _ChipKind { assist, filter, input, suggestion }

/// A Material 3 chip, one of Compose's four:
///
/// - [ExpressiveChip.assist]: a smart action from the content (`AssistChip`,
///   `ElevatedAssistChip`), its icon in `primary`.
/// - [ExpressiveChip.filter]: a toggle among options (`FilterChip`,
///   `ElevatedFilterChip`); selected, it fills with `secondaryContainer`
///   and its leading icon shows the check (the pattern Compose's samples
///   and Material's guidance give), springing open.
/// - [ExpressiveChip.input]: a piece of entered information
///   (`InputChip`), with an avatar or icon and a remove control.
/// - [ExpressiveChip.suggestion]: a dynamically suggested reply or query
///   (`SuggestionChip`, `ElevatedSuggestionChip`).
///
/// [ExpressiveChip.new] picks one the way Material's chips are told apart:
/// with [onDeleted] an input chip, with [selected] a filter chip, else an
/// assist chip. A press is [onPressed] on every kind; a filter chip's
/// handler flips the selection it is given.
///
/// 32dp tall on its token shape, inside its touch target (the minimum,
/// [RawTapTargets.sizeOn]).
///
/// ```dart
/// ExpressiveChip(const Text('Vegetarian'), selected: veg, onPressed: () => setState(() => veg = !veg))
/// ```
class ExpressiveChip extends StatelessWidget {
  /// A chip labelled [label]: an input chip with [onDeleted], a filter chip
  /// with [selected], else an assist chip.
  const ExpressiveChip(
    this.label, {
    this.onPressed,
    this.style,
    bool? selected,
    this.onDeleted,
    this.deleteLabel,
    this.icon,
    this.enabled = true,
    super.key,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = onDeleted != null
           ? _ChipKind.input
           : selected != null
           ? _ChipKind.filter
           : _ChipKind.assist,
       selected = selected ?? false,
       trailingIcon = null,
       avatar = null,
       elevated = false,
       morph = false;

  /// An assist chip.
  const ExpressiveChip.assist(
    this.label, {
    this.onPressed,
    this.style,
    this.icon,
    this.trailingIcon,
    this.elevated = false,
    this.enabled = true,
    super.key,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _ChipKind.assist,
       selected = false,
       avatar = null,
       onDeleted = null,
       deleteLabel = null,
       morph = false;

  /// A filter chip: [onPressed] flips [selected].
  const ExpressiveChip.filter(
    this.label, {
    required this.selected,
    this.onPressed,
    this.style,
    this.icon,
    this.trailingIcon,
    this.elevated = false,
    this.morph = false,
    this.enabled = true,
    super.key,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _ChipKind.filter,
       avatar = null,
       onDeleted = null,
       deleteLabel = null;

  /// An input chip.
  const ExpressiveChip.input(
    this.label, {
    this.selected = false,
    this.onPressed,
    this.style,
    this.onDeleted,
    this.deleteLabel,
    this.avatar,
    this.icon,
    this.morph = false,
    this.enabled = true,
    super.key,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _ChipKind.input,
       trailingIcon = null,
       elevated = false;

  /// A suggestion chip.
  const ExpressiveChip.suggestion(
    this.label, {
    this.onPressed,
    this.style,
    this.icon,
    this.elevated = false,
    this.enabled = true,
    super.key,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _ChipKind.suggestion,
       selected = false,
       trailingIcon = null,
       avatar = null,
       onDeleted = null,
       deleteLabel = null,
       morph = false;

  /// Stateful visual overrides before the chip theme.
  ///
  /// Reads every property.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `mouseCursor`, `elevation`, `shadows`,
  /// `tapTargetSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  final _ChipKind _kind;

  /// The chip's text, one line.
  final Widget label;

  /// What a tap does; a filter chip's flips its selection. The chip is out
  /// of use when null.
  final VoidCallback? onPressed;

  /// Whether a filter or input chip is selected.
  final bool selected;

  /// The leading glyph (a filter chip shows the check in its place while
  /// selected).
  final Widget? icon;

  /// The trailing glyph (assist and filter: a dropdown arrow, say).
  final Widget? trailingIcon;

  /// An input chip's avatar, clipped to a 24dp circle; wins over [icon].
  final Widget? avatar;

  /// Removes an input chip: shows the trailing close glyph as its own
  /// target.
  final VoidCallback? onDeleted;

  /// What a screen reader calls the remove target (Material's
  /// `deleteButtonTooltipMessage`); "Remove [label]" when null.
  final String? deleteLabel;

  /// The elevated style (assist, filter, suggestion): a
  /// `surfaceContainerLow` container on a level 1 shadow, no outline.
  final bool elevated;

  /// Whether a filter or input chip morphs its shape (Compose's
  /// `ChipShapes`: medium at rest, full selected, small pressed).
  final bool morph;

  /// Whether the chip takes input; disabled colours when false.
  final bool enabled;

  bool get _selectable => _kind == _ChipKind.filter || _kind == _ChipKind.input;

  VoidCallback? get _action => enabled ? onPressed : null;

  /// The focus node of its press target; null lets the target keep its own.
  final FocusNode? focusNode;

  /// Whether it takes focus when first built.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final s = _styleOf(c).themed(
      t.chipTheme,
      expressiveComponentStates(
        enabled: enabled,
        selected: _selectable && selected,
      ),
    );
    final shapes = morph && _selectable
        ? ExpressivePressShapes(
            shape: t.shapes.of(ExpressiveChipsTokens.unselectedShape),
            selected: t.shapes.of(ExpressiveChipsTokens.selectedShape),
            pressed: t.shapes.of(ExpressiveChipsTokens.pressedShape),
          )
        : ExpressivePressShapes.all(t.shapes.of(s.shape));

    final content = Builder(
      builder: (context) {
        final scope = ExpressiveStyleScope.maybeOf(context)!;
        final scoped = scope.style;
        final states = scope.states;
        final s = _styleOf(c).themed(scoped, states);
        final Widget? leading;
        if (avatar != null) {
          // 24dp in the 32dp chip, 4dp clear of the outline all round; a
          // denser chip (compact on desktop: 24dp) keeps that 4dp and the
          // avatar gives way, so it never sits on the outline.
          final avatarSize = math.min(
            ExpressiveInputChipTokens.avatarSize,
            math.max(
              0.0,
              t.density.height(ExpressiveChipsTokens.height, minimum: 0) -
                  2 * ExpressiveInputChipBehavior.compactPadding,
            ),
          );
          // Density trims the chip's 4dp start padding too (compact: to 0);
          // the avatar takes back what it lost, so it stays 4dp clear of
          // the outline at its start as well.
          final startLost = scoped.padding?.resolve(states) == null
              ? (-t.density.horizontal * 2)
                    .clamp(0.0, ExpressiveInputChipBehavior.compactPadding)
                    .toDouble()
              : 0.0;
          leading = Padding(
            padding: EdgeInsetsDirectional.only(start: startLost),
            child: Opacity(
              opacity: enabled
                  ? 1
                  : ExpressiveInputChipTokens.disabledAvatarOpacity,
              child: ClipPath(
                clipper: const ShapeBorderClipper(shape: CircleBorder()),
                child: SizedBox.square(dimension: avatarSize, child: avatar),
              ),
            ),
          );
        } else {
          final glyph = _kind == _ChipKind.filter && selected
              ? const ExpressiveGlyph(RawGlyph.check)
              : icon;
          leading = glyph == null
              ? null
              : expressivePlainIconChild(
                  glyph,
                  size: scoped.iconSize?.resolve(states) ?? s.iconSize,
                  color: s.leadingColor,
                );
        }
        Widget? trailing;
        if (_kind == _ChipKind.input && onDeleted != null) {
          trailing = ExpressiveGlyph(
            RawGlyph.close,
            size:
                scoped.iconSize?.resolve(states) ??
                ExpressiveInputChipTokens.trailingIconSize,
            color: s.trailingColor,
          );
        } else if (trailingIcon != null) {
          trailing = expressivePlainIconChild(
            trailingIcon!,
            size: scoped.iconSize?.resolve(states) ?? s.iconSize,
            color: s.trailingColor,
          );
        }

        final double start;
        final double end;
        if (_kind == _ChipKind.input) {
          // InputChipDefaults.contentPadding(hasAvatar, hasLeadingIcon,
          // hasTrailingIcon).
          start = avatar != null || icon == null
              ? ExpressiveInputChipBehavior.compactPadding
              : ExpressiveInputChipBehavior.iconPadding;
          end = trailing != null
              ? ExpressiveInputChipBehavior.iconPadding
              : ExpressiveInputChipBehavior.compactPadding;
        } else {
          start = ExpressiveChipBehavior.contentPadding;
          end = ExpressiveChipBehavior.contentPadding;
        }

        final text = expressiveCapLabel(
          expressiveTextChild(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.type
                .of(s.font)
                .merge(scoped.textStyle?.resolve(states))
                .copyWith(color: s.labelColor),
          ),
        );
        // ChipContent / AnimatingChipContent: leading, label, trailing, always
        // three boxes (an empty one is 0 wide) in a `ChipArrangement`: 8dp
        // apart, except the Expressive (morphing) overloads' compact
        // arrangement (`FilterChipDefaults`/`InputChipDefaults`
        // `.horizontalArrangement(has…)`): 4dp beside a present icon or
        // avatar. `ChipArrangement(lead, trail)` spaces the row by their sum
        // and puts the label `lead` after a present leading box (`trail`
        // after an empty one); the rest goes before the trailing box.
        const wide = ExpressiveChipBehavior.horizontalSpacing;
        const compact = ExpressiveChipBehavior.compactHorizontalSpacing;
        final hasLead = leading != null;
        final hasTrail = trailing != null;
        final compactArrangement = morph && _selectable;
        final lead = compactArrangement && hasLead ? compact : wide;
        final trail = compactArrangement && hasTrail ? compact : wide;
        final beforeLabel = hasLead ? lead : trail;
        final afterLabel = lead + trail - beforeLabel;
        return ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ExpressiveChipBehavior.maxWidth,
          ),
          child: ExpressiveStyledContent(
            minimumSize: const Size(0, ExpressiveChipsTokens.height),
            padding: EdgeInsetsDirectional.only(start: start, end: end),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (_selectable)
                  _ChipSlot(
                    alignment: AlignmentDirectional.centerStart,
                    morph: morph,
                    child: leading,
                  )
                else
                  leading ?? const SizedBox.shrink(),
                SizedBox(width: beforeLabel),
                Flexible(child: text),
                SizedBox(width: afterLabel),
                if (_selectable)
                  _ChipSlot(
                    alignment: AlignmentDirectional.centerEnd,
                    morph: morph,
                    child: trailing,
                  )
                else
                  trailing ?? const SizedBox.shrink(),
              ],
            ),
          ),
        );
      },
    );

    final chip = ExpressivePressable(
      focusNode: focusNode,
      autofocus: autofocus,
      style: style,
      componentStyle: t.chipTheme,
      shapes: shapes,
      motion: ExpressiveChipBehavior.shapeMotion,
      color: s.container,
      // The ripple and state layers: Surface's content colour.
      contentColor: c.contentColorFor(s.container) ?? c.onSurface,
      side: s.side,
      elevation: s.elevation,
      role: _selectable
          ? ExpressivePressRole.checkbox
          : ExpressivePressRole.button,
      selected: _selectable && selected,
      onPressed: _action,
      // A live input chip with nothing of its own to do (a multi-select's
      // chip: only its remove glyph acts) shows the cursor of what it sits
      // in, the field's text cursor there, not the arrow over a body a
      // click goes through.
      mouseCursor: _action == null && onDeleted != null && enabled
          ? MouseCursor.defer
          : null,
      child: content,
    );
    if (_kind != _ChipKind.input || onDeleted == null) return chip;
    // The remove glyph is its own target over the chip's ripple: the end
    // padding, the glyph and half the gap before it, the chip's full height
    // — and, where touch targets are enforced, at least the minimum wide (as
    // Flutter widens a chip's delete button), over the label's end.
    final glyphTarget =
        ExpressiveInputChipBehavior.iconPadding +
        ExpressiveInputChipTokens.trailingIconSize +
        ExpressiveChipBehavior.compactHorizontalSpacing;
    final enforced = ExpressiveMinimumInteractiveSize.enforcedAt(context);
    final floor = ExpressiveMinimumInteractiveSize.minimumSizeAt(context).width;
    final removeWidth = math.max(glyphTarget, floor);
    // A chip that acts and removes holds two targets side by side: at least
    // the minimum for its body beside the remove target's.
    final body = _action != null && enforced
        ? ConstrainedBox(
            constraints: BoxConstraints(minWidth: removeWidth + floor),
            child: chip,
          )
        : _action == null && enabled
        // A chip that only removes (a multi-select's tag) is its words, not
        // a control: they join the node round it (the tag's, with its
        // Remove action), not a disabled button of their own.
        ? Semantics(
            label: expressiveChildText(label),
            excludeSemantics: true,
            child: chip,
          )
        : chip;
    return _InputChipFace(
      child: Stack(
        children: <Widget>[
          // The chip's node ends where the remove target starts: a tap there
          // removes, so a screen reader outlines the chip short of it.
          _SemanticsEndCut(cut: removeWidth, child: body),
          PositionedDirectional(
            top: 0,
            bottom: 0,
            end: 0,
            width: removeWidth,
            child: _RemoveTarget(
              label: deleteLabel,
              chipLabel: expressiveChildText(label) ?? '',
              onDeleted: enabled ? onDeleted : null,
            ),
          ),
        ],
      ),
    );
  }

  _ChipStyle _styleOf(ExpressiveColorScheme c) {
    Color faded(ExpressiveColorRole role, double alpha) =>
        c.role(role).withValues(alpha: alpha);
    switch (_kind) {
      case _ChipKind.assist:
        return _ChipStyle(
          shape: ExpressiveAssistChipTokens.containerShape,
          font: ExpressiveAssistChipTokens.labelTextFont,
          iconSize: ExpressiveAssistChipTokens.iconSize,
          container: elevated
              ? enabled
                    ? c.role(ExpressiveAssistChipTokens.elevatedContainerColor)
                    : faded(
                        ExpressiveAssistChipTokens
                            .elevatedDisabledContainerColor,
                        ExpressiveAssistChipTokens
                            .elevatedDisabledContainerOpacity,
                      )
              : _clear,
          labelColor: enabled
              ? c.role(ExpressiveAssistChipTokens.labelTextColor)
              : faded(
                  ExpressiveAssistChipTokens.disabledLabelTextColor,
                  ExpressiveAssistChipTokens.disabledLabelTextOpacity,
                ),
          leadingColor: enabled
              ? c.role(ExpressiveAssistChipTokens.iconColor)
              : faded(
                  ExpressiveAssistChipTokens.disabledIconColor,
                  ExpressiveAssistChipTokens.disabledIconOpacity,
                ),
          trailingColor: enabled
              ? c.role(ExpressiveAssistChipTokens.iconColor)
              : faded(
                  ExpressiveAssistChipTokens.disabledIconColor,
                  ExpressiveAssistChipTokens.disabledIconOpacity,
                ),
          side: elevated
              ? BorderSide.none
              : BorderSide(
                  color: enabled
                      ? c.role(ExpressiveAssistChipTokens.flatOutlineColor)
                      : faded(
                          ExpressiveAssistChipTokens.flatDisabledOutlineColor,
                          ExpressiveAssistChipTokens.flatDisabledOutlineOpacity,
                        ),
                  width: ExpressiveAssistChipTokens.flatOutlineWidth,
                ),
          elevation: elevated
              ? const ExpressiveStateElevation(
                  rest: ExpressiveAssistChipTokens.elevatedContainerElevation,
                  pressed: ExpressiveAssistChipTokens
                      .elevatedPressedContainerElevation,
                  focused: ExpressiveAssistChipTokens
                      .elevatedFocusContainerElevation,
                  hovered: ExpressiveAssistChipTokens
                      .elevatedHoverContainerElevation,
                  dragged: ExpressiveAssistChipTokens.draggedContainerElevation,
                  disabled: ExpressiveAssistChipTokens
                      .elevatedDisabledContainerElevation,
                )
              : const ExpressiveStateElevation(
                  rest: ExpressiveAssistChipTokens.flatContainerElevation,
                  dragged: ExpressiveAssistChipTokens.draggedContainerElevation,
                ),
        );
      case _ChipKind.suggestion:
        return _ChipStyle(
          shape: ExpressiveSuggestionChipTokens.containerShape,
          font: ExpressiveSuggestionChipTokens.labelTextFont,
          iconSize: ExpressiveSuggestionChipTokens.leadingIconSize,
          container: elevated
              ? enabled
                    ? c.role(
                        ExpressiveSuggestionChipTokens.elevatedContainerColor,
                      )
                    : faded(
                        ExpressiveSuggestionChipTokens
                            .elevatedDisabledContainerColor,
                        ExpressiveSuggestionChipTokens
                            .elevatedDisabledContainerOpacity,
                      )
              : _clear,
          labelColor: enabled
              ? c.role(ExpressiveSuggestionChipTokens.labelTextColor)
              : faded(
                  ExpressiveSuggestionChipTokens.disabledLabelTextColor,
                  ExpressiveSuggestionChipTokens.disabledLabelTextOpacity,
                ),
          leadingColor: enabled
              ? c.role(ExpressiveSuggestionChipTokens.leadingIconColor)
              : faded(
                  ExpressiveSuggestionChipTokens.disabledLeadingIconColor,
                  ExpressiveSuggestionChipTokens.disabledLeadingIconOpacity,
                ),
          trailingColor: _clear,
          side: elevated
              ? BorderSide.none
              : BorderSide(
                  color: enabled
                      ? c.role(ExpressiveSuggestionChipTokens.flatOutlineColor)
                      : faded(
                          ExpressiveSuggestionChipTokens
                              .flatDisabledOutlineColor,
                          ExpressiveSuggestionChipTokens
                              .flatDisabledOutlineOpacity,
                        ),
                  width: ExpressiveSuggestionChipTokens.flatOutlineWidth,
                ),
          elevation: elevated
              ? const ExpressiveStateElevation(
                  rest:
                      ExpressiveSuggestionChipTokens.elevatedContainerElevation,
                  pressed: ExpressiveSuggestionChipTokens
                      .elevatedPressedContainerElevation,
                  focused: ExpressiveSuggestionChipTokens
                      .elevatedFocusContainerElevation,
                  hovered: ExpressiveSuggestionChipTokens
                      .elevatedHoverContainerElevation,
                  dragged:
                      ExpressiveSuggestionChipTokens.draggedContainerElevation,
                  disabled: ExpressiveSuggestionChipTokens
                      .elevatedDisabledContainerElevation,
                )
              : const ExpressiveStateElevation(
                  rest: ExpressiveSuggestionChipTokens.flatContainerElevation,
                  dragged:
                      ExpressiveSuggestionChipTokens.draggedContainerElevation,
                ),
        );
      case _ChipKind.filter:
        final Color container;
        if (elevated) {
          container = enabled
              ? c.role(
                  selected
                      ? ExpressiveFilterChipTokens
                            .elevatedSelectedContainerColor
                      : ExpressiveFilterChipTokens
                            .elevatedUnselectedContainerColor,
                )
              : faded(
                  ExpressiveFilterChipTokens.elevatedDisabledContainerColor,
                  ExpressiveFilterChipTokens.elevatedDisabledContainerOpacity,
                );
        } else if (!selected) {
          container = _clear;
        } else {
          container = enabled
              ? c.role(ExpressiveFilterChipTokens.flatSelectedContainerColor)
              : faded(
                  ExpressiveFilterChipTokens.flatDisabledSelectedContainerColor,
                  ExpressiveFilterChipTokens
                      .flatDisabledSelectedContainerOpacity,
                );
        }
        return _ChipStyle(
          shape: ExpressiveFilterChipTokens.containerShape,
          font: ExpressiveFilterChipTokens.labelTextFont,
          iconSize: ExpressiveFilterChipTokens.iconSize,
          container: container,
          labelColor: !enabled
              ? faded(
                  ExpressiveFilterChipTokens.disabledLabelTextColor,
                  ExpressiveFilterChipTokens.disabledLabelTextOpacity,
                )
              : c.role(
                  selected
                      ? ExpressiveFilterChipTokens.selectedLabelTextColor
                      : ExpressiveFilterChipTokens.unselectedLabelTextColor,
                ),
          leadingColor: !enabled
              ? faded(
                  ExpressiveFilterChipTokens.disabledLeadingIconColor,
                  ExpressiveFilterChipTokens.disabledLeadingIconOpacity,
                )
              : c.role(
                  selected
                      ? ExpressiveFilterChipTokens.selectedLeadingIconColor
                      : ExpressiveFilterChipTokens.unselectedLeadingIconColor,
                ),
          trailingColor: !enabled
              ? faded(
                  ExpressiveFilterChipTokens.disabledTrailingIconColor,
                  ExpressiveFilterChipTokens.disabledTrailingIconOpacity,
                )
              : c.role(
                  selected
                      ? ExpressiveFilterChipTokens.selectedTrailingIconColor
                      : ExpressiveFilterChipTokens.unselectedTrailingIconColor,
                ),
          side: elevated || selected
              ? BorderSide.none
              : BorderSide(
                  color: enabled
                      ? c.role(
                          ExpressiveFilterChipTokens.flatUnselectedOutlineColor,
                        )
                      : faded(
                          ExpressiveFilterChipTokens
                              .flatDisabledUnselectedOutlineColor,
                          ExpressiveFilterChipTokens
                              .flatDisabledUnselectedOutlineOpacity,
                        ),
                  width: ExpressiveFilterChipTokens.flatUnselectedOutlineWidth,
                ),
          elevation: elevated
              ? const ExpressiveStateElevation(
                  rest: ExpressiveFilterChipTokens.elevatedContainerElevation,
                  pressed: ExpressiveFilterChipTokens
                      .elevatedPressedContainerElevation,
                  focused: ExpressiveFilterChipTokens
                      .elevatedFocusContainerElevation,
                  hovered: ExpressiveFilterChipTokens
                      .elevatedHoverContainerElevation,
                  dragged: ExpressiveFilterChipTokens.draggedContainerElevation,
                  disabled: ExpressiveFilterChipTokens
                      .elevatedDisabledContainerElevation,
                )
              : const ExpressiveStateElevation(
                  rest: ExpressiveFilterChipTokens.flatContainerElevation,
                  pressed: ExpressiveFilterChipTokens
                      .flatSelectedPressedContainerElevation,
                  focused: ExpressiveFilterChipTokens
                      .flatSelectedFocusContainerElevation,
                  hovered: ExpressiveFilterChipTokens
                      .flatSelectedHoverContainerElevation,
                  dragged: ExpressiveFilterChipTokens.draggedContainerElevation,
                ),
        );
      case _ChipKind.input:
        final Color container;
        if (!selected) {
          container = _clear;
        } else {
          container = enabled
              ? c.role(ExpressiveInputChipTokens.selectedContainerColor)
              : faded(
                  ExpressiveInputChipTokens.disabledSelectedContainerColor,
                  ExpressiveInputChipTokens.disabledSelectedContainerOpacity,
                );
        }
        return _ChipStyle(
          shape: ExpressiveInputChipTokens.containerShape,
          font: ExpressiveInputChipTokens.labelTextFont,
          iconSize: ExpressiveInputChipTokens.leadingIconSize,
          container: container,
          labelColor: !enabled
              ? faded(
                  ExpressiveInputChipTokens.disabledLabelTextColor,
                  ExpressiveInputChipTokens.disabledLabelTextOpacity,
                )
              : c.role(
                  selected
                      ? ExpressiveInputChipTokens.selectedLabelTextColor
                      : ExpressiveInputChipTokens.unselectedLabelTextColor,
                ),
          leadingColor: !enabled
              ? faded(
                  ExpressiveInputChipTokens.disabledLeadingIconColor,
                  ExpressiveInputChipTokens.disabledLeadingIconOpacity,
                )
              : c.role(
                  selected
                      ? ExpressiveInputChipTokens.selectedLeadingIconColor
                      : ExpressiveInputChipTokens.unselectedLeadingIconColor,
                ),
          trailingColor: !enabled
              ? faded(
                  ExpressiveInputChipTokens.disabledTrailingIconColor,
                  ExpressiveInputChipTokens.disabledTrailingIconOpacity,
                )
              : c.role(
                  selected
                      ? ExpressiveInputChipTokens.selectedTrailingIconColor
                      : ExpressiveInputChipTokens.unselectedTrailingIconColor,
                ),
          side: selected
              ? BorderSide.none
              : BorderSide(
                  color: enabled
                      ? c.role(ExpressiveInputChipTokens.unselectedOutlineColor)
                      : faded(
                          ExpressiveInputChipTokens
                              .disabledUnselectedOutlineColor,
                          ExpressiveInputChipTokens
                              .disabledUnselectedOutlineOpacity,
                        ),
                  width: ExpressiveInputChipTokens.unselectedOutlineWidth,
                ),
          elevation: const ExpressiveStateElevation(
            rest: ExpressiveInputChipTokens.containerElevation,
            dragged: ExpressiveInputChipTokens.draggedContainerElevation,
          ),
        );
    }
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
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'trailingIcon',
          trailingIcon,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onDeleted', onDeleted))
      ..add(StringProperty('deleteLabel', deleteLabel, defaultValue: null))
      ..add(FlagProperty('elevated', value: elevated, ifTrue: 'elevated'))
      ..add(FlagProperty('morph', value: morph, ifTrue: 'morph'))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// What one chip draws with: its `*Defaults`' colours, border and
/// elevation for its state.
class _ChipStyle {
  const _ChipStyle({
    required this.shape,
    required this.font,
    required this.iconSize,
    required this.container,
    required this.labelColor,
    required this.leadingColor,
    required this.trailingColor,
    required this.side,
    required this.elevation,
  });

  final ExpressiveShapeKey shape;
  final ExpressiveTypeKey font;
  final double iconSize;
  final Color container;
  final Color labelColor;
  final Color leadingColor;
  final Color trailingColor;
  final BorderSide side;
  final ExpressiveStateElevation elevation;

  /// This with [theme]'s properties for [states] over it: the content colour
  /// paints the label and both icons, the outline colour recolours the
  /// outline where there is one.
  _ChipStyle themed(
    ExpressiveComponentThemeData theme,
    Set<WidgetState> states,
  ) {
    if (theme.isEmpty) return this;
    Color content(Color fallback) => ExpressiveComponentThemeData.resolve(
      theme.foregroundColor,
      states,
      fallback,
    );
    return _ChipStyle(
      shape: shape,
      font: font,
      iconSize: iconSize,
      container: ExpressiveComponentThemeData.resolve(
        theme.backgroundColor,
        states,
        container,
      ),
      labelColor: content(labelColor),
      leadingColor: content(leadingColor),
      trailingColor: content(trailingColor),
      side: side.style == BorderStyle.none || side.width <= 0
          ? side
          : side.copyWith(
              color: ExpressiveComponentThemeData.resolve(
                theme.outline,
                states,
                side.color,
              ),
            ),
      elevation: elevation,
    );
  }
}

/// An icon of a selectable chip (`AnimatingChipContent`): it springs
/// open from its edge and fades in when it gains content, and closes and
/// fades out when it loses it, keeping the last content while it goes
/// (`rememberRetainedState`). Compose's specs: expand fast spatial, fade in
/// slow effects, shrink default effects, fade out fast effects; the
/// morphing overload fades both ways on default effects and shrinks on
/// fast spatial.
class _ChipSlot extends StatefulWidget {
  const _ChipSlot({
    required this.alignment,
    required this.morph,
    required this.child,
  });

  final AlignmentDirectional alignment;
  final bool morph;
  final Widget? child;

  @override
  State<_ChipSlot> createState() => _ChipSlotState();
}

class _ChipSlotState extends State<_ChipSlot> {
  Widget? _retained;

  @override
  Widget build(BuildContext context) {
    final visible = widget.child != null;
    if (visible) _retained = widget.child;
    final target = visible ? 1.0 : 0.0;
    final sizeMotion = visible || widget.morph
        ? ExpressiveMotionKey.fastSpatial
        : ExpressiveMotionKey.defaultEffects;
    final ExpressiveMotionKey fadeMotion;
    if (widget.morph) {
      fadeMotion = ExpressiveMotionKey.defaultEffects;
    } else {
      fadeMotion = visible
          ? ExpressiveMotionKey.slowEffects
          : ExpressiveMotionKey.fastEffects;
    }
    return ExpressiveSpringValue(
      value: target,
      motion: sizeMotion,
      builder: (context, size, _) => ExpressiveSpringValue(
        value: target,
        motion: fadeMotion,
        builder: (context, alpha, _) {
          final retained = _retained;
          if (retained == null || (!visible && size <= 0)) {
            return const SizedBox.shrink();
          }
          return ClipRect(
            child: Align(
              alignment: widget.alignment,
              widthFactor: size.clamp(0.0, 1.0),
              heightFactor: 1,
              child: Opacity(opacity: alpha.clamp(0.0, 1.0), child: retained),
            ),
          );
        },
      ),
    );
  }
}

/// An input chip's remove target: over its close glyph, announced as
/// removing the chip.
class _RemoveTarget extends StatelessWidget {
  const _RemoveTarget({
    required this.label,
    required this.chipLabel,
    required this.onDeleted,
  });

  final String? label;
  final String chipLabel;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) => Semantics(
    // Its own node, over its own target, not the chip's or the tag's round
    // it.
    container: true,
    button: true,
    enabled: onDeleted != null,
    label: label ?? ExpressiveLocalizations.of(context).removeChip(chipLabel),
    // No layer of its own (Compose's InputChip trailing icon has no
    // indication): a square over the glyph's target would be a box nothing
    // on screen explains. The pointer still says it presses, as the chip's
    // body says it: the adaptive clickable cursor (the hand on the web, the
    // platform's arrow in a desktop app).
    child: MouseRegion(
      cursor: onDeleted == null
          ? MouseCursor.defer
          : WidgetStateMouseCursor.adaptiveClickable,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onDeleted,
      ),
    ),
  );
}

/// [child]'s semantics cut [cut] short at its end edge: an input chip's
/// node, short of its remove target.
class _SemanticsEndCut extends SingleChildRenderObjectWidget {
  const _SemanticsEndCut({required this.cut, required super.child});

  final double cut;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSemanticsEndCut(cut, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderSemanticsEndCut)
      ..cut = cut
      ..textDirection = Directionality.of(context);
  }
}

class _RenderSemanticsEndCut extends RenderProxyBox {
  _RenderSemanticsEndCut(this._cut, this._textDirection);

  double _cut;
  set cut(double value) {
    if (value == _cut) return;
    _cut = value;
    markNeedsSemanticsUpdate();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsSemanticsUpdate();
  }

  @override
  Rect? describeSemanticsClip(RenderObject? child) {
    final keep = math.max(0.0, size.width - _cut);
    return _textDirection == TextDirection.ltr
        ? Rect.fromLTWH(0, 0, keep, size.height)
        : Rect.fromLTWH(size.width - keep, 0, keep, size.height);
  }
}

/// Chips in a row: flowing onto more lines when they do not fit (Compose's
/// `FlowRow` the chip samples use), or, [scrollable], one line that
/// scrolls sideways. 8dp apart (`ExpressiveChipBehavior.horizontalSpacing`), line
/// to line too: the touch targets take the space between the containers
/// ([RawChipGroup]).
///
/// A scrolling row belongs edge to edge, so the chips cut off at the
/// screen's edge rather than at the page's margin (which reads as
/// truncation): place it outside the page's padding and give that padding
/// to [padding], inside the scroll.
///
/// ```dart
/// ExpressiveChipRow(children: [ExpressiveChip(const Text('Open now'), selected: open, onPressed: () => setState(() => open = !open))])
/// ```
class ExpressiveChipRow extends StatelessWidget {
  /// A row of chip [children], flowing onto more lines or, when [scrollable], scrolling sideways.
  const ExpressiveChipRow({
    required this.children,
    this.scrollable = false,
    this.padding,
    super.key,
  });

  /// The chips, in reading order.
  final List<Widget> children;

  /// One sideways-scrolling line instead of wrapping.
  final bool scrollable;

  /// Space around the chips inside the scroll ([scrollable] only): the
  /// page's side margin, so the first and last chip line up with the page
  /// at rest and the chips scroll to the screen's edge.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    if (!scrollable) {
      return RawChipGroup(
        spacing: ExpressiveChipBehavior.horizontalSpacing,
        runSpacing: ExpressiveChipBehavior.horizontalSpacing,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(spacing: ExpressiveSpacing.s8, children: children),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('scrollable', value: scrollable, ifTrue: 'scrollable'))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry?>(
          'padding',
          padding,
          defaultValue: null,
        ),
      );
  }
}

/// An input chip and its remove target, side by side in a [Stack]: to a
/// parent that lays out controls by their containers ([RawChipGroup]) its container is
/// the chip body's, not the box round both targets. It takes no node and
/// sends no hit elsewhere: the body and the remove target take their own.
class _InputChipFace extends SingleChildRenderObjectWidget {
  const _InputChipFace({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderInputChipFace();
}

class _RenderInputChipFace extends RenderTapTargetPadding {
  _RenderInputChipFace() : super(Size.zero);

  // The body's target as it last placed its container, through the body's
  // single-child wrappers, by layout offsets alone: a parent reads this in
  // its own layout, where its grandchildren's sizes are not its to read.
  @override
  Rect? get visibleRect {
    final stack = child;
    if (stack == null) return super.visibleRect;
    RenderObject? node;
    stack.visitChildren((child) {
      node ??= child;
    });
    var offset = (stack.parentData! as BoxParentData).offset;
    while (node != null) {
      final current = node!;
      final data = current.parentData;
      if (data is BoxParentData) offset += data.offset;
      if (current is RenderTapTargetPadding) {
        return current.visibleRect?.shift(offset) ?? super.visibleRect;
      }
      RenderObject? next;
      var count = 0;
      current.visitChildren((child) {
        next = child;
        count++;
      });
      node = count == 1 ? next : null;
    }
    return super.visibleRect;
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {}

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position) ||
        !hitTestChildren(result, position: position)) {
      return false;
    }
    result.add(BoxHitTestEntry(this, position));
    return true;
  }
}
