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

/// A search field, with a button that clears it. With [isFloating] it is above
/// the bottom of a page, and with [showCancel] there is a button beside it that
/// ends the search.
///
/// ```dart
/// OneSearchField(
///   hintText: 'Search tasks',
///   onChanged: (words) => setState(() => query = words),
/// )
/// ```
///
/// {@category Inputs}
class OneSearchField extends StatefulWidget {
  /// A search field.
  const OneSearchField({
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
    this.isFloating = false,
    this.trailing,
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

  /// Whether it is above the bottom of a page, with a shadow.
  final bool isFloating;

  /// What is at its end while it is empty, such as a [OneFieldButton] for
  /// speaking.
  final Widget? trailing;

  /// Its style, over [OneThemeData.textFieldStyle]: the background, the
  /// outline, the text, the corners, the space inside and the smallest size.
  final OneStyle? style;

  @override
  State<OneSearchField> createState() => _OneSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

class _OneSearchFieldState extends State<OneSearchField> {
  TextEditingController? _own;
  FocusNode? _ownFocus;
  bool _empty = true;
  bool _used = false;

  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'OneSearchField'));

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
    _empty = _text.text.isEmpty;
  }

  @override
  void didUpdateWidget(OneSearchField old) {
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
    final field = RawEscapeClears(
      child: OneFieldShape(
        height: widget.isFloating ? 53 : 51,
        floats: widget.isFloating,
        child: OneTextField(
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
          leading: OneTheme.glyph(context, RawGlyph.search),
          trailing: _empty || !widget.enabled
              ? widget.trailing
              : OneFieldButton(
                  icon: const OneClearMark(),
                  semanticLabel: words.clearButtonTooltip,
                  onPressed: _clear,
                ),
        ),
      ),
    );
    if (!widget.showCancel && !widget.isFloating) return field;
    if (widget.isFloating) {
      final grows = OneSprung(
        value: _used ? 340 : 243,
        motion: OneMotion.pill,
        builder: (context, width, child) => ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: child,
        ),
        child: field,
      );
      return _watched(
        // A page sees to its own foot.
        OneAtFoot.of(context) ? grows : OneKeepsClear(child: grows),
      );
    }
    return _watched(
      Row(
        children: [
          Expanded(child: field),
          OneSprung(
            value: _used || !_empty ? 1 : 0,
            motion: OneMotion.fold,
            builder: (context, t, child) => t <= 0.001
                ? const SizedBox.shrink()
                : ClipRect(
                    // Whole, it has room for its line of focus.
                    clipBehavior: t < 0.999 ? Clip.hardEdge : Clip.none,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: t.clamp(0.0, 1.0),
                      child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
                    ),
                  ),
            child: OneButton.text(
              onPressed: () {
                _clear();
                _focus.unfocus();
              },
              child: Text(words.cancelButtonLabel),
            ),
          ),
        ],
      ),
    );
  }

  // [child], told when something in it has the focus.
  Widget _watched(Widget child) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (has) => setState(() => _used = has),
    child: child,
  );
}

/// The small grey button that clears a field.
class OneClearMark extends StatelessWidget {
  /// The button.
  const OneClearMark({super.key});

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, const [], const {});
    final c = part.colors;
    return OneSurface(
      face: OneFace(fill: c.hint, radius: 9),
      child: SizedBox.square(
        dimension: 18,
        child: Center(
          child: OneIcon(
            OneIcons.close,
            size: 10,
            weight: 3.4,
            color: part.ground.cardColor(c),
            applyTextScaling: false,
          ),
        ),
      ),
    );
  }
}
