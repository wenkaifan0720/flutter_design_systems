import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/choice_face.dart';
import '../../parts/corners.dart';
import '../../parts/field_frame.dart';
import '../../parts/fit_row.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// One choice of a [CivicToggleGroup] or a [CivicSegmentedControl]: its
/// [value], the [label] it says and an optional [icon] before the text.
@immutable
class CivicSegment<T> {
  /// A choice saying [label].
  const CivicSegment({
    required this.value,
    required this.label,
    this.labelWidget,
    this.icon,
    this.enabled = true,
    this.semanticLabel,
  });

  /// What choosing it gives the group.
  final T value;

  /// Its text. Always shown: a glyph alone says nothing to many readers.
  final String label;

  /// What stands in place of [label]'s words (a label with a count, words in
  /// two styles); null shows [label], which stays its name to a screen
  /// reader.
  final Widget? labelWidget;

  /// A glyph before the text.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;

  /// What a screen reader says for it where its text says less ("Small"
  /// for "S"); null says [label].
  final String? semanticLabel;
}

/// Several choices that each turn on or off: a row of surfaces in the
/// button's material, each saying what it does, those turned on solid in
/// the action colour with a tick before their words. Use it for settings
/// that act at once and combine (Show closed, Show drafts); for one answer
/// of several use [CivicSegmentedControl] or radios, for a question on a
/// form use checkboxes.
///
/// Tab reaches the group once; the arrow keys move along it, Space and
/// Enter turn the surface on or off. Where the surfaces do not fit one row (a
/// phone, large text) they wrap into the fewest rows that hold them,
/// balanced (four as two and two, never three and one), each row the whole
/// width; where no two fit side by side they stack, one to a row. No word is
/// ever cut.
///
/// Reads [CivicStyle]'s fill, foreground and edge by state (selected among
/// them), padding, textStyle and corners (or shape): its `style:`, then
/// [CivicThemeData.toggleStyle]. The surfaces' solid edge, the tick and the
/// focus are the look's.
///
/// ```dart
/// CivicToggleGroup<String>(
///   labelText: 'Show',
///   segments: const [
///     CivicSegment(value: 'closed', label: 'Closed'),
///     CivicSegment(value: 'drafts', label: 'Drafts'),
///   ],
///   selected: shown,
///   onSelectionChanged: (next) => setState(() => shown = next),
/// )
/// ```
class CivicToggleGroup<T> extends StatelessWidget {
  /// A group of toggles.
  const CivicToggleGroup({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.isQuestion = false,
    this.emptySelectionAllowed = true,
    this.style,
  });

  /// The choices, in reading order.
  final List<CivicSegment<T>> segments;

  /// The values turned on.
  final Set<T> selected;

  /// Called with the values on after a press; null disables the group.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// What the group sets; a screen reader names the group with it.
  final String? labelText;

  /// How to use it.
  final String? helperText;

  /// What to fix; null while the choice is fine.
  final String? errorText;

  /// Whether the label is a question of its own on a page that asks a few
  /// (Which days suit you?): it stands at a fieldset's legend size, as a
  /// question's does; else in the body's weight, as every field's label.
  final bool isQuestion;

  /// Whether every surface may be turned off.
  final bool emptySelectionAllowed;

  /// Overrides for the surfaces' look.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) => _CivicChoiceGroup<T>(
    segments: segments,
    selected: selected,
    onSelectionChanged: onSelectionChanged,
    multiSelectionEnabled: true,
    emptySelectionAllowed: emptySelectionAllowed,
    joined: false,
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    isQuestion: isQuestion,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// The toggle group and the segmented control, as one: the surfaces, their
/// layout and their frame. Plumbing.
class _CivicChoiceGroup<T> extends StatelessWidget {
  const _CivicChoiceGroup({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
    required this.multiSelectionEnabled,
    required this.emptySelectionAllowed,
    required this.joined,
    this.labelText,
    this.helperText,
    this.errorText,
    this.isQuestion = false,
    this.style,
  });

  final List<CivicSegment<T>> segments;
  final Set<T> selected;
  final ValueChanged<Set<T>>? onSelectionChanged;
  final bool multiSelectionEnabled;
  final bool emptySelectionAllowed;
  final bool joined;
  final String? labelText;
  final String? helperText;
  final String? errorText;

