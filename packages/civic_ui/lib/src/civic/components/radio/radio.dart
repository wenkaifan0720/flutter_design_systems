import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/field_frame.dart';
import '../../parts/option.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// A question with one answer: its [labelText] asks it (on a question page,
/// as the page's heading with [isPageHeading]; on a page of a few questions,
/// at a legend's size with [isQuestion]; else as a field's label), its
/// [CivicRadio]s are the
/// answers, each with a hint where the text alone don't decide it. The
/// group is Flutter's `RadioGroup`, one stop for Tab, as a browser's
/// radios are: Tab and Shift+Tab come to the chosen answer (the first,
/// while none is) and leave the group, and the arrow keys move the choice
/// between the answers that can be chosen, Left and Right swapped right to
/// left.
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

  /// The answer chosen; null while none is.
  final T? groupValue;

  /// Called with an answer as it is chosen; null disables the group.
  final ValueChanged<T?>? onChanged;

  /// The answers: [CivicRadio]s, and [CivicRadioDivider]s between them.
  final List<Widget> children;

  /// The question: the group's name.
  final String? labelText;

  /// How to answer.
  final String? helperText;

  /// What to fix; null while the answer is fine.
  final String? errorText;

  /// Whether the question is the page's heading.
  final bool isPageHeading;

  /// Whether the label is a question of its own on a page that asks a few
  /// (How did you hear about us?): it stands at a fieldset's legend size, as a
  /// question's does; else in the body's weight, as every field's label.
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

/// One answer of a [CivicRadioGroup]: a 40-point circle, the text beside
/// it, a hint under them. The chosen one shows a solid dot. A [leading]
/// part (a palette's swatch, a country's flag) stands between the circle and
/// the text.
///
/// Reads [CivicStyle]'s fill (the circle), foreground (the dot and the
/// words), edge (the circle's edge) and textStyle (the text): its
/// `style:`, then [CivicThemeData.radioStyle]. The circle's size and the
/// focus ring are the look's.
///
/// [CivicRadioGroup]'s example puts a set of them in a group.
class CivicRadio<T> extends StatefulWidget {
  /// An answer.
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

  /// What choosing it gives the group.
  final T value;

  /// The text.
  final String labelText;

  /// A hint under the text.
  final String? helperText;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether a press, Enter or Space on it while it is chosen clears the
  /// choice, as Flutter's `Radio.toggleable`: the group's `onChanged` hears
  /// null. Otherwise the chosen answer stays chosen.
  final bool toggleable;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// Overrides for this answer's look.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final CivicStyle? style;

  /// Drawn between the circle and the text, on the middle of their first
  /// line: what the text name, seen (a palette's swatch, a country's flag).
  /// A screen reader hears the text alone, so it adds nothing to the
  /// answer's name. The README's palette picker shows a palette's swatch
  /// with it.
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
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: WidgetStateMouseCursor.clickable,
        toggleable: widget.toggleable,
        focusNode: _node,
        autofocus: widget.autofocus,
        groupRegistry: registry,
        enabled: widget.enabled && _CivicRadioGroupEnabled.of(context),
        builder: (context, radio) => Semantics(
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
                  ...radio.states,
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

/// The word between a group's answers and the one that stands apart from
/// them ("or", in the reader's language, passed by the page).
///
/// Reads [CivicStyle]'s foreground and textStyle (the word): its `style:`,
/// then [CivicThemeData.dividerStyle].
class CivicRadioDivider extends StatelessWidget {
  /// A divider saying [label].
  const CivicRadioDivider({super.key, required this.label, this.style});

  /// The word, most often a [Text].
  final Widget label;

  /// Overrides for this divider's look.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final so = RawStyleOf([style, context.civicTheme.dividerStyle], const {});
    return Padding(
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.symmetric(vertical: CivicSpacing.s4),
      child: civicSized(
        so,
        SizedBox(
          width: 40,
          child: civicText(
            label,
            context.civicText.body
                .copyWith(color: so.foregroundColor)
                .merge(so.textStyle),
            textAlign: TextAlign.center,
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
