/// Labels, help texts and errors for controls, and forms that check them.
///
/// [RawInputDecorator] alone is for a control whose error the app sets itself.
/// For a value that a form checks, put a [RawFormField] round the
/// [RawInputDecorator], and a [RawForm] round all the fields.
///
/// @docImport 'money_field.dart';
/// @docImport 'phone_field.dart';
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show MouseCursorSession;
import 'package:flutter/widgets.dart';

import 'date_field.dart' show RawDateField, RawTimeField;
import 'internal/announce.dart';
import 'internal/entry_beside.dart';
import 'internal/field_words.dart';
import 'internal/hidden_text.dart';
import 'localizations.dart';
import 'internal/semantics_proxy.dart';
import 'internal/text_field_scope.dart';
import 'internal/palette_field.dart';

/// What a [RawInputDecorator]'s builder gets to lay out.
///
/// {@category Forms & fields}
@immutable
class RawInputDecoratorDetails {
  /// Made by [RawInputDecorator].
  const RawInputDecoratorDetails({
    required this.control,
    required this.labelText,
    required this.helperText,
    required this.errorText,
    required this.label,
    required this.helper,
    required this.error,
    required this.required,
    required this.enabled,
    required this.focused,
    this.isError = false,
  });

  /// The control. A screen reader hears the label, the help and the error with
  /// it.
  ///
  /// It keeps its state where you move it, so you can lay it out another way
  /// while there is an error. Put it in the layout once.
  final Widget control;

  /// The text of the label, to draw it another way than [label].
  final String? labelText;

  /// The text of the help, to draw it another way than [helper].
  final String? helperText;

  /// The text of the error; null for none.
  final String? errorText;

  /// The label to show; null without one. With a [RawInputDecorator.focusNode],
  /// a tap on it focuses the control.
  ///
  /// If you draw your own from [labelText], put it in an [ExcludeSemantics],
  /// because a screen reader already hears it with the control.
  final Widget? label;

  /// The help to show; null without one.
  final Widget? helper;

  /// The error to show; null without one. Don't draw your own from [errorText],
  /// because this one is announced to a screen reader when it appears.
  final Widget? error;

  /// Whether the field must be filled in, for a mark such as "*".
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether anything in the field has the focus.
  final bool focused;

  /// Whether to show the field as wrong: it has an [errorText] or
  /// [RawInputDecorator.isError], or a field round it has an error.
  final bool isError;

  /// Whether it has an [errorText].
  bool get hasError => errorText != null;
}

/// Lays out a control with its label, help and error.
///
/// {@category Forms & fields}
typedef RawInputDecoratorBuilder = Widget Function(
  BuildContext context,
  RawInputDecoratorDetails parts,
);

/// Gives a control a label, a help text and an error, which [builder] lays out.
///
/// A screen reader hears the label as the name of the control, and the help and
/// the error with it. With several controls inside, such as radio buttons, the
/// label names the group.
///
/// On the web, set `excludeFromSemantics` on a [GestureDetector] round a text
/// field. Otherwise a button that appears beside the text can make the field
/// lose typed letters.
///
/// ```dart
/// RawInputDecorator(
///   labelText: 'Email',
///   builder: (context, parts) =>
///       Column(children: [?parts.label, parts.control]),
///   child: const Text('field'),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Forms & fields}
class RawInputDecorator extends StatefulWidget {
  /// Gives [child] a label, a help text and an error.
  const RawInputDecorator({
    super.key,
    required this.builder,
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.mergeSemantics,
    this.requiredHint,
    this.isError = false,
    this.errorMarksInside = true,
  });

  /// Lays out the control with its label, help and error.
  final RawInputDecoratorBuilder builder;

  /// The control.
  final Widget child;

  /// The label, also the control's name for a screen reader.
  final String? labelText;

  /// The help text.
  final String? helperText;

  /// What is wrong; null for no error. A screen reader hears it, and that the
  /// control is invalid.
  final String? errorText;

  /// Whether the value is wrong, when there is no [errorText].
  final bool isError;

  /// Whether an error of this field also puts the controls in it into their
  /// error state ([isErrorOf]).
  ///
  /// Set it to false for a group whose controls say themselves which one is
  /// wrong, such as the day, month and year of a date.
  final bool errorMarksInside;

  /// Whether it must be filled in. A screen reader hears it.
  final bool required;

  /// Whether it can be used. It only tells [builder]: disable the control
  /// yourself.
  final bool enabled;

  /// The control's focus node, which you dispose; give the control the same
  /// one. A tap on the label moves the focus to it.
  final FocusNode? focusNode;

  /// Whether a screen reader takes the field and its controls as one thing.
  /// Null does so for one control, and keeps several apart.
  final bool? mergeSemantics;

  /// What a screen reader hears for a required field, where the platform
  /// doesn't say so itself. Null uses [RawWidgetsLocalizations.requiredHint].
  final String? requiredHint;

