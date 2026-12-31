import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../icons/icons.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'text_field.dart';
import 'well.dart';

/// A search field, with a button that clears it. With [showCancel] there is a
/// button beside it that ends the search.
///
/// ```dart
/// HyperSearchField(
///   hintText: 'Search tasks',
///   onChanged: (words) => setState(() => query = words),
/// )
/// ```
///
/// {@category Inputs}
class HyperSearchField extends StatefulWidget {
  /// A search field.
  const HyperSearchField({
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
    this.showCancel = false,
    this.style,
  });

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The name for a screen reader, if there is no [labelText]; null is "Search"
  /// in the app's language.
  final String? semanticLabel;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Called with the text when Enter is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether there is a button beside it that ends the search, while it is
  /// used.
  final bool showCancel;

  /// Its style, over [HyperThemeData.textFieldStyle]: the background, the
  /// outline, the text, the corners, the space inside and the smallest size.
  final HyperStyle? style;

  @override
  State<HyperSearchField> createState() => _HyperSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _HyperSearchFieldState extends State<HyperSearchField> {
  TextEditingController? _own;
  FocusNode? _ownFocus;
  bool _empty = true;
  bool _used = false;

  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'HyperSearchField'));

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
    _empty = _text.text.isEmpty;
  }

  @override
  void didUpdateWidget(HyperSearchField old) {
    super.didUpdateWidget(old);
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

  void _clear() {
    _text.clear();
    widget.onChanged?.call('');
  }

  void _changed() {
    if (_text.text.isEmpty != _empty) setState(() => _empty = !_empty);
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final round =
        widget.style?.borderRadius == null &&
        HyperTheme.of(context).textFieldStyle?.borderRadius == null;
    final field = RawEscapeClears(
      child: HyperFieldShape(
        height: 44,
        radius: round ? 100 : 16,
        child: HyperTextField(
          controller: _text,
          focusNode: _focus,
          labelText: widget.labelText,
          hintText: widget.hintText,
          semanticLabel:
              widget.semanticLabel ??
              (widget.labelText == null ? words.searchFieldLabel : null),
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          textInputAction: TextInputAction.search,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          style: widget.style,
          leading: HyperTheme.glyph(context, RawGlyph.search),
          trailing: _empty || !widget.enabled
              ? null
              : HyperFieldButton(
                  icon: const HyperClearMark(),
                  semanticLabel: words.clearButtonTooltip,
                  onPressed: _clear,
                ),
        ),
      ),
    );
    if (!widget.showCancel) return field;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (has) => setState(() => _used = has),
      child: Row(
        children: [
          Expanded(child: field),
          HyperSprung(
            value: _used || !_empty ? 1 : 0,
            motion: HyperMotion.fold,
            builder: (context, t, child) => t <= 0.001
                ? const SizedBox.shrink()
                : ClipRect(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: t.clamp(0.0, 1.0),
                      child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
                    ),
                  ),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 10),
              child: HyperIconButton(
                icon: const HyperIcon(HyperIcons.close, size: 23.5, weight: 2),
                semanticLabel: words.cancelButtonLabel,
                // As high as the field.
                style: const HyperStyle(
                  minimumSize: WidgetStatePropertyAll(Size.square(44)),
                ),
                onPressed: () {
                  _clear();
                  _focus.unfocus();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The small grey button that clears a field.
class HyperClearMark extends StatelessWidget {
  /// The button.
  const HyperClearMark({super.key});

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, const [], const {});
    final c = part.colors;
    return HyperSurface(
      face: HyperFace(fill: c.mark, radius: 9),
      child: SizedBox.square(
        dimension: 18,
        child: Center(
          child: HyperIcon(
            HyperIcons.close,
            size: 10,
            weight: 3.4,
            color: c.isScene ? c.onAccent : c.card,
            applyTextScaling: false,
          ),
        ),
      ),
    );
  }
}
