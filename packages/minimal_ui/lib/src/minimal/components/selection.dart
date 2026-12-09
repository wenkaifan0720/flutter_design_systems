/// Single-choice rows and the hairline group that holds them.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/field.dart';
import '../helpers/press_feedback.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'pressable.dart';

/// One option of a single choice: a 44 px hairline row — an optional
/// leading glyph or mark, the title (and a quiet subtitle), and the check at
/// the end when it is its group's value, its title then in the full text colour at
/// medium weight (once the group has a choice, the other titles stay muted).
/// The row draws its own bottom rule, like every Minimal row: it stands in a
/// [MinimalSelectionGroup] of the same type, never in a `MinimalListSection`.
///
/// It is a radio of its group's [RadioGroup] and announces itself as one of
/// a mutually exclusive set, checked or not. [enabled] false, or the group's
/// null `onChanged`, disables it.
///
/// ```dart
/// MinimalSelectionGroup(value: repeat, onChanged: setRepeat, children: const [MinimalChoiceRow(value: 'daily', title: Text('Every day')), MinimalChoiceRow(value: 'weekly', title: Text('Once a week'))])
/// ```
class MinimalChoiceRow<T> extends StatelessWidget {
  /// A row that can be chosen.
  const MinimalChoiceRow({
    super.key,
    required this.value,
    required this.title,
    this.subtitle,
    this.leading,
    this.content,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
  });

  /// What choosing it hands the group's `onChanged`; the row is checked when
  /// it equals the group's `value`.
  final T value;

  /// What it is.
  final Widget title;

  /// A line under the title.
  final Widget? subtitle;

  /// A glyph, a swatch or an avatar before the title.
  final Widget? leading;

  /// Replaces the title and subtitle with richer content; the row keeps its
  /// padding, its check and its hit target, and [title] stays what a
  /// screen reader hears.
  final Widget? content;