  final bool isQuestion;
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    // Each segment's least target: the tap floor where it stands.
    final floor = RawTapTargets.of(context).sizeOn();
    final byValue = {for (final s in segments) s.value: s};
    final change = onSelectionChanged;
    String labelOf(T v) =>
        byValue[v]?.semanticLabel ?? byValue[v]?.label ?? '$v';
    Widget layout(BuildContext context, List<Widget> items) {
      final row = CivicFitRow(
        spacing: joined ? 2 : CivicSpacing.s8,
        equal: joined,
        stretch: joined,
        children: items,
      );
      // A segmented control is one band: its outer corners round, its
      // seams square; its faces take its corners, concentric, and an app's
      // side strokes round the band as well as each face.
      if (!joined) return row;
      final so = RawStyleOf(
        [style, t.toggleStyle],
        {
          if (change == null) WidgetState.disabled,
          if (errorText != null || RawInputDecorator.isErrorOf(context))
            WidgetState.error,
        },
      );
      final band = civicShape(t, so, RawCorner.small);
      final clipped = ClipPath.shape(shape: band, child: row);
      return switch (civicSignalSide(t, so) ?? so.side) {
        final side? => DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(shape: band.copyWith(side: side)),
          child: clipped,
        ),
        null => clipped,
      };
    }

    Widget face(BuildContext context, T value, Set<WidgetState> states) {
      final segment = byValue[value];
      final icon = segment?.icon;
      final face = CivicChoiceSurface(
        states: {
          ...states,
          if (errorText != null || RawInputDecorator.isErrorOf(context))
            WidgetState.error,
        },
        styles: [style, t.toggleStyle],
        corner: joined ? null : RawCorner.small,
        nested: joined,
        // The faces stand the same whatever is chosen.
        reserveTickSpace: true,
        leading: switch (icon) {
          final glyph? => IconTheme.merge(
            data: const IconThemeData(applyTextScaling: true),
            child: glyph,
          ),
          null => null,
        },
        child: segment?.labelWidget ?? Text(segment?.label ?? '$value'),
      );
      // A band's faces fill their equal shares, seam to seam.
      return RawTapTargetPadding(
        minSize: civicTapTarget(
          context,
          RawStyleOf([style, t.toggleStyle], const {}),
        ),
        child: joined ? SizedBox(width: double.infinity, child: face) : face,
      );
    }

