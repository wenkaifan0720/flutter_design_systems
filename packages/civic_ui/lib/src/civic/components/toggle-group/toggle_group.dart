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

/// An option of a [CivicToggleGroup] or a [CivicSegmentedControl].
@immutable
class CivicSegment<T> {
  /// An option with [label].
  const CivicSegment({
    required this.value,
    required this.label,
    this.labelWidget,
    this.icon,
    this.enabled = true,
    this.semanticLabel,
  });

  /// The value it stands for.
  final T value;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it can be selected.
  final bool enabled;

  /// The name for a screen reader; [label] when null.
  final String? semanticLabel;
}

/// Buttons that are each on or off, such as to show closed items and drafts in
/// a list.
///
/// When only one can be on, use a [CivicSegmentedControl]. For a question in a
/// form, use a [CivicCheckboxGroup]. Buttons that don't fit go to the next
/// line.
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
  /// A group of buttons that are each on or off.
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

  /// The options, in order.
  final List<CivicSegment<T>> segments;

  /// The values that are on.
  final Set<T> selected;

  /// Called with all the values that are on after a press; null disables it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// The label.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// Whether the label is larger, for a question that isn't one of several
  /// fields in a form.
  final bool isQuestion;

  /// Whether all of them can be off.
  final bool emptySelectionAllowed;

  /// Its style, over [CivicThemeData.toggleStyle].
  ///
  /// Also uses `depth` and `tapTargetSize`.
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

/// Builds both [CivicToggleGroup] and [CivicSegmentedControl].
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
                child: RawRadioButton<T>(
                  value: v,
                  focusNode: node,
                  groupRegistry: RadioGroup.maybeOf<T>(context),
                  enabled: enabled,
                  builder: (context, radio, radioStates) => Semantics(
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
                              // Under a mouse a name one picks stays as it
                              // is.
                              ...radioStates.difference(const {
                                WidgetState.hovered,
                              }),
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

/// Selects the first or the last option that can be selected.
class _CivicEndIntent extends Intent {
  const _CivicEndIntent({required this.last});

  final bool last;
}

/// The options of a [CivicSegmentedControl], with a focus node for each.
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

/// Buttons side by side, of which one is selected, such as to see a week, a
/// month or a year.
///
/// Use it for two to five short labels. For a question in a form, use a
/// [CivicRadioGroup]. Buttons that don't fit go to the next line.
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
  /// Buttons of which one is selected.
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

  /// The options, in order.
  final List<CivicSegment<T>> segments;

  /// The selected value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// Whether the label is larger, for a question that isn't one of several
  /// fields in a form.
  final bool isQuestion;

  /// Its style, over [CivicThemeData.toggleStyle].
  ///
  /// Also uses `depth` and `tapTargetSize`.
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