  /// Whether it can be chosen; the group's null `onChanged` disables every
  /// row.
  final bool enabled;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final subtitle = this.subtitle;
    final leading = this.leading;
    final content = this.content;
    final group = context.dependOnInheritedWidgetOfExactType<_ChoiceScope<T>>();
    assert(
      group != null,
      'A MinimalChoiceRow<$T> stands in a MinimalSelectionGroup<$T>.',
    );
    final selected = group != null && group.value == value;
    final enabled = this.enabled && (group?.enabled ?? false);
    final inset = group?.padding ?? EdgeInsets.zero;
    // Minimal says a choice in ink and weight: the chosen row's words in the
    // full ink at medium weight, the rest of its group muted.
    final ink = (group?.choosing ?? false) && !selected
        ? t.mutedForeground
        : t.foreground;
    final face = Semantics(
      label: content == null ? null : minimalSlotText(title),
      child: Container(
        constraints: BoxConstraints(minHeight: t.rowHeight),
        padding: inset.add(
          const EdgeInsets.symmetric(vertical: MinimalSpacing.s8),
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading,
              const SizedBox.square(dimension: MinimalFieldMetrics.rowIconGap),
            ],
            Expanded(
              child:
                  content ??
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      minimalCapLabel(
                        minimalText(
                          title,
                          style: (selected ? t.body.medium : t.body).c(ink),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (subtitle != null)
                        minimalText(subtitle, style: t.caption, maxLines: 2),
                    ],
                  ),
            ),
            const SizedBox.square(dimension: MinimalSpacing.s12),
            SizedBox(
              width: MinimalIconSize.i18,
              // The chosen row's check is in its words' ink, not the accent's.
              child: selected ? MinimalGlyph(RawGlyph.check, color: ink) : null,
            ),
          ],
        ),
      ),
    );
    final registry = group == null ? null : RadioGroup.maybeOf<T>(context);
    // Painted over the row's foot, so the row's words and check are centred
    // on the whole row. Outside the press, so a disabled row dims its words
    // and keeps its rule as strong as its neighbours'.
    return Container(
      foregroundDecoration: BoxDecoration(border: Border(bottom: t.rule)),
      child: registry == null
          ? MinimalPressable(
              onPressed: null,
              enabled: false,
              radius: 0,
              outset: MinimalFieldMetrics.rowReach,
              checked: false,
              inMutuallyExclusiveGroup: true,
              child: face,
            )
          : _ChoiceRadio<T>(
              value: value,
              registry: registry,
              enabled: enabled,
              focusNode: focusNode,
              autofocus: autofocus,
              child: face,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A single choice set out as hairline rows: a rule over the first
/// [MinimalChoiceRow], each row's own rule under it, no card and no inset of
/// its own (the page's gutter is the inset). Where the group runs edge to
/// edge (a phone page's lists do), [padding] insets the rows' words and
/// checks while the rules still span the screen. Once a row is chosen the
/// others' titles stay muted, so the choice reads at a glance.
///
/// It is Flutter's [RadioGroup] over its rows, as a `RadioGroup` of
/// `RadioListTile`s is: [value] checks the row whose value it is, and
/// [onChanged] hears the value of the row chosen. ui_core's
/// [RawRadioGroupTraversal] goes round the rows: Tab lands on the checked row
/// (the first row Tab can reach while there is none) and leaves the group
/// next; the arrow keys choose the next or the previous row, skipping
/// disabled ones and wrapping at the ends, and Space chooses the focused row.
/// A tap, Enter or Space on the checked row calls [onChanged] with its value
/// again, so a sheet that closes on a choice closes on the checked row too.
///
/// ```dart
/// MinimalSelectionGroup(value: part, onChanged: setPart, children: [MinimalChoiceRow(value: 'am', title: Text('Morning')), MinimalChoiceRow(value: 'pm', title: Text('Evening'))])
/// ```
class MinimalSelectionGroup<T> extends StatelessWidget {
  /// A group of choice rows.
  const MinimalSelectionGroup({
    super.key,
    required this.value,
    required this.onChanged,
    required this.children,
    this.padding = EdgeInsets.zero,
  });

  /// The checked row's value; null, or a value no row has, checks none.
  final T? value;

  /// Called with the value of the row chosen; null disables every row.
  final ValueChanged<T>? onChanged;

  /// The rows.
  final List<MinimalChoiceRow<T>> children;

  /// The side padding of every row's words and check; the rules run the
  /// group's whole width. None by default: pass the screen's gutter when the
  /// group runs edge to edge.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final value = this.value;
    final onChanged = this.onChanged;
    final choosing = value != null && children.any((row) => row.value == value);
    return RadioGroup<T>(
      groupValue: value,
      // Each row's radio toggles, so pressing the checked row reaches the
      // group as null: that row is chosen again.
      onChanged: (chosen) {
        final pick = chosen ?? value;
        if (pick != null) onChanged?.call(pick);
      },
      child: RawRadioGroupTraversal<T>(
        child: Container(
          decoration: BoxDecoration(border: Border(top: t.rule)),
          child: _ChoiceScope<T>(
            value: value,
            enabled: onChanged != null,
            padding: padding,
            choosing: choosing,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(
        IterableProperty<T>('children', [
          for (final row in children) row.value,
        ]),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      );
  }
}

/// What a [MinimalSelectionGroup] hands its rows: its value, whether it takes
/// a choice, and the rows' side padding.
class _ChoiceScope<T> extends InheritedWidget {
  const _ChoiceScope({
    required this.value,
    required this.enabled,
    required this.padding,
    required this.choosing,
    required super.child,
  });

  final T? value;
  final bool enabled;
  final EdgeInsetsGeometry padding;

  /// Whether one of the group's rows is chosen: the others' words then stay
  /// in the muted text colour.
  final bool choosing;

  @override
  bool updateShouldNotify(_ChoiceScope<T> old) =>
      value != old.value ||
      enabled != old.enabled ||
      padding != old.padding ||
      choosing != old.choosing;
}

/// A [MinimalChoiceRow] in its [MinimalSelectionGroup]: a radio of the group,
/// drawn as a row press draws, its overlay and ring over the row's reach.
class _ChoiceRadio<T> extends StatefulWidget {
  const _ChoiceRadio({
    required this.value,
    required this.registry,
    required this.enabled,
    required this.focusNode,
    required this.autofocus,
    required this.child,
  });

  final T value;
  final RadioGroupRegistry<T> registry;
  final bool enabled;
  final FocusNode? focusNode;
  final bool autofocus;
  final Widget child;

  @override
  State<_ChoiceRadio<T>> createState() => _ChoiceRadioState<T>();
}

class _ChoiceRadioState<T> extends State<_ChoiceRadio<T>> {
  FocusNode? _own;
  // A pointer can hover even when touch was the last input, as over a
  // pressable.
  bool _hover = false;

  FocusNode get _node => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    // The target is the outermost layer, as a pressable's: the area a tap
    // reaches is the box a screen reader outlines.
    return minimalInlineNode(
      context,
      RawTapTargetPadding(
        alignment:
            MinimalTapAlignment.maybeOf(context) ?? AlignmentDirectional.center,
        child: Semantics(
          enabled: enabled,
          child: MergeSemantics(
            child: RawRadio<T>(
              value: widget.value,
              // The arrow, as over every Minimal control but a link.
              mouseCursor: const WidgetStatePropertyAll<MouseCursor>(
                SystemMouseCursors.basic,
              ),
              toggleable: true,
              focusNode: _node,
              autofocus: widget.autofocus,
              groupRegistry: widget.registry,
              enabled: enabled,
              builder: (context, radio) {
                final pressed = enabled && radio.downPosition != null;
                final focused =
                    enabled && radio.states.contains(WidgetState.focused);
                return MouseRegion(
                  onEnter: (_) => setState(() => _hover = true),
                  onExit: (_) => setState(() => _hover = false),
                  // The whole row takes the press, its gaps too.
                  child: MetaData(
                    behavior: HitTestBehavior.opaque,
                    child: MinimalPressFeedback(
                      states: minimalStates(
                        enabled: enabled,
                        pressed: pressed,
                        hovered: enabled && _hover,
                        focused: focused,
                        selected: radio.value ?? false,
                      ),
                      enabled: enabled,
                      pressed: pressed,
                      focused: focused,
                      radius: 0,
                      outset: MinimalFieldMetrics.rowReach,
                      child: widget.child,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
