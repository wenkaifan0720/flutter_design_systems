/// Says the value of a widget that is no control, such as a chart
/// ([RawValueSemantics]).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'internal/lost_values.dart';
import 'internal/semantics_proxy.dart';
import 'localizations.dart';

/// Tells a screen reader what a widget of your own is called and what it shows,
/// such as "Storage, 70%".
///
/// It is for what is no control: a chart, a ring, a step of a task. Put it where
/// you would put a [Semantics] with a `value`, with the same arguments. On a Mac
/// Flutter passes on the value of a button, a slider and a text field, and leaves
/// out that of a chart or a text with a name. There it goes into the name;
/// everywhere else this is that [Semantics].
///
/// ```dart
/// RawValueSemantics(
///   container: true,
///   label: 'Storage',
///   value: '70%',
///   child: const SizedBox(
///     width: 80,
///     height: 4,
///     child: ColoredBox(color: Color(0xFF2563EB)),
///   ),
/// )
/// ```
///
/// {@category Accessibility}
class RawValueSemantics extends StatelessWidget {
  /// Says the [value] of [child].
  const RawValueSemantics({
    super.key,
    this.container = false,
    this.excludeSemantics = false,
    this.label,
    required this.value,
    this.increasedValue,
    this.decreasedValue,
    this.hint,
    this.selected,
    this.enabled,
    this.liveRegion,
    this.validationResult = SemanticsValidationResult.none,
    this.onTap,
    this.onIncrease,
    this.onDecrease,
    this.customSemanticsActions,
    required this.child,
  });

  /// Whether a screen reader comes to it by itself, as in [Semantics].
  final bool container;

  /// Whether what [child] says by itself is left out.
  final bool excludeSemantics;

  /// What the widget is called. Without one it is called what [child] says.
  final String? label;

  /// What it shows; null or an empty text for nothing.
  final String? value;

  /// What it would show after [onIncrease]; null where there is none.
  final String? increasedValue;

  /// What it would show after [onDecrease]; null where there is none.
  final String? decreasedValue;

  /// What a screen reader adds after the name and the value.
  final String? hint;

  /// Whether it is the chosen one of several; null where none can be chosen.
  final bool? selected;

  /// Whether it can be used; null where that isn't said.
  final bool? enabled;

  /// Whether a change of it is read out at once; null is false.
  final bool? liveRegion;

  /// Whether its value is a wrong one.
  final SemanticsValidationResult validationResult;

  /// Called as a screen reader presses it.
  final VoidCallback? onTap;

  /// Called as a screen reader raises the value.
  final VoidCallback? onIncrease;

  /// Called as a screen reader lowers the value.
  final VoidCallback? onDecrease;

  /// Further actions for a screen reader, as in [Semantics].
  final Map<CustomSemanticsAction, VoidCallback>? customSemanticsActions;

  /// What is drawn.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final label = this.label ?? '', value = this.value ?? '';
    final inName = value.isNotEmpty && losesValues;
    final isAfterChild = inName && label.isEmpty && !excludeSemantics;
    return Semantics(
      container: container,
      excludeSemantics: excludeSemantics,
      label: !inName || isAfterChild
          ? this.label
          : [
              if (label.isNotEmpty) label,
              value,
            ].join(RawWidgetsLocalizations.of(context).listSeparator),
      value: inName ? null : this.value,
      increasedValue: inName ? null : increasedValue,
      decreasedValue: inName ? null : decreasedValue,
      hint: hint,
      selected: selected,
      enabled: enabled,
      liveRegion: liveRegion,
      validationResult: validationResult,
      onTap: onTap,
      onIncrease: onIncrease,
      onDecrease: onDecrease,
      customSemanticsActions: customSemanticsActions,
      child: isAfterChild
          ? _SaidAfter(
              value: value,
              reading: Directionality.of(context),
              child: child,
            )
          : child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('container', value: container, ifTrue: 'container'))
      ..add(
        FlagProperty(
          'excludeSemantics',
          value: excludeSemantics,
          ifTrue: 'excludes what the child says',
        ),
      )
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(StringProperty('value', value))
      ..add(
        StringProperty('increasedValue', increasedValue, defaultValue: null),
      )
      ..add(
        StringProperty('decreasedValue', decreasedValue, defaultValue: null),
      )
      ..add(StringProperty('hint', hint, defaultValue: null))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('liveRegion', value: liveRegion, ifTrue: 'live'))
      ..add(
        EnumProperty(
          'validationResult',
          validationResult,
          defaultValue: SemanticsValidationResult.none,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(ObjectFlagProperty<VoidCallback>.has('onIncrease', onIncrease))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDecrease', onDecrease))
      ..add(
        ObjectFlagProperty<Map<CustomSemanticsAction, VoidCallback>>.has(
          'customSemanticsActions',
          customSemanticsActions,
        ),
      );
  }
}

// What the child says, and then the value.
class _SaidAfter extends SingleChildRenderObjectWidget {
  const _SaidAfter({
    required this.value,
    required this.reading,
    required super.child,
  });

  final String value;
  final TextDirection reading;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSaidAfter(value, reading);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderSaidAfter).says(value, reading);
}

class _RenderSaidAfter extends RenderSemanticsProxy {
  _RenderSaidAfter(this._value, this._reading);

  String _value;
  TextDirection _reading;

  void says(String value, TextDirection reading) {
    if (value == _value && reading == _reading) return;
    _value = value;
    _reading = reading;
    markNeedsSemanticsUpdate();
  }

  ChildSemanticsConfigurationsResult _after(
    List<SemanticsConfiguration> words,
  ) {
    final result = ChildSemanticsConfigurationsResultBuilder();
    words.forEach(result.markAsMergeUp);
    result.markAsMergeUp(
      SemanticsConfiguration()
        ..textDirection = _reading
        ..label = _value,
    );
    return result.build();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.childConfigurationsDelegate = _after;
  }
}