  /// Whether the field round [context] has an error. False outside a field.
  ///
  /// ui_core's text fields read it themselves. Pass it to a control of yours
  /// that is built on a `RawButton`, such as a checkbox or a select. The
  /// control then shows its error state, and the field shows the message.
  ///
  /// ```dart
  /// RawButton(
  ///   isError: RawInputDecorator.isErrorOf(context),
  ///   onPressed: () {},
  ///   builder: (context, states, child) => const SizedBox(),
  /// )
  /// ```
  static bool isErrorOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FieldError>()?.isError ??
      false;

  @override
  State<RawInputDecorator> createState() => _RawFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<RawInputDecoratorBuilder>.has('builder', builder),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty(
          'required',
          value: required,
          ifTrue: 'required',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'enabled: false',
          defaultValue: true,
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
        DiagnosticsProperty<bool>(
          'mergeSemantics',
          mergeSemantics,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('requiredHint', requiredHint, defaultValue: null))
      ..add(
        FlagProperty(
          'errorMarksInside',
          value: errorMarksInside,
          ifFalse: 'errorMarksInside: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'isError',
          value: isError,
          ifTrue: 'isError',
          defaultValue: false,
        ),
      );
  }
}

/// Tells a screen reader [errorText] as it comes and as it changes, for a field
/// that draws its label and its error itself. A [RawInputDecorator] already
/// does.
///
/// Keep it round the field, also while there is no error. For a screen reader
/// that comes to the field later, say the error in the `hint` of the control and
/// put the text you draw in an [ExcludeSemantics].
///
/// ```dart
/// RawErrorAnnouncer(
///   errorText: 'Pick a day',
///   child: Column(
///     children: [
///       RawButton(
///         semanticHint: 'Pick a day',
///         isError: true,
///         onPressed: () {},
///         builder: (context, states, child) => const Text('Any day'),
///       ),
///       const ExcludeSemantics(child: Text('Pick a day')),
///     ],
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawErrorAnnouncer extends StatefulWidget {
  /// Tells a screen reader [errorText] as it comes.
  const RawErrorAnnouncer({
    super.key,
    required this.errorText,
    required this.child,
  });

  /// What is wrong; null for no error.
  final String? errorText;

  /// The field.
  final Widget child;

  @override
  State<RawErrorAnnouncer> createState() => _RawErrorAnnouncerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

class _RawErrorAnnouncerState extends State<RawErrorAnnouncer> {
  @override
  void didUpdateWidget(RawErrorAnnouncer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final error = widget.errorText;
    if (error != null && error.isNotEmpty && error != oldWidget.errorText) {
      rawAnnounce(context, error);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// [child], a control without a label, with an error under it.
///
/// Without an error the control stands as it does alone. It keeps its focus and
/// its state as an error comes and goes, and a screen reader is told the error.
///
/// ```dart
/// RawErrorBelow(
///   errorText: 'Pick one',
///   errorBuilder: (context, error) => error,
///   child: RawButton(
///     onPressed: () {},
///     builder: (context, states, child) => const Text('Delivery'),
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawErrorBelow extends StatelessWidget {
  /// [child] with [errorText] or [error] under it.
  const RawErrorBelow({
    super.key,
    required this.errorText,
    this.error,
    required this.errorBuilder,
    this.enabled = true,
    this.mergeSemantics,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    required this.child,
  });

  /// The error text. An empty one marks the control as wrong without a text.
  final String? errorText;

  /// A widget in place of the text. Give [errorText] too, for a screen reader.
  final Widget? error;

  /// Builds the line under the control, with the space above it.
  final Widget Function(BuildContext context, Widget error) errorBuilder;

  /// Whether the control can be used.
  final bool enabled;

  /// As [RawInputDecorator.mergeSemantics]: false for a group of controls.
  final bool? mergeSemantics;

  /// How the control and the error line up. [CrossAxisAlignment.start] keeps
  /// the control's own width.
  final CrossAxisAlignment crossAxisAlignment;

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final words = errorText;
    final isSaid = words != null && words.isNotEmpty;
    return RawInputDecorator(
      errorText: isSaid ? words : null,
      isError: !isSaid && (words != null || error != null),
      enabled: enabled,
      mergeSemantics: mergeSemantics,
      builder: (context, parts) {
        if (words == null && error == null) return parts.control;
        // Said by the control, they are not read again under it.
        final shown = isSaid && error != null
            ? ExcludeSemantics(child: error)
            : error ?? parts.error;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: crossAxisAlignment,
          children: [
            parts.control,
            if (shown != null) errorBuilder(context, shown),
          ],
        );
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(ObjectFlagProperty.has('errorBuilder', errorBuilder))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<bool>(
          'mergeSemantics',
          mergeSemantics,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<CrossAxisAlignment>(
          'crossAxisAlignment',
          crossAxisAlignment,
          defaultValue: CrossAxisAlignment.stretch,
        ),
      );
  }
}

class _RawFieldState extends State<RawInputDecorator> {
  // The control keeps its state where the builder moves it, such as into a
  // column with the error.
  final GlobalKey _controlKey = GlobalKey();
  bool _focused = false;

  @override
  void didUpdateWidget(RawInputDecorator oldWidget) {
    super.didUpdateWidget(oldWidget);
    // An error that appears or changes is announced.
    final error = widget.errorText;
    if (error != null && error.isNotEmpty && error != oldWidget.errorText) {
      rawAnnounce(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.labelText;
    final error = widget.errorText;
    final help = widget.helperText;
    final needed = widget.required
        ? widget.requiredHint ??
              RawWidgetsLocalizations.of(context).requiredHint
        : null;
    final name = label == null
        ? null
        : needed == null
        ? label
        : '$label, $needed';
    final hint = [?error, ?help].where((words) => words.isNotEmpty).join('. ');
    // A field with no label is named by what its control says (the words it
    // draws, a semantic label), which the field can't add to: a required
    // one says so first in its hint, as one whose control says its label
    // does.
    final told = [
      if (label == null) ?needed,
      if (hint.isNotEmpty) hint,
    ].join(', ');
    // A field inside a field in error is in error too (a form field round a
    // design system's own text field): it draws its error state and says it
    // is invalid; the message stays the outer field's.
    final invalid =
        error != null || widget.isError || RawInputDecorator.isErrorOf(context);
    Widget control = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: widget.child,
    );
    final merge = widget.mergeSemantics;
    // The words of a field round this one (a form field round a design
    // system's own field), for a control of ui_core's that carries them.
    final outer = RawFieldWords.maybeOf(context);
    // A field inside another with nothing of its own to say (no label, no
    // error or help, not required: a design system's own field round its
    // control, there to draw its frame) adds no node: the outer field's
    // words reach the control as if it were not there, and its control says
    // it is in error itself (isErrorOf).
    final quiet = outer != null && name == null && told.isEmpty;
    if (merge == null && !quiet) {
      // A field with no label of its own inside another is that field's
      // control: the control that carries the words says the outer field's
      // name, and this field's error and help before the outer's.
      final unnamed = outer != null && name == null;
      final carriedHint = [
        if (told.isNotEmpty) told,
        if (unnamed) ?outer.hint,
      ].join('. ');
      control = _FieldSemantics(
        label: name,
        words: label,
        needed: needed,
        hint: hint.isEmpty ? null : hint,
        invalid: invalid,
        nested: outer != null,
        yields:
            outer == null &&
            name == null &&
            told.isEmpty &&
            PaletteField.isRound(context),
        textDirection: Directionality.maybeOf(context),
        child: RawFieldWords(
          name: unnamed ? outer.name : name,
          hint: carriedHint.isEmpty ? null : carriedHint,
          invalid: invalid,
          required: widget.required || (unnamed && outer.required),
          child: control,
        ),
      );
    } else if (merge ?? false) {
      control = MergeSemantics(
        child: Semantics(
          label: name,
          hint: told.isEmpty ? null : told,
          isRequired: widget.required ? true : null,
          validationResult: invalid
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          child: control,
        ),
      );
    }
    final node = widget.focusNode;
    final parts = RawInputDecoratorDetails(
      control: KeyedSubtree(key: _controlKey, child: control),
      labelText: label,
      helperText: help,
      errorText: error,
      label: label == null
          ? null
          : ExcludeSemantics(
              // Inside a text field's own decoration (its builder), the
              // field takes the tap and shows its cursor, as over the rest of
              // its frame: the caret goes where the tap is.
              child:
                  widget.enabled &&
                      node != null &&
                      !TextFieldDecorationScope.isIn(context)
                  // A tap on the label focuses the control, and the label
                  // shows the cursor the control shows: a text entry's text
                  // cursor (Material's text field shows it over its label
                  // too), else the click cursor.
                  ? MouseRegion(
                      cursor: _LabelCursor(node),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: node.requestFocus,
                        child: Text(label),
                      ),
                    )
                  : Text(label),
            ),
      helper: help == null ? null : ExcludeSemantics(child: Text(help)),
      // The control's hint carries the error, and it is announced as it
      // appears (didUpdateWidget): the line stays out of the tree, so that it
      // is not read twice.
      error: error == null ? null : ExcludeSemantics(child: Text(error)),
      required: widget.required,
      enabled: widget.enabled,
      focused: _focused,
      isError: invalid,
    );
    final field = _FieldError(
      isError: invalid && widget.errorMarksInside,
      child: widget.builder(context, parts),
    );
    if (merge != false) return field;
    // A group: the label names the group, the error and help are its hint. With
    // none of them it adds no node.
    final said = name != null || told.isNotEmpty || widget.required;
    return Semantics(
      container: said,
      explicitChildNodes: said,
      label: name,
      hint: told.isEmpty ? null : told,
      isRequired: widget.required ? true : null,
      child: field,
    );
  }
}

/// The mouse cursor over a label: the text cursor for a text field, the click
/// cursor for any other control.
@immutable
class _LabelCursor extends MouseCursor {
  const _LabelCursor(this.node);

  final FocusNode node;

  MouseCursor get _shown {
    final context = node.context;
    if (context == null || !context.mounted) return SystemMouseCursors.click;
    final text =
        context.widget is EditableText ||
        context.findAncestorWidgetOfExactType<EditableText>() != null ||
        context.findAncestorWidgetOfExactType<RawDateField>() != null ||
        context.findAncestorWidgetOfExactType<RawTimeField>() != null;
    return text ? SystemMouseCursors.text : SystemMouseCursors.click;
  }

  @override
  MouseCursorSession createSession(int device) =>
      _LabelCursorSession(this, device, _shown.createSession(device));

  @override
  String get debugDescription => _shown.debugDescription;

  @override
  bool operator ==(Object other) =>
      other is _LabelCursor && identical(other.node, node);

  @override
  int get hashCode => node.hashCode;
}

// A session of the cursor [_LabelCursor] resolved to when the pointer came.
class _LabelCursorSession extends MouseCursorSession {
  _LabelCursorSession(super.cursor, super.device, this._shown);

  final MouseCursorSession _shown;

  @override
  Future<void> activate() => _shown.activate();

  @override
  void dispose() => _shown.dispose();
}

/// A field of a [RawForm], checked by its [validator].
///
/// It draws nothing: build a [RawInputDecorator] in the builder and pass it the
/// `errorText`. Give [focusNode] to the control. An error from your server goes
/// in [forceErrorText], which is shown in place of the [validator]'s.
///
/// ```dart
/// RawFormField<String>(
///   validator: (value) => (value ?? '').isEmpty ? 'Required' : null,
///   builder: (field) => Text(field.errorText ?? ''),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Forms & fields}
class RawFormField<T> extends FormField<T> {
  /// A form field that [validator] checks.
  RawFormField({
    super.key,
    required FormFieldBuilder<T> builder,
    this.focusNode,
    super.initialValue,
    super.validator,
    super.onSaved,
    super.onReset,
    super.autovalidateMode,
    super.enabled,
    super.forceErrorText,
    super.restorationId,
  }) : super(
         builder: (field) => _Registered(
           field: field,
           focusNode: focusNode,
           child: builder(field),
         ),
       );

  /// The control's focus node, which you dispose. After a failed submit the
  /// focus moves to the first wrong field; null focuses the first control in
  /// it.
  final FocusNode? focusNode;
}

/// What the builder of a [RawPhoneFormField] or a [RawMoneyFormField] gets. Give
/// all of it to the field it builds.
///
/// {@category Forms & fields}
@immutable
class RawFormFieldDetails<T extends Object> {
  /// Made by the form field.
  const RawFormFieldDetails({
    required this.value,
    required this.onChanged,
    required this.errorText,
    required this.controller,
    required this.focusNode,
  });

  /// The value; null while the field is empty or can't be read.
  final T? value;

  /// Takes the new value; null while the field is disabled.
  final ValueChanged<T?>? onChanged;

  /// What is wrong, once the form has checked it; null if nothing is.
  final String? errorText;

  /// The controller of the text, which the form field disposes.
  final TextEditingController controller;

  /// The focus node. The form focuses the first field that is wrong.
  final FocusNode focusNode;
}

/// Builds the field of a [RawPhoneFormField] or a [RawMoneyFormField].
///
/// {@category Forms & fields}
typedef RawFormFieldDetailsBuilder<T extends Object> = Widget Function(
  BuildContext context,
  RawFormFieldDetails<T> field,
);

class _Registered extends StatefulWidget {
  const _Registered({
    required this.field,
    required this.focusNode,
    required this.child,
  });

  final FormFieldState<Object?> field;
  final FocusNode? focusNode;
  final Widget child;

  @override
  State<_Registered> createState() => _RegisteredState();
}

class _RegisteredState extends State<_Registered> {
  RawFormState? _form;
  // Round the field, taking no focus itself.
  final FocusNode _area = FocusNode(
    debugLabel: 'RawFormField',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // Focuses the field: the node it was given, else its first control.
  void focus() {
    if (widget.focusNode case final node?) return node.requestFocus();
    final controls = ReadingOrderTraversalPolicy.sort(
      _area.traversalDescendants,
    );
    if (controls.isNotEmpty) controls.first.requestFocus();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final form = RawForm.maybeOf(context);
    if (form != _form) {
      _form?._fields.remove(this);
      _form = form;
      _form?._fields.add(this);
    }
  }

  @override
  void dispose() {
    _form?._fields.remove(this);
    _area.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Focus(focusNode: _area, includeSemantics: false, child: widget.child);
}

/// A form that checks its fields when it is submitted.
///
/// If a field is wrong, all errors show, the focus moves to the first wrong
/// field and a screen reader hears how many there are. From then on the errors
/// change while the user types.
///
/// ```dart
/// RawForm(onSubmitted: () {}, child: const SizedBox())
/// ```
///
/// {@category Forms & fields}
class RawForm extends StatefulWidget {
  /// A form with its fields in [child].
  const RawForm({
    super.key,
    required this.child,
    this.onSubmitted,
    this.onChanged,
    this.problemsMessage,
  });

  /// The fields.
  final Widget child;

  /// Called when the value of a field changes, such as to know that there is
  /// something to save.
  final VoidCallback? onChanged;

  /// Called by [RawFormState.submit] when all fields are right, after their
  /// `onSaved`.
  final VoidCallback? onSubmitted;

  /// What a screen reader hears when `count` fields are wrong; null uses
  /// [RawWidgetsLocalizations.formProblemsMessage].
  final String Function(int count)? problemsMessage;

  /// The state of the nearest form; null without one.
  static RawFormState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RawFormScope>()?.state;

  /// The state of the nearest form. There must be one.
  static RawFormState of(BuildContext context) {
    final state = maybeOf(context);
    assert(state != null, 'No RawForm above this context.');
    return state!;
  }

  @override
  State<RawForm> createState() => RawFormState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onSubmitted', onSubmitted))
      ..add(ObjectFlagProperty<VoidCallback>.has('onChanged', onChanged))
      ..add(
        ObjectFlagProperty<String Function(int count)>.has(
          'problemsMessage',
          problemsMessage,
        ),
      );
  }
}

/// The state of a [RawForm], to submit or reset it.
///
/// {@category Forms & fields}
class RawFormState extends State<RawForm> {
  final _key = GlobalKey<FormState>();
  final List<_RegisteredState> _fields = [];
  AutovalidateMode _mode = AutovalidateMode.disabled;

  /// Checks all fields and shows their errors, and leaves the focus where it
  /// is. Returns whether all are right.
  bool validate() {
    if (_key.currentState!.validate()) return true;
    setState(() => _mode = AutovalidateMode.onUserInteraction);
    return false;
  }

  /// Checks all fields. If all are right, saves them, calls
  /// [RawForm.onSubmitted] and returns true. Otherwise moves the focus to the
  /// first wrong field and returns false.
  bool submit() {
    if (validate()) {
      _key.currentState!.save();
      widget.onSubmitted?.call();
      return true;
    }
    focusFirstError();
    return false;
  }

  /// Moves the focus to the first field that shows an error, and tells a screen
  /// reader how many do, such as after a server found one wrong. Returns false
  /// if none does.
  bool focusFirstError() {
    final wrong = _fields.where((f) => f.widget.field.hasError).toList();
    if (wrong.isEmpty) return false;
    final first = wrong.first;
    first.focus();
    final target = first.context;
    if (Scrollable.maybeOf(target) != null) {
      Scrollable.ensureVisible(
        target,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ).ignore();
    }
    rawAnnounce(
      context,
      (widget.problemsMessage ??
          RawWidgetsLocalizations.of(context)
              .formProblemsMessage)(wrong.length),
    );
    return true;
  }

  /// Sets all fields back to their initial values and hides the errors.
  void reset() {
    _key.currentState!.reset();
    setState(() => _mode = AutovalidateMode.disabled);
  }

  @override
  Widget build(BuildContext context) => _RawFormScope(
    state: this,
    child: Form(
      key: _key,
      autovalidateMode: _mode,
      onChanged: widget.onChanged,
      child: widget.child,
    ),
  );
}

// Whether the field round its child is in error, for the controls inside it
// (RawInputDecorator.isErrorOf).
class _FieldError extends InheritedWidget {
  const _FieldError({required this.isError, required super.child});

  final bool isError;

  @override
  bool updateShouldNotify(_FieldError old) => isError != old.isError;
}

class _RawFormScope extends InheritedWidget {
  const _RawFormScope({required this.state, required super.child});

  final RawFormState state;

  @override
  bool updateShouldNotify(_RawFormScope old) => state != old.state;
}

// The field's own node, shaped by the controls under it: one control is
// merged with the label, hint and validity; several keep their own nodes
// under a node that names them, unless one of them is a text entry with no
// node of its own and the others each have theirs: then the entry's node
// is the field's (Material's text field with a suffix button), the others
// in it. A text entry that stands in a node of its own (a press round it
// besides its own, or a node between) is merged alone, as any lone
// control, so its node holds the label, the hint and the entry, as a text
// field's must for a screen reader to name it. Beside other controls it
// is never the field's node: it stands apart under a node that names the
// group, so a control that comes beside it (a clear key with the first
// letter) moves it to a node of its own, which on the web is a new input.
// A look keeps the entry's node by leaving its line's tap out of the
// semantics tree. A control of ui_core's that carries the field's words on its own
// node (a number field's entry, a tag input's) leaves the field's node
// saying nothing.
// The label is left out when a control already says it (a button's name
// aside); a required field then says it is required first in its hint,
// unless the control says that too, as one with no label does: what its
// control says names it.
class _FieldSemantics extends SingleChildRenderObjectWidget {
  const _FieldSemantics({
    required this.label,
    required this.words,
    required this.needed,
    required this.hint,
    required this.invalid,
    required this.nested,
    required this.yields,
    required this.textDirection,
    required super.child,
  });

  final String? label;
  final String? words;
  final String? needed;
  final String? hint;
  final bool invalid;
  final bool nested;
  final bool yields;
  final TextDirection? textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFieldSemantics(
        label,
        words,
        needed,
        hint,
        invalid,
        nested,
        yields,
        textDirection,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFieldSemantics renderObject,
  ) {
    renderObject
      ..label = label
      ..words = words
      ..needed = needed
      ..hint = hint
      ..invalid = invalid
      ..nested = nested
      ..yields = yields
      ..wordsDirection = textDirection
      // A rebuild may change what the child says (a control named as the
      // field, or no longer) and leave the field's size as it was: read the
      // child again in the layout that follows, once it is built.
      ..markNeedsLayout();
  }
}

class _RenderFieldSemantics extends RenderSemanticsProxy
    with EntryBeside
    implements RawFieldSays {
  _RenderFieldSemantics(
    this._label,
    this._words,
    this._needed,
    this._hint,
    this._invalid,
    this._nested,
    this._yields,
    this._wordsDirection,
  );

  String? _label;
  set label(String? value) {
    if (value == _label) return;
    _label = value;
    markNeedsSemanticsUpdate();
  }

  String? _words;
  set words(String? value) {
    if (value == _words) return;
    _words = value;
    markNeedsSemanticsUpdate();
  }

  // The words a required field adds to its name; null when it is not
  // required.
  String? _needed;
  set needed(String? value) {
    if (value == _needed) return;
    _needed = value;
    markNeedsSemanticsUpdate();
  }

  String? _hint;
  set hint(String? value) {
    if (value == _hint) return;
    _hint = value;
    markNeedsSemanticsUpdate();
  }

  bool _invalid;
  set invalid(bool value) {
    if (value == _invalid) return;
    _invalid = value;
    markNeedsSemanticsUpdate();
  }

  // Whether it is inside another field: where a control of ui_core's
  // carries its words, it adds no node of its own, as the outer field
  // makes one already.
  bool _nested;
  set nested(bool value) {
    if (value == _nested) return;
    _nested = value;
    markNeedsSemanticsUpdate();
  }

  // Whether it leaves the text entry on the node a look's field makes for it:
  // a palette's field, with nothing of its own to say. Taken into this node
  // while it is the one control, the entry would go back to that one as a clear
  // button comes beside it, and a screen reader's text on the web with it.
  bool _yields;
  set yields(bool value) {
    if (value == _yields) return;
    _yields = value;
    markNeedsSemanticsUpdate();
  }

  // Whether the first node under this one round the text entry takes in all
  // that is under it.
  static bool _entryHasNode(RenderObject n) {
    var found = false;
    n.visitChildrenForSemantics((c) {
      if (found || isTextEntry(c) || !_holdsEntry(c)) return;
      final config = SemanticsConfiguration();
      c.describeSemanticsConfiguration(config);
      found = config.isSemanticBoundary
          ? config.isMergingSemanticsOfDescendants || c is _RenderFieldSemantics
          : _entryHasNode(c);
    });
    return found;
  }

  static bool _holdsEntry(RenderObject n) {
    if (isTextEntry(n)) return true;
    var found = false;
    n.visitChildrenForSemantics((c) => found = found || _holdsEntry(c));
    return found;
  }

  // The direction of the words it adds (its label and hint).
  TextDirection? _wordsDirection;
  set wordsDirection(TextDirection? value) {
    if (value == _wordsDirection) return;
    _wordsDirection = value;
    markNeedsSemanticsUpdate();
  }

  // The controls under the field as last described, to describe it again
  // when a layout or a rebuild changes them.
  _FieldShape? _shape;

  // What it says on its node, for a node over it that carries the same
  // words (a tag input's entry) not to say them again.
  @override
  String? get saysLabel => (_shape?.carried ?? false) ? null : _label;

  @override
  String? get saysHint => (_shape?.carried ?? false) ? null : _hint;

  @override
  bool takesIn({required bool isApart}) => switch (_shape) {
    final shape? => shape.single || shape.entry && !isApart,
    null => false,
  };

  @override
  void performLayout() {
    super.performLayout();
    final last = _shape;
    if (last == null) return;
    final shape = _read();
    if (shape == last) return;
    if (shape.single != last.single && _holdsList(this)) {
      // The nodes below were merged into the field's, or are now. A scroll
      // view keeps a node beside its own that Flutter leaves as it was, merged
      // or not: it makes them all anew.
      visitChildren((child) => child.clearSemantics());
    }
    markNeedsSemanticsUpdate();
  }

  static bool _holdsList(RenderObject box) {
    var holds = false;
    box.visitChildren((child) {
      holds = holds || child is RenderAbstractViewport || _holdsList(child);
    });
    return holds;
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    final shape = _shape = _read();
    if (shape.carried && _nested) return;
    if (_yields && _entryHasNode(this)) return;
    config.isSemanticBoundary = true;
    if (shape.carried) {
      config.explicitChildNodes = true;
      return;
    }
    if (shape.single) {
      config.isMergingSemanticsOfDescendants = true;
    } else if (!shape.entry) {
      config.explicitChildNodes = true;
    }
    final required = _needed != null;
    // The node is the field's text entry, whose input the web marks
    // required from the flag: the flag says it, not the words.
    final flagged =
        required && RawRequiredFlag.heard && (shape.lone || shape.entry);
    final label = flagged ? _words : _label;
    if (label != null && !shape.said) config.label = label;
    final hint = [
      if ((_label == null || (shape.said && !shape.saidWhole)) && !flagged)
        ?_needed,
      ?_hint,
    ];
    if (hint.isNotEmpty) config.hint = hint.join(', ');
    if (config.label.isNotEmpty || config.hint.isNotEmpty) {
      config.textDirection = _wordsDirection;
    }
    config.validationResult = _invalid
        ? SemanticsValidationResult.invalid
        : SemanticsValidationResult.none;
    if (required) config.isRequired = true;
  }

  // Whether the child holds one control at most; whether anything it
  // brings to the semantics tree already says the label's words (a control,
  // or a group's own node that names it: a line of its own that is the
  // words, or starts with them and a comma, as a required field's name
  // does; a button's name is the button's, not the field's), and whether it
  // says the whole name, a required field's included; whether its one text
  // entry joins the field's node; and whether a control of ui_core's
  // carries the field's words.
  _FieldShape _read() {
    var controls = 0;
    var entries = 0;
    var joins = false;
    var apart = true;
    var alone = false;
    var carried = false;
    final words = _words?.trim().toLowerCase() ?? '';
    final name = _label?.trim().toLowerCase() ?? '';
    bool says(String text, String said) => text
        .split('\n')
        .map((line) => line.trim().toLowerCase())
        .any((line) => line == said || line.startsWith('$said,'));
    ({bool said, bool saidWhole}) hears(RenderObject child) {
      if (words.isEmpty) return (said: false, saidWhole: false);
      var said = false;
      var whole = false;
      void heard(String text) {
        if (says(text, words)) said = true;
        if (name.isNotEmpty && says(text, name)) whole = true;
      }

      void hear(RenderObject n) {
        if ((said && whole) || (n is RenderExcludeSemantics && n.excluding)) {
          return;
        }
        if (n is RenderSemanticsAnnotations && n.properties.button == true) {
          return;
        }
        if (n is RenderSemanticsAnnotations) {
          heard(n.properties.label ?? '');
          if (n.excludeSemantics) return;
        }
        if (n is RenderParagraph) {
          heard(n.text.toPlainText());
        }
        n.visitChildrenForSemantics(hear);
      }

      child.visitChildrenForSemantics(hear);
      return (said: said, saidWhole: whole);
    }

    bool holdsEntry(RenderObject n) {
      if (isTextEntry(n)) return true;
      var found = false;
      n.visitChildrenForSemantics((c) => found = found || holdsEntry(c));
      return found;
    }

    // Counts the controls under [n]: those that hold no control of their
    // own (a text field's tap wraps its entry: one control), and an
    // adjustment round an entry (a stepper's value round the field it
    // types in), which a tap on its parts would not reach once merged
    // with them.
    int leaves(RenderObject n) {
      if (n is RenderExcludeSemantics && n.excluding) return 0;
      if (isTextEntry(n)) return 1;
      var below = 0;
      if (!(n is RenderSemanticsAnnotations && n.excludeSemantics)) {
        n.visitChildrenForSemantics((c) => below += leaves(c));
      }
      if (below == 0) return _acts(n) ? 1 : 0;
      final adjusts =
          n is RenderSemanticsAnnotations &&
          (n.properties.onIncrease != null ||
              n.properties.onDecrease != null) &&
          holdsEntry(n);
      return below + (adjusts ? 1 : 0);
    }

    // Whether a text entry under [n] reaches the field's node: no node
    // of its own stands between them.
    bool reaches(RenderObject n) {
      if (_bounds(n)) return false;
      if (isTextEntry(n)) return true;
      var found = false;
      n.visitChildrenForSemantics((c) => found = found || reaches(c));
      return found;
    }

    // The presses from [n] down to the text entry under it.
    int pressesTo(RenderObject n) {
      if (isTextEntry(n)) return 0;
      var below = 0;
      n.visitChildrenForSemantics((c) {
        if (below == 0 && holdsEntry(c)) below = pressesTo(c);
      });
      return below + (_pressOnly(n) ? 1 : 0);
    }

    // [presses]: the presses round [n] that hold a text entry and are not
    // controls of their own (a line's tap that focuses its entry, as a text
    // field's own is): the controls under one are counted one by one.
    void visit(RenderObject n, bool below, int presses) {
      if (n is RenderExcludeSemantics && n.excluding) return;
      // A control of ui_core's marks its entry's node as the one that
      // carries the words, above or below the presses round it (a tag
      // input's entry, a number field's).
      if (n is RenderFieldWordsCarried && n.isOn) carried = true;
      final bounded = below || _bounds(n);
      if (_pressOnly(n) && holdsEntry(n)) {
        carried = carried || _carries(n);
        n.visitChildrenForSemantics((c) => visit(c, bounded, presses + 1));
        return;
      }
      if (isTextEntry(n) || _acts(n)) {
        final count = math.max(1, leaves(n));
        controls += count;
        if (count == 1 && holdsEntry(n)) {
          entries++;
          joins = !bounded && reaches(n);
          // Two presses on one entry are two nodes: its own stands apart,
          // as one behind a node between does.
          alone = alone || !joins || presses + pressesTo(n) > 1;
        } else if (!bounded) {
          apart = false;
        }
        carried = carried || _carries(n);
        return;
      }
      n.visitChildrenForSemantics((c) => visit(c, bounded, presses));
    }

    visitChildrenForSemantics((c) => visit(c, false, 0));
    final (:said, :saidWhole) = hears(this);
    return (
      // A lone entry is merged even when it stands apart: its node must
      // hold the field's name, which a screen reader reads with the entry
      // only from the entry's own node.
      single: controls <= 1,
      said: said,
      saidWhole: saidWhole,
      entry: controls > 1 && entries == 1 && joins && apart && !alone,
      lone: controls == 1 && entries == 1,
      carried: carried,
    );
  }

  // Whether [n] is, or holds, a control of ui_core's that carries the
  // field's words.
  static bool _carries(RenderObject n) {
    if (n is RenderExcludeSemantics && n.excluding) return false;
    if (n is RenderFieldWordsCarried && n.isOn) return true;
    var found = false;
    n.visitChildrenForSemantics((c) => found = found || _carries(c));
    return found;
  }

  // Whether [n] is a press and nothing else: a tap or a long press, with no
  // role, state or value of its own (a line's tap, a text field's own).
  static bool _pressOnly(RenderObject n) {
    if (n is RenderSemanticsGestureHandler) {
      return (n.onTap != null || n.onLongPress != null) &&
          n.onHorizontalDragUpdate == null &&
          n.onVerticalDragUpdate == null;
    }
    if (n is RenderSemanticsAnnotations && !n.excludeSemantics) {
      final p = n.properties;
      return (p.onTap != null || p.onLongPress != null) &&
          p.button != true &&
          p.link != true &&
          p.textField != true &&
          p.slider != true &&
          p.toggled == null &&
          p.checked == null &&
          p.inMutuallyExclusiveGroup != true &&
          p.onIncrease == null &&
          p.onDecrease == null &&
          (p.value?.isEmpty ?? true);
    }
    return false;
  }

  // Whether [n] makes a node of its own, which nothing under it merges past.
  static bool _bounds(RenderObject n) =>
      n is RenderMergeSemantics ||
      (n is RenderSemanticsAnnotations &&
          (n.container || n.explicitChildNodes));

  // A node a press, a drag or an adjustment acts on, or one with a value
  // or a state of its own.
  static bool _acts(RenderObject n) {
    if (n is RenderSemanticsGestureHandler) {
      return n.onTap != null ||
          n.onLongPress != null ||
          n.onHorizontalDragUpdate != null ||
          n.onVerticalDragUpdate != null;
    }
    if (n is RenderSemanticsAnnotations) {
      final p = n.properties;
      return p.button == true ||
          p.link == true ||
          p.textField == true ||
          p.slider == true ||
          p.toggled != null ||
          p.checked != null ||
          p.inMutuallyExclusiveGroup == true ||
          p.onTap != null ||
          p.onLongPress != null ||
          p.onIncrease != null ||
          p.onDecrease != null ||
          (p.value?.isNotEmpty ?? false);
    }
    return false;
  }
}

// What a field's child brings to the semantics tree.
typedef _FieldShape = ({
  bool single,
  bool said,
  bool saidWhole,
  bool entry,
  // One control, and it is a text entry: the field's node is the entry.
  bool lone,
  bool carried,
});
