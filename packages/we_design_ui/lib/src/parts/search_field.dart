import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'field.dart';
import 'focus_line.dart';
import 'ground.dart';
import 'page.dart';
import 'text_field.dart' show weEntry;
import 'well.dart' show weFieldKey;

/// A field to search. A button in it clears the text.
///
/// On a phone it has a "Cancel" button beside it while it is used.
///
/// ```dart
/// WeSearchField(
///   hintText: 'Search tasks',
///   onChanged: (words) => setState(() => query = words),
/// )
/// ```
///
/// {@category Inputs}
class WeSearchField extends StatefulWidget {
  /// A field for a search.
  const WeSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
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

  /// Its style, over [WeThemeData.textFieldStyle].
  final WeStyle? style;

  @override
  State<WeSearchField> createState() => _WeSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

class _WeSearchFieldState extends State<WeSearchField> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'WeSearchField'));

  @override
  void didUpdateWidget(WeSearchField old) {
    super.didUpdateWidget(old);
    if (widget.controller != null) {
      _ownText?.dispose();
      _ownText = null;
    }
    if (widget.focusNode != null) {
      _ownFocus?.dispose();
      _ownFocus = null;
    }
  }

  @override
  void dispose() {
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _clear() {
    if (_text.text.isEmpty) return;
    _text.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final field = RawEscapeClears(
      child: WeSearchBox(
        controller: _text,
        focusNode: _focus,
        hintText: widget.hintText,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        style: widget.style,
      ),
    );
    return weField(
      labelText:
          widget.labelText ?? widget.semanticLabel ?? words.searchFieldLabel,
      showsLabel: widget.labelText != null,
      enabled: widget.enabled,
      focusNode: _focus,
      child: weIsPhone(context)
          ? ListenableBuilder(
              listenable: Listenable.merge([_focus, _text]),
              builder: (context, field) => Row(
                children: [
                  Expanded(child: field!),
                  if (widget.enabled &&
                      (_focus.hasFocus || _text.text.isNotEmpty))
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 12),
                      child: WeButton.text(
                        style: const WeStyle(
                          padding: WidgetStatePropertyAll(EdgeInsets.zero),
                          minimumSize: WidgetStatePropertyAll(Size(0, 36)),
                          textStyle: WidgetStatePropertyAll(
                            TextStyle(fontWeight: FontWeight.w400),
                          ),
                        ),
                        onPressed: () {
                          _clear();
                          _focus.unfocus();
                        },
                        child: Text(words.cancelButtonLabel),
                      ),
                    ),
                ],
              ),
              child: field,
            )
          : field,
    );
  }
}

/// The box of a [WeSearchField], without a label.
class WeSearchBox extends StatelessWidget {
  /// A box with [controller].
  const WeSearchBox({
    super.key,
    required this.controller,
    required this.focusNode,
    this.hintText,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.style,
    this.outlined = true,
  });

  /// The controller of the text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called with the text when it changes, also when it is cleared.
  final ValueChanged<String>? onChanged;

  /// Called with the text when Enter is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Its style, over [WeThemeData.textFieldStyle].
  final WeStyle? style;

  /// Whether it can show a focus ring.
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final layers = [style, theme.textFieldStyle];
    final steady = WePart(context, layers, {
      if (!enabled) WidgetState.disabled,
    });
    final text = steady.text(
      theme.textTheme.body,
      steady.ink(theme.colors.ink),
    );
    return RawTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: hintText,
      textInputAction: TextInputAction.search,
      enabled: enabled,
      autofocus: autofocus,
      maxLines: 1,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: text,
      cursorColor: theme.colors.accent,
      builder: (context, details) => WeFocusLine(
        focused: details.states.contains(WidgetState.focused),
        builder: (context, line) =>
            _box(context, details, layers, text, line: line && outlined),
      ),
    );
  }

  Widget _box(
    BuildContext context,
    RawTextFieldDetails details,
    List<WeStyle?> layers,
    TextStyle text, {
    required bool line,
  }) {
    final part = WePart(context, layers, {
      ...details.states,
      if (details.hovered) WidgetState.hovered,
    });
    final c = part.colors;
    final hint = hintText;
    // The magnifier and the hint are in the middle until the field is used.
    final rests = details.isEmpty && !part.isFocused;
    final face = part
        .face(
          WeFace(
            fill: WeGround.isCard(context) ? c.page : c.card,
            radius: part.corners.small,
          ),
        )
        .copyWith(focus: line);
    final sign = ExcludeSemantics(
      child: WeIcon(
        WeIcons.search,
        size: part.look.iconSize ?? 24,
        color: part.iconInk(c.inkFaint),
      ),
    );
    final box = WeSurface(
      face: face,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: part.look.minimumSize?.height ?? 36,
        ),
        child: Padding(
          padding: part.padding(const EdgeInsets.symmetric(horizontal: 8)),
          child: Row(
            children: [
              if (!rests) ...[sign, const SizedBox(width: 4)],
              Expanded(
                child: rests
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          details.editableText,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              sign,
                              if (hint != null) const SizedBox(width: 4),
                              if (hint != null)
                                Flexible(
                                  child: ExcludeSemantics(
                                    child: Text(
                                      hint,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: text.copyWith(color: c.inkFaint),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      )
                    : weEntry(
                        details,
                        part,
                        text,
                        hintText: hint,
                        oneLine: true,
                      ),
              ),
              if (!details.isEmpty && enabled)
                RawButton(
                  semanticLabel: RawWidgetsLocalizations.of(context)
                      .clearButtonTooltip,
                  onPressed: () {
                    controller.clear();
                    onChanged?.call('');
                  },
                  builder: (context, states, _) => WePressable(
                    // The field has the room over and under it.
                    minSize: Size(RawTapTargets.of(context).sizeOn().width, 0),
                    child: weFieldKey(
                      context,
                      const WeIcon(WeIcons.close2Filled),
                      states,
                      ink: part.colors.inkFaint,
                      least: 28,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return WeReach(child: box);
  }
}
