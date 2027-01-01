/// A radio button that a design system draws.
///
/// @docImport 'pressable.dart';
/// @docImport 'radio_group_traversal.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'focus_shown.dart';
import 'internal/focus_after_press.dart';

/// Draws a [RawRadioButton] in its [states]. They are those of [radio], but
/// [WidgetState.focused] is there only while the focus should show.
///
/// [radio] also says whether the radio button is selected
/// ([ToggleableStateMixin.value]) and where it is pressed
/// ([ToggleableStateMixin.downPosition]).
typedef RawRadioButtonBuilder = Widget Function(
  BuildContext context,
  ToggleableStateMixin radio,
  Set<WidgetState> states,
);

/// Flutter's [RawRadio] with a focus that shows after a key, but not after a
/// click or a tap, as that of a [RawButton] does.
///
/// Put it in a [RadioGroup], with a [RawRadioGroupTraversal] round all of its
/// radio buttons:
///
/// ```dart
/// MergeSemantics(
///   child: RawRadioButton<String>(
///     value: 'Day',
///     groupRegistry: RadioGroup.maybeOf<String>(context),
///     builder: (context, radio, states) => Semantics(
///       label: 'Day',
///       child: ExcludeSemantics(
///         child: radioBox({
///           ...states,
///           if (radio.downPosition != null) WidgetState.pressed,
///         }, radio.value ?? false),
///       ),
///     ),
///   ),
/// )
/// ```
///
/// It takes a press only where something is drawn, so put a [Listener] with
/// [HitTestBehavior.opaque] round that.
///
/// {@category Accessibility}
class RawRadioButton<T> extends StatefulWidget {
  /// A radio button for [value], which [builder] draws.
  const RawRadioButton({
    super.key,
    required this.value,
    required this.groupRegistry,
    required this.builder,
    this.enabled = true,
    this.toggleable = false,
    this.mouseCursor = WidgetStateMouseCursor.clickable,
    this.focusNode,
    this.autofocus = false,
    this.focusOnClick = false,
  }) : assert(
         !enabled || groupRegistry != null,
         'A radio button without a group is disabled.',
       );

  /// {@macro flutter.widget.RawRadio.value}
  final T value;

  /// The group that it belongs to, from [RadioGroup.maybeOf]. Without one it
  /// must be disabled.
  final RadioGroupRegistry<T>? groupRegistry;

  /// Draws it.
  final RawRadioButtonBuilder builder;

  /// Whether it can be selected.
  final bool enabled;

  /// {@macro flutter.widget.RawRadio.toggleable}
  final bool toggleable;

  /// {@macro flutter.widget.RawRadio.mouseCursor}
  final WidgetStateProperty<MouseCursor> mouseCursor;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// {@macro design.focusOnClick}
  final bool focusOnClick;

  @override
  State<RawRadioButton<T>> createState() => _RawRadioButtonState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        DiagnosticsProperty<RadioGroupRegistry<T>>(
          'groupRegistry',
          groupRegistry,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<RawRadioButtonBuilder>.has('builder', builder))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'disabled',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'toggleable',
          value: toggleable,
          ifTrue: 'toggleable',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<MouseCursor>>(
          'mouseCursor',
          mouseCursor,
          defaultValue: WidgetStateMouseCursor.clickable,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'focusOnClick',
          value: focusOnClick,
          ifTrue: 'focus on click',
          defaultValue: false,
        ),
      );
  }
}

class _RawRadioButtonState<T> extends State<RawRadioButton<T>> {
  FocusNode? _own;

  // Made with the radio button, not at its first focus, or it misses the key
  // that brought that.
  late final RawFocusShown _focus;

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((_) {
      if (mounted) setState(() {});
    }, afterClick: widget.focusOnClick);
  }

  @override
  void didUpdateWidget(RawRadioButton<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _focus.afterClick = widget.focusOnClick;
  }

  void _down(PointerDownEvent event) {
    if (event.kind != PointerDeviceKind.mouse ||
        event.buttons != kPrimaryMouseButton) {
      return;
    }
    if (widget.focusNode ?? _own case final node?) focusAfterPress(node);
  }

  @override
  void dispose() {
    _focus.dispose();
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radio = RawRadio<T>(
      value: widget.value,
      mouseCursor: widget.mouseCursor,
      toggleable: widget.toggleable,
      focusNode: widget.focusNode ?? (_own ??= FocusNode()),
      autofocus: widget.autofocus,
      groupRegistry: widget.groupRegistry,
      enabled: widget.enabled,
      builder: (context, radio) => widget.builder(context, radio, {
        ...radio.states.difference(const {WidgetState.focused}),
        if (_focus.value) WidgetState.focused,
      }),
    );
    return Focus(
      // RawRadio has no onFocusChange, so this hears of it.
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: _focus.onFocusChange,
      child: widget.focusOnClick
          ? Listener(onPointerDown: widget.enabled ? _down : null, child: radio)
          : radio,
    );
  }
}
