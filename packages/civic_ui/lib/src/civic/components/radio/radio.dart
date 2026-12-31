import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/field_frame.dart';
import '../../parts/option.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// A question with several [CivicRadio] buttons, of which one can be selected.
///
/// ```dart
/// CivicRadioGroup<String>(
///   labelText: 'What kind of vehicle is the permit for?',
///   isPageHeading: true,
///   groupValue: vehicle,
///   onChanged: (value) => setState(() => vehicle = value),
///   children: const [
///     CivicRadio(value: 'car', labelText: 'Car or van'),
///     CivicRadio(
///       value: 'motorcycle',
///       labelText: 'Motorcycle',
///       helperText: 'Includes mopeds and scooters.',
///     ),
///   ],
/// )
/// ```
class CivicRadioGroup<T> extends StatefulWidget {
  /// A question with one answer.
  const CivicRadioGroup({
    super.key,
    required this.groupValue,
    required this.onChanged,
    required this.children,
    this.labelText,
    this.helperText,
    this.errorText,
    this.isPageHeading = false,
    this.isQuestion = false,
  });

  /// The value of the selected button; null for none.
  final T? groupValue;

  /// Called with the new value; null disables all of them.
  final ValueChanged<T?>? onChanged;

  /// The [CivicRadio] buttons, with [CivicRadioDivider]s between them if
  /// needed.
  final List<Widget> children;

  /// The label.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// Whether the label is the heading of the page, for a page with one
  /// question.
  final bool isPageHeading;

  /// Whether the label is larger, for a question that isn't one of several
  /// fields in a form.
  final bool isQuestion;

  @override
  State<CivicRadioGroup<T>> createState() => _CivicRadioGroupState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<T>('groupValue', groupValue, defaultValue: null),
      )
      ..add(ObjectFlagProperty<ValueChanged<T?>>.has('onChanged', onChanged))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty(
          'isPageHeading',
          value: isPageHeading,
          ifTrue: 'page heading',
        ),
      )
      ..add(FlagProperty('isQuestion', value: isQuestion, ifTrue: 'question'));
  }
}

class _CivicRadioGroupState<T> extends State<CivicRadioGroup<T>> {
  @override
  Widget build(BuildContext context) {
    final children = widget.children;
    assert(() {
      final values = [
        for (final child in children)
          if (child is CivicRadio<T>) child.value,
      ];
      return values.toSet().length == values.length;
    }(), 'Each CivicRadio in a group needs its own value.');
    final onChanged = widget.onChanged;
    return RawInputDecorator(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      // A form field round the group puts the group on the error rule.
      isError: RawInputDecorator.isErrorOf(context),
      enabled: onChanged != null,
      builder: (context, parts) => CivicFieldFrame(
        parts: parts,
        isPageHeading: widget.isPageHeading,
        isLegend: widget.isQuestion,
      ),
      // Flutter's radio group: one Tab stop (the chosen answer, else the
      // first), the arrows moving and choosing. ui_core's keyboard fix inside
      // it gives the group its Tab stop when the chosen answer can't be
      // chosen, and swaps Left and Right right to left, until Flutter's own
      // fixes do.
      child: RadioGroup<T>(
        groupValue: widget.groupValue,
        onChanged: onChanged ?? _none,
        child: RawRadioGroupTraversal<T>(
          child: _CivicRadioGroupEnabled(
            error:
                widget.errorText != null ||
                RawInputDecorator.isErrorOf(context),
            enabled: onChanged != null,
            // In an app the answers stand on a card, each a row; on the site
            // they stand on the page, a divider where the page put one.
            child: CivicCardScope.cards(context)
                ? CivicOptionCard(children: children)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    spacing: CivicSpacing.s4,
                    children: children,
                  ),
          ),
        ),
      ),
    );
  }

  static void _none(Object? _) {}
}

/// A radio button with a label, for a [CivicRadioGroup].
///
/// For a larger circle, give it a `CivicStyle.from(fixedSize: const
/// Size.square(40))`.
class CivicRadio<T> extends StatefulWidget {
  /// A radio button for [value].
  const CivicRadio({
    super.key,
    required this.value,
    required this.labelText,
    this.helperText,
    this.enabled = true,
    this.toggleable = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.leading,
  });

