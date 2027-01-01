import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'words.dart';

/// The label, the help text and the error message of a field, each as a text or
/// as a widget of your app instead. A screen reader reads the text, or else
/// that of a [Text]. For Frosted's own components.
@immutable
class FrostedFieldLabels {
  /// The texts and widgets of a field.
  const FrostedFieldLabels({
    this.label,
    this.labelText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
  });

  /// The label as a widget.
  final Widget? label;

  /// The label.
  final String? labelText;

  /// The help text as a widget.
  final Widget? helper;

  /// The help text.
  final String? helperText;

  /// The error message as a widget.
  final Widget? error;

  /// The error message.
  final String? errorText;

  /// The label for a screen reader.
  String? get labelPlainText => labelText ?? frostedPlainText(label);

  /// The help text for a screen reader.
  String? get helperPlainText => helperText ?? frostedPlainText(helper);

  /// The error message for a screen reader.
  String? get errorPlainText => errorText ?? frostedPlainText(error);

  /// Whether there is an error message.
  bool get hasError => error != null || errorText != null;

  /// The [parts] with the widgets of your app in place of the texts. A press on
  /// the label still gives the focus to the control, and an error is still
  /// announced.
  RawInputDecoratorDetails drawn(RawInputDecoratorDetails parts) {
    if (label == null && helper == null && error == null) return parts;
    return RawInputDecoratorDetails(
      control: parts.control,
      labelText: parts.labelText,
      helperText: parts.helperText,
      errorText: parts.errorText,
      label: _put(parts.label, label),
      helper: _put(parts.helper, helper),
      // The field says its words; an error without any is read itself.
      error: errorPlainText == null ? error : _put(parts.error, error),
      required: parts.required,
      enabled: parts.enabled,
      focused: parts.focused,
      isError: parts.isError,
    );
  }

  /// The builder for [frostedFieldColumn] with these texts, as [drawn].
  RawInputDecoratorBuilder builder(
    Widget Function(BuildContext context, RawInputDecoratorDetails parts)
    column,
  ) =>
      (context, parts) => column(context, drawn(parts));

  static Widget? _put(Widget? drawn, Widget? own) {
    if (own == null) return drawn;
    if (drawn == null) return ExcludeSemantics(child: own);
    return _swap(drawn, own);
  }

  static Widget _swap(Widget drawn, Widget own) => switch (drawn) {
    ExcludeSemantics(:final excluding, :final child?) => ExcludeSemantics(
      excluding: excluding,
      child: _swap(child, own),
    ),
    MouseRegion(:final cursor, :final child?) => MouseRegion(
      cursor: cursor,
      child: _swap(child, own),
    ),
    GestureDetector(:final behavior, :final onTap, :final child?) =>
      GestureDetector(
        behavior: behavior,
        onTap: onTap,
        child: _swap(child, own),
      ),
    Semantics(:final container, :final properties, :final child?) => Semantics(
      container: container,
      liveRegion: properties.liveRegion,
      child: _swap(child, own),
    ),
    _ => own,
  };
}
