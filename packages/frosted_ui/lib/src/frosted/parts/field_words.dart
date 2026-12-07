import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'words.dart';

/// A field's label, help, error and hint as an app gives them: a widget of
/// its own ([label], [helper], [error]) drawn in place of the text beside it
/// ([labelText], [helperText], [errorText]). The text is what a screen
/// reader hears; with no words beside it, a [Text]'s are. Plumbing of the
/// components.
typedef FrostedFieldLabels = FrostedFieldWords;

/// The same as [FrostedFieldLabels], under its old name.
@Deprecated('Use FrostedFieldLabels. This was deprecated in frosted_ui 4.1.0.')
@immutable
class FrostedFieldWords {
  /// A field's words and widgets.
  const FrostedFieldWords({
    this.label,
    this.labelText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
  });

  /// The label as the app's widget.
  final Widget? label;

  /// The label's words.
  final String? labelText;

  /// The help as the app's widget.
  final Widget? helper;

  /// The help's words.
  final String? helperText;

  /// What is wrong, as the app's widget.
  final Widget? error;

  /// What is wrong, in words.
  final String? errorText;

  /// The text a screen reader hears for the label.
  String? get labelPlainText => labelText ?? frostedPlainText(label);

  /// The same as [labelPlainText].
  @Deprecated('Use labelPlainText. This was deprecated in frosted_ui 4.1.0.')
  String? get labelWords => labelPlainText;

  /// The text a screen reader hears for the help.
  String? get helperPlainText => helperText ?? frostedPlainText(helper);

  /// The same as [helperPlainText].
  @Deprecated('Use helperPlainText. This was deprecated in frosted_ui 4.1.0.')
  String? get helperWords => helperPlainText;

  /// The text a screen reader hears for what is wrong.
  String? get errorPlainText => errorText ?? frostedPlainText(error);

  /// The same as [errorPlainText].
  @Deprecated('Use errorPlainText. This was deprecated in frosted_ui 4.1.0.')
  String? get errorWords => errorPlainText;

  /// Whether the field is wrong: either error is given.
  bool get hasError => error != null || errorText != null;

  /// [parts] with the app's widgets drawn where ui_core's decorator drew
  /// words, in the same wrappers: a tap on the label still focuses the
  /// control, and an error a platform can't announce is still a live
  /// region.
  RawInputDecoratorDetails drawn(RawInputDecoratorDetails parts) {
    if (label == null && helper == null && error == null) return parts;
    return RawInputDecoratorDetails(
      control: parts.control,
      labelText: parts.labelText,
      helperText: parts.helperText,
      errorText: parts.errorText,
      label: _put(parts.label, label),
      helper: _put(parts.helper, helper),
      error: _put(parts.error, error),
      required: parts.required,
      enabled: parts.enabled,
      focused: parts.focused,
      isError: parts.isError,
    );
  }

  /// [frostedFieldColumn]'s builder for these words: as [drawn].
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
