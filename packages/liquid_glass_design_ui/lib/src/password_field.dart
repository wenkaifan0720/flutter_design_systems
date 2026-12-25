import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawInputDecorator,
        RawPasswordController,
        RawPasswordReveal,
        RawTapTargetPadding;

import 'fields.dart' show GlassTextField, GlassTextFieldStyle, fieldStyleOf;
import 'glass.dart' show GlassScope, GlassShape;
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'tones.dart';

/// A field for a password, with an eye at its end that shows what is typed and hides it again.
///
/// Apple's secure fields show dots and nothing to show them with; the eye is this look's own, drawn in the field's quiet ink as the combo
/// box's chevron is. A tap on it, Enter or Space on it, or a screen reader's press shows the password, and the eye is struck through; again
/// hides it. The field keeps the keys and the caret as it flips. While [hideOnBlur] is on, a password that shows hides again when the keys
/// leave the field. A screen reader hears the eye as a button, "Show password" or "Hide password", selected while the password shows.
///
/// A wrong password ([error]) empties the field and says so under it until a character is typed, as a wrong code does in
/// [GlassOtpField]; nothing shakes or moves.
///
/// It is the grey capsule on a phone and an iPad, and AppKit's white box with a line where the parts have a Mac's sizes ([GlassSizes]), as
/// [GlassTextField] is with [fieldStyle]. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassPasswordField(hintText: 'Password', onChanged: (words) => password = words)
/// ```
class GlassPasswordField extends StatefulWidget {
  /// Creates a password field.
  const GlassPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.passwordController,
    this.hintText,
    this.fieldStyle,
    this.enabled = true,
    this.autofocus = false,
    this.hideOnBlur = true,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.semanticLabel,
    this.error,
    this.brightness,
  });

  /// The password; the field keeps its own when null.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether the password shows, for an app that shows or hides it itself; the field keeps its own when null.
  final RawPasswordController? passwordController;

  /// Words shown while it is empty.
  final String? hintText;

  /// The grey capsule, AppKit's box, glass or no box; null for the one that suits the device.
  final GlassTextFieldStyle? fieldStyle;

  /// Whether it can be used.
  final bool enabled;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether a password that shows hides again when the keys leave the field.
  final bool hideOnBlur;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// What the platform's autofill may put in it: a password, or [AutofillHints.newPassword] where one is made.
  final Iterable<String> autofillHints;

  /// Called on every change of the password.
  final ValueChanged<String>? onChanged;

  /// Called by the keyboard's action key.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing is done.
  final VoidCallback? onEditingComplete;

  /// What a screen reader calls the field.
  final String? semanticLabel;

  /// What was wrong with the password, or null. When it comes the field empties, and the words show under it, where the words of the field
  /// start, until a character is typed; a screen reader hears them as they come, and the field as invalid. Told after Return
  /// ([onSubmitted]), it puts the cursor back into the field for the next try, unless something else has the focus by then. A new error empties it again:
  /// set it back to null as the password changes ([onChanged]), so that the next wrong one is told too. Apple's secure fields have none;
  /// this is the look's own, worded as [GlassOtpField.error] is.
  ///
  /// ```dart
  /// GlassPasswordField(
  ///   error: wrong ? 'Wrong password' : null,
  ///   onChanged: (_) => setState(() => wrong = false),
  ///   onSubmitted: (password) async {
  ///     final ok = await signIn(password);
  ///     setState(() => wrong = !ok);
  ///   },
  /// )
  /// ```
  final String? error;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  State<GlassPasswordField> createState() => _GlassPasswordFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(EnumProperty('fieldStyle', fieldStyle, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(StringProperty('error', error, defaultValue: null))
      ..add(
        FlagProperty(
          'hideOnBlur',
          value: hideOnBlur,
          ifFalse: 'stays shown',
          defaultValue: true,
        ),
      );
  }
}

class _GlassPasswordFieldState extends State<GlassPasswordField> {
  FocusNode? _own;
  FocusNode get _node => widget.focusNode ?? (_own ??= FocusNode());

  TextEditingController? _ownWords;
  TextEditingController get _words =>
      widget.controller ?? (_ownWords ??= TextEditingController());

  // The words of a wrong password stay until a character is typed.
  bool _told = false;
  String _last = '';
  // Return leaves the field; a wrong password told after it brings the cursor back into the emptied field for the next try, as a Mac's
  // password prompts keep theirs, unless something else has taken the focus meanwhile.
  bool _submitted = false;

  void _submit(String password) {
    _submitted = true;
    widget.onSubmitted?.call(password);
  }

  @override
  void initState() {
    super.initState();
    _told = widget.error != null;
    if (_told) _words.clear();
    _last = _words.text;
    _words.addListener(_typed);
  }

