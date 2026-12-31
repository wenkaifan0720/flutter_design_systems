/// Rows of which one can be chosen.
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

/// A row in a [MinimalSelectionGroup], with a check mark when it is the chosen
/// one.
///
/// ```dart
/// MinimalSelectionGroup(value: repeat, onChanged: setRepeat, children: const [MinimalChoiceRow(value: 'daily', title: Text('Every day')), MinimalChoiceRow(value: 'weekly', title: Text('Once a week'))])
/// ```
class MinimalChoiceRow<T> extends StatelessWidget {
  /// A row of [value], titled [title].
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

  /// Its value; the row is chosen when the group has the same.
  final T value;

  /// The title.
  final Widget title;

  /// A second line.
  final Widget? subtitle;

  /// Something at the start: an icon or an avatar.
  final Widget? leading;

  /// Your own content in place of [title] and [subtitle]; a screen reader still
  /// reads [title].
  final Widget? content;

  /// Whether it can be chosen.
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
    // Painted over the row's foot, so the row's words and check are centred
    // on the whole row. Inside the press, so the focus ring goes over it;
    // outside in a disabled row, which dims its words and keeps its rule as
    // strong as its neighbours'.
    final rule = BoxDecoration(border: Border(bottom: t.rule));
    final face = Semantics(
      label: content == null ? null : minimalSlotText(title),
      child: Container(
        foregroundDecoration: enabled ? rule : const BoxDecoration(),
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
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: enabled ? const BoxDecoration() : rule,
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

/// A list of rows of which one can be chosen, with lines between them.
///
/// It is one Tab stop; the arrow keys choose the next or previous row. Pressing
/// the chosen row calls [onChanged] again, so that a sheet can close on any
/// row.
///
/// ```dart
/// MinimalSelectionGroup(value: part, onChanged: setPart, children: [MinimalChoiceRow(value: 'am', title: Text('Morning')), MinimalChoiceRow(value: 'pm', title: Text('Evening'))])
/// ```
class MinimalSelectionGroup<T> extends StatelessWidget {
  /// A group with the rows [children].
  const MinimalSelectionGroup({
    super.key,
    required this.value,
    required this.onChanged,
    required this.children,
    this.padding = EdgeInsets.zero,
  });

  /// The value of the chosen row; null when there is none.
  final T? value;

  /// Called with the value of the row pressed; null disables all of them.
  final ValueChanged<T>? onChanged;

  /// The rows.
  final List<MinimalChoiceRow<T>> children;

  /// The side padding of the rows; the lines still reach the edges. Pass the
  /// page margin ([MinimalInsets.gutter]) for a group from edge to edge.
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

/// What a [MinimalSelectionGroup] tells its rows.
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

  /// Whether one of the rows is chosen; the text of the others is then grey.
  final bool choosing;

  @override
  bool updateShouldNotify(_ChoiceScope<T> old) =>
      value != old.value ||
      enabled != old.enabled ||
      padding != old.padding ||
      choosing != old.choosing;
}

/// The radio of a [MinimalChoiceRow].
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
            child: RawRadioButton<T>(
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
              builder: (context, radio, radioStates) {
                final pressed = enabled && radio.downPosition != null;
                final focused =
                    enabled && radioStates.contains(WidgetState.focused);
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