  /// The value it stands for, different for each button of a group.
  final T value;

  /// The label.
  final String labelText;

  /// The help text under the label.
  final String? helperText;

  /// Whether it can be selected.
  final bool enabled;

  /// Whether a press on the selected button selects nothing. The group's
  /// `onChanged` then gets null.
  final bool toggleable;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// Its style, over [CivicThemeData.radioStyle].
  ///
  /// Doesn't use `iconSize` and `shadows`.
  final CivicStyle? style;

  /// Something before the label, such as a flag or a [CivicPaletteSwatch]. A
  /// screen reader skips it.
  final Widget? leading;

  @override
  State<CivicRadio<T>> createState() => _CivicRadioState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(StringProperty('labelText', labelText))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('toggleable', value: toggleable, ifTrue: 'toggleable'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('leading', leading, defaultValue: null),
      );
  }
}

class _CivicRadioState<T> extends State<CivicRadio<T>> {
  FocusNode? _own;

  FocusNode get _node => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registry = RadioGroup.maybeOf<T>(context);
    assert(registry != null, 'A CivicRadio stands in a CivicRadioGroup.');
    final label = widget.labelText;
    final helper = widget.helperText;
    // One node for the answer: RawRadio's (checked, one of a group, its focus
    // and its tap), with the words and the hint.
    return MergeSemantics(
      child: RawRadioButton<T>(
        value: widget.value,
        toggleable: widget.toggleable,
        focusNode: _node,
        autofocus: widget.autofocus,
        groupRegistry: registry,
        enabled: widget.enabled && _CivicRadioGroupEnabled.of(context),
        builder: (context, radio, radioStates) => Semantics(
          label: label,
          hint: helper,
          validationResult: _CivicRadioGroupEnabled.hasError(context)
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          child: ExcludeSemantics(
            // All of it takes a press, its gaps too, as RawRadio's
            // detector finds only what the face paints.
            child: Listener(
              behavior: HitTestBehavior.opaque,
              child: CivicOptionContent(
                // RawRadio's states, and pressed while a press is down on it.
                states: {
                  ...radioStates,
                  if (_CivicRadioGroupEnabled.hasError(context))
                    WidgetState.error,
                  if (radio.downPosition != null) WidgetState.pressed,
                },
                mark: radio.value ?? false ? CivicMark.dot : CivicMark.none,
                round: true,
                styles: [widget.style, context.civicTheme.radioStyle],
                labelText: label,
                helperText: helper,
                leading: widget.leading,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Whether the group round an answer takes a choice (its onChanged given).
class _CivicRadioGroupEnabled extends InheritedWidget {
  const _CivicRadioGroupEnabled({
    required this.error,
    required this.enabled,
    required super.child,
  });

  final bool enabled;

  final bool error;

  static bool hasError(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_CivicRadioGroupEnabled>()
          ?.error ??
      false;

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_CivicRadioGroupEnabled>()
          ?.enabled ??
      true;

  @override
  bool updateShouldNotify(_CivicRadioGroupEnabled old) =>
      enabled != old.enabled || error != old.error;
}

/// A word between two radio buttons, such as "or".
class CivicRadioDivider extends StatelessWidget {
  /// The word [label].
  const CivicRadioDivider({super.key, required this.label, this.style});

  /// The word.
  final Widget label;

  /// Its style, over [CivicThemeData.dividerStyle].
  ///
  /// Uses only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.dividerStyle], const {});
    // On the middle of the circles above and under it; a longer word starts
    // where they do.
    final circle = civicAskedSize(
      RawStyleOf([t.radioStyle], const {}),
      Size.square(t.choiceBox),
    );
    return Padding(
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.symmetric(vertical: CivicSpacing.s4),
      child: civicSized(
        so,
        Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: circle.width),
            child: civicText(
              label,
              context.civicText.body
                  .copyWith(color: so.foregroundColor)
                  .merge(so.textStyle),
              textAlign: TextAlign.center,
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
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
