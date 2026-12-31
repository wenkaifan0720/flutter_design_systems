import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'text_field.dart';

/// A text field for a search, with a button to clear it. Escape clears it too.
///
/// ```dart
/// SpectrumSearchField(
///   hintText: 'Search tasks',
///   onChanged: (words) => setState(() => query = words),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumSearchField extends StatefulWidget {
  /// A field for a search.
  const SpectrumSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.size,
    this.semanticLabel,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.style,
  });

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// The name for a screen reader; [labelText] when null, or "Search" in the
  /// app's language without one.
  final String? semanticLabel;

  /// Called with the text when it changes, also when it is cleared.
  final ValueChanged<String>? onChanged;

  /// Called with the text when Enter is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [SpectrumThemeData.textFieldStyle].
  ///
  /// Doesn't use `mouseCursor`.
  final SpectrumStyle? style;

  @override
  State<SpectrumSearchField> createState() => _SpectrumSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpectrumSearchFieldState extends State<SpectrumSearchField> {
  TextEditingController? _own;
  FocusNode? _ownFocus;
  bool _empty = true;

  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'SpectrumSearchField'));

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
    _empty = _text.text.isEmpty;
  }

  @override
  void didUpdateWidget(SpectrumSearchField old) {
    super.didUpdateWidget(old);
    if (widget.focusNode != null) {
      _ownFocus?.dispose();
      _ownFocus = null;
    }
    if (old.controller == widget.controller) return;
    (old.controller ?? _own)?.removeListener(_changed);
    if (widget.controller != null) {
      _own?.dispose();
      _own = null;
    }
    _text.addListener(_changed);
    _empty = _text.text.isEmpty;
  }

  @override
  void dispose() {
    _text.removeListener(_changed);
    _own?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _changed() {
    if (_text.text.isEmpty != _empty) setState(() => _empty = !_empty);
  }

  void _clear() {
    _text.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final size = SpectrumFormScope.sizeOf(context, widget.size);
    final theme = SpectrumTheme.of(context);
    final layers = [widget.style, theme.textFieldStyle];
    final steady = SpectrumPart(context, layers, {
      if (!widget.enabled) WidgetState.disabled,
    }, size: size);
    final style = steady.text(steady.words, steady.ink(steady.inkOwn));
    return spectrumField(
      size: size,
      labelText:
          widget.labelText ?? widget.semanticLabel ?? words.searchFieldLabel,
      showsLabel: widget.labelText != null,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      focusNode: _focus,
      child: RawEscapeClears(
        child: RawTextField(
          controller: _text,
          focusNode: _focus,
          hintText: widget.hintText,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          textInputAction: TextInputAction.search,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          style: style,
          cursorColor: style.color!,
          cursorWidth: 1,
          builder: (context, details) {
            final part = SpectrumPart(
              context,
              layers,
              details.states,
              size: size,
            );
            return SpectrumFieldBox(
              layers: layers,
              states: details.states,
              size: size,
              isPill: true,
              padding: EdgeInsetsDirectional.only(
                start: part.height / 2 - part.iconInset,
                end: _empty ? part.height / 2 : 0,
              ),
              leading: Padding(
                padding: EdgeInsetsDirectional.only(end: part.gap),
                child: SpectrumIcon(
                  SpectrumIcons.search,
                  size: part.look.iconSize ?? part.line,
                  color: part.iconInk(
                    part.isDisabled ? part.colors.disabled : part.colors.body,
                  ),
                ),
              ),
              trailing: _empty || !widget.enabled
                  ? null
                  : SpectrumFieldButton.clear(
                      semanticLabel: words.clearButtonTooltip,
                      size: size,
                      onPressed: _clear,
                    ),
              child: spectrumEntry(
                details,
                part,
                style,
                hintText: widget.hintText,
                oneLine: true,
              ),
            );
          },
        ),
      ),
    );
  }
}