  @override
  void didUpdateWidget(GlassPasswordField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _ownWords)?.removeListener(_typed);
      _words.addListener(_typed);
      _last = _words.text;
    }
    if (widget.error != null && widget.error != old.error) {
      final back = _submitted;
      _submitted = false;
      _told = true;
      _words.clear();
      if (back) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final now = FocusManager.instance.primaryFocus;
          if (mounted &&
              widget.enabled &&
              (now == null || now is FocusScopeNode)) {
            _node.requestFocus();
          }
        });
      }
    } else if (widget.error == null) {
      _told = false;
    }
  }

  void _typed() {
    final now = _words.text;
    if (now != _last) {
      _submitted = false;
    }
    if (now.length > _last.length && _told) setState(() => _told = false);
    _last = now;
  }

  @override
  void dispose() {
    _words.removeListener(_typed);
    _ownWords?.dispose();
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = fieldStyleOf(context, widget.fieldStyle),
        sizes = Sizes.of(context),
        desk = GlassSizes.isDesktopOf(context);
    // Under the field where its words start, in the words of a wrong code: 8 below it.
    final start = switch (style) {
      GlassTextFieldStyle.bordered => 8.0,
      GlassTextFieldStyle.plain => sizes.inset,
      _ => desk ? 12.0 : 16.0,
    };
    return RawInputDecorator(
      errorText: _told ? widget.error : null,
      enabled: widget.enabled,
      focusNode: _node,
      builder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          parts.control,
          if (parts.error case final error?)
            Padding(
              padding: EdgeInsetsDirectional.only(top: 8, start: start),
              child: TonesChange(
                brightness: widget.brightness,
                builder: (context, dark, _) => DefaultTextStyle.merge(
                  style: TextStyle(
                    fontSize: sizes.words,
                    color: Color.lerp(
                      const Color(0xFF000000),
                      const Color(0xFFFFFFFF),
                      dark,
                    ),
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.none,
                  ),
                  child: error,
                ),
              ),
            ),
        ],
      ),
      child: _field(),
    );
  }

  Widget _field() => RawPasswordReveal(
    controller: widget.passwordController,
    focusNode: _node,
    hideOnBlur: widget.hideOnBlur,
    builder: (context, password) => GlassTextField(
      controller: _words,
      focusNode: _node,
      hintText: widget.hintText,
      fieldStyle: fieldStyleOf(context, widget.fieldStyle),
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      obscureText: password.obscured,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onSubmitted: _submit,
      onEditingComplete: widget.onEditingComplete,
      semanticLabel: widget.semanticLabel,
      brightness: widget.brightness,
      trailing: _Eye(
        shown: !password.obscured,
        label: password.toggleLabel,
        onPressed: widget.enabled ? password.toggle : null,
        brightness: widget.brightness,
      ),
    ),
  );
}

// The eye at the field's end: open while the password is hidden, struck through while it shows. The stroke is drawn in as it shows and out
// as it hides.
class _Eye extends StatefulWidget {
  const _Eye({
    required this.shown,
    required this.label,
    required this.onPressed,
    required this.brightness,
  });

  final bool shown;
  final String label;
  final VoidCallback? onPressed;
  final Brightness? brightness;

  @override
  State<_Eye> createState() => _EyeState();
}

class _EyeState extends State<_Eye> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final sizes = Sizes.of(context),
        size = MediaQuery.textScalerOf(context).scale(sizes.body),
        desk = GlassSizes.isDesktopOf(context),
        still = MediaQuery.disableAnimationsOf(context),
        on = widget.onPressed != null;
    final mark = Size(size * 1.3, size * .88);
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: widget.onPressed,
        semanticLabel: widget.label,
        semanticSelected: widget.shown,
        excludeSemantics: true,
        mouseCursor: SystemMouseCursors.click,
        onStatesChanged: (states) {
          final focused = states.contains(WidgetState.focused);
          if (focused != _focused) setState(() => _focused = focused);
        },
        builder: (context, states, _) => TonesChange(
          brightness: widget.brightness,
          builder: (context, dark, strong) {
            final ink = Color.lerp(
              const Color(0xFF000000),
              const Color(0xFFFFFFFF),
              dark,
            )!;
            // The field's quiet ink, as the chevron of a combo box: 3:1 at the least on the field, deeper for more contrast.
            final alpha = !on
                ? .25
                : ui.lerpDouble(.5 + .05 * dark, .78, strong)!;
            return Opacity(
              opacity: states.contains(WidgetState.pressed) ? .4 : 1,
              child: Ring(
                shown: _focused,
                shape: const GlassShape.rounded(6),
                child: SizedBox(
                  width: mark.width + (desk ? 4 : 8),
                  // Within the line of a field: 20 high on a phone, 16 on a Mac.
                  height: math.max(mark.height, desk ? 16 : 20),
                  child: Center(
                    child: Eased(
                      to: widget.shown ? 1 : 0,
                      seconds: still ? 0 : .2,
                      curve: Curves.easeOut,
                      builder: (context, struck, _) => CustomPaint(
                        size: mark,
                        painter: _EyePainter(
                          struck,
                          ink.withValues(alpha: alpha),
                          size * (desk ? .09 : .085),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EyePainter extends CustomPainter {
  const _EyePainter(this.struck, this.color, this.stroke);

  // How much of the stroke through it is drawn, 0 to 1.
  final double struck;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // An almond, its corners at the sides and its lids at a sixth of its height from the top and the foot, and a round pupil.
    final eye = Path()
      ..moveTo(w * .04, h * .5)
      ..cubicTo(w * .27, h * .04, w * .73, h * .04, w * .96, h * .5)
      ..cubicTo(w * .73, h * .96, w * .27, h * .96, w * .04, h * .5)
      ..close();
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawPath(eye, line);
    canvas.drawCircle(Offset(w / 2, h / 2), h * .22, Paint()..color = color);
    if (struck > 0) {
      final from = Offset(w * .14, h * .02),
          to = Offset.lerp(from, Offset(w * .86, h * .98), struck)!;
      // A gap either side of the stroke, so that it reads apart from the lids it crosses.
      canvas.drawLine(
        from,
        to,
        Paint()
          ..blendMode = BlendMode.clear
          ..strokeWidth = stroke * 3
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(from, to, line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EyePainter old) =>
      old.struck != struck || old.color != color || old.stroke != stroke;
}