    final Widget group;
    if (multiSelectionEnabled) {
      group = RawSegmentedButton<T>(
        options: [for (final s in segments) s.value],
        selected: selected,
        onSelectionChanged: change,
        multiSelectionEnabled: true,
        emptySelectionAllowed: emptySelectionAllowed,
        isEnabled: (v) => byValue[v]?.enabled ?? false,
        labelOf: labelOf,
        semanticLabel: labelText,
        minimumSize: floor,
        layoutBuilder: layout,
        itemBuilder: face,
      );
    } else {
      final value = selected.isEmpty ? null : selected.first;
      group = Semantics(
        container: true,
        explicitChildNodes: true,
        label: labelText,
        child: _CivicSegmentRadios<T>(
          values: [for (final s in segments) s.value],
          value: value,
          onChanged: change == null ? null : (v) => change({v}),
          isEnabled: (v) => byValue[v]?.enabled ?? false,
          layout: layout,
          // Each segment a radio of the band's RadioGroup; Home and End
          // choose the first and the last.
          item: (context, v, node, enabled, jump) => Shortcuts(
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.home): _CivicEndIntent(
                last: false,
              ),
              SingleActivator(LogicalKeyboardKey.end): _CivicEndIntent(
                last: true,
              ),
            },
            child: Actions(
              actions: {
                _CivicEndIntent: CallbackAction<_CivicEndIntent>(
                  onInvoke: (intent) {
                    jump(intent.last);
                    return null;
                  },
                ),
              },
              child: MergeSemantics(
                child: RawRadio<T>(
                  value: v,
                  mouseCursor: WidgetStateMouseCursor.clickable,
                  toggleable: false,
                  focusNode: node,
                  autofocus: false,
                  groupRegistry: RadioGroup.maybeOf<T>(context),
                  enabled: enabled,
                  builder: (context, radio) => Semantics(
                    label: labelOf(v),
                    child: ExcludeSemantics(
                      // All of it takes a press, its gaps too, as RawRadio's
                      // detector finds only what the face paints.
                      child: Listener(
                        behavior: HitTestBehavior.opaque,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: floor.width,
                            minHeight: floor.height,
                          ),
                          child: Center(
                            widthFactor: 1,
                            heightFactor: 1,
                            child: face(context, v, {
                              ...radio.states,
                              if (radio.downPosition != null)
                                WidgetState.pressed,
                            }),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    if (labelText == null && helperText == null && errorText == null) {
      return group;
    }
    return RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      builder: (context, parts) =>
          CivicFieldFrame(parts: parts, isLegend: isQuestion),
      child: group,
    );
  }
}

/// Home or End: choose the first answer that can be chosen, or the last.
class _CivicEndIntent extends Intent {
  const _CivicEndIntent({required this.last});

  final bool last;
}

/// A segmented control's answers as a radio group. It owns a node for each
/// answer so that Home and End can move focus to the answer they choose.
class _CivicSegmentRadios<T> extends StatefulWidget {
  const _CivicSegmentRadios({
    required this.values,
    required this.value,
    required this.onChanged,
    required this.isEnabled,
    required this.layout,
    required this.item,
  });

  final List<T> values;
  final T? value;
  final ValueChanged<T>? onChanged;
  final bool Function(T value) isEnabled;
  final Widget Function(BuildContext context, List<Widget> items) layout;
  final Widget Function(
    BuildContext context,
    T value,
    FocusNode node,
    bool enabled,
    ValueChanged<bool> jump,
  )
  item;

  @override
  State<_CivicSegmentRadios<T>> createState() => _CivicSegmentRadiosState<T>();
}

class _CivicSegmentRadiosState<T> extends State<_CivicSegmentRadios<T>> {
  final _nodes = <T, FocusNode>{};

  @override
  void didUpdateWidget(_CivicSegmentRadios<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final gone = _nodes.keys.toSet().difference(widget.values.toSet());
    if (gone.isEmpty) return;
    final nodes = [for (final value in gone) _nodes.remove(value)!];
    // Their faces leave the tree in this frame; dispose the nodes after it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final node in nodes) {
        node.dispose();
      }
    });
  }

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _node(T value) => _nodes.putIfAbsent(
    value,
    () => FocusNode(debugLabel: 'CivicSegmentedControl $value'),
  );

  void _jump(bool last) {
    final change = widget.onChanged;
    final open = widget.values.where(widget.isEnabled);
    if (change == null || open.isEmpty) return;
    final to = last ? open.last : open.first;
    if (to != widget.value) change(to);
    _nodes[to]?.requestFocus();
  }

  // Flutter's radio group, with ui_core's keyboard fix round the segments.
  // A segment's value may be null; its radios are not toggleable, so the
  // group never clears the choice.
  @override
  Widget build(BuildContext context) => RadioGroup<T>(
    groupValue: widget.value,
    onChanged: (next) {
      if (next != widget.value) widget.onChanged?.call(next as T);
    },
    child: RawRadioGroupTraversal<T>(
      child: Builder(
        builder: (context) => widget.layout(context, [
          for (final value in widget.values)
            KeyedSubtree(
              key: ObjectKey(value),
              child: widget.item(
                context,
                value,
                _node(value),
                widget.onChanged != null && widget.isEnabled(value),
                _jump,
              ),
            ),
        ]),
      ),
    ),
  );
}

/// One answer of a few (two to five, said in a word or two each), all shown
/// at once as one band of surfaces: the chosen surface solid in the action colour
/// with a tick before its text, the others the action's tint. Use it to
/// switch what a page shows (Week, Month, Year); for a question on a form
/// use radios, which hold a hint for each answer.
///
/// Tab reaches the band once, at the answer chosen; the arrow keys choose
/// as they move, as a platform's segmented control does. The surfaces share
/// the band equally where that fits; where it does not but every answer's
/// words do, the band stays one row and each surface takes its text and a
/// share of the space left, so three one-word answers (System, Light, Dark)
/// stay one row on a phone. Where one row does not hold them, the answers
/// wrap into the fewest rows that do, balanced (four as two and two), each
/// row the whole width; where no two fit side by side they stack.
///
/// Reads [CivicStyle]'s fill, foreground and edge by state (selected among
/// them), padding, textStyle and corners (or shape, the band's outer
/// corners): its `style:`, then [CivicThemeData.toggleStyle].
///
/// ```dart
/// CivicSegmentedControl<String>(
///   labelText: 'Period',
///   segments: const [
///     CivicSegment(value: 'week', label: 'Week'),
///     CivicSegment(value: 'month', label: 'Month'),
///   ],
///   value: period,
///   onChanged: (next) => setState(() => period = next),
/// )
/// ```
class CivicSegmentedControl<T> extends StatelessWidget {
  /// A segmented control.
  const CivicSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.isQuestion = false,
    this.style,
  });

  /// The answers, in reading order.
  final List<CivicSegment<T>> segments;

  /// The answer chosen; null while none is.
  final T? value;

  /// Called with the answer chosen; null disables the control.
  final ValueChanged<T>? onChanged;

  /// What the control sets; a screen reader names the group with it.
  final String? labelText;

  /// How to use it.
  final String? helperText;

  /// What to fix; null while the answer is fine.
  final String? errorText;

  /// Whether the label is a question of its own on a page that asks a few
  /// (Which days suit you?): it stands at a fieldset's legend size, as a
  /// question's does; else in the body's weight, as every field's label.
  final bool isQuestion;

  /// Overrides for the surfaces' look.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final value = this.value;
    return _CivicChoiceGroup<T>(
      segments: segments,
      selected: {?value},
      onSelectionChanged: change == null
          ? null
          : (next) {
              if (next.isNotEmpty) change(next.first);
            },
      multiSelectionEnabled: false,
      emptySelectionAllowed: false,
      joined: true,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      isQuestion: isQuestion,
      style: style,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
