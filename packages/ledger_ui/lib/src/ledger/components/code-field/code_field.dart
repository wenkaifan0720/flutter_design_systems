/// A one-time code in Ledger's hand: its figures each written on a short
/// rule, over ui_core's [RawOtpField].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/face.dart';
import '../../parts/field_frame.dart';
import '../../theme.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/corners.dart';

/// A one-time code (a bank's six figures, a card's PIN): each figure in the
/// serif on its own short rule, the code's halves parted by a wider gap,
/// its [labelText] in the small capitals over them and its [helperText] or [errorText]
/// under, as every Ledger field. The slot the next figure goes in rules the
/// accountant's double rule while the field has focus, drawn in from the
/// reading start as a pen draws it, with the caret standing on it; an
/// error rules every slot in the vermilion. One input under the slots, so
/// a pasted code or an offered one fills them all, the figures read left
/// to right in either direction, and a screen reader hears one field.
/// [onCompleted] runs when the last slot fills. [obscureText] writes a
/// bead for each figure (a PIN).
///
/// ```dart
/// LedgerCodeField(labelText: 'Code from your bank', length: 6, onCompleted: (code) {})
/// ```
class LedgerCodeField extends StatefulWidget {
  /// A code field of [length] slots.
  const LedgerCodeField({
    this.length = 6,
    this.labelText,
    this.helperText,
    this.errorText,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.obscureText = false,
    this.autofocus = false,
    this.semanticLabel,
    this.onChanged,
    this.onCompleted,
    this.style,
    super.key,
  }) : assert(length >= 1);

  /// How many figures.
  final int length;

  /// The small capitals over the slots.
  final String? labelText;

  /// The note under the slots.
  final String? helperText;

  /// What is wrong, in the vermilion; it replaces [helperText].
  final String? errorText;

  /// The code; null: the field's own.
  final RawOtpController? controller;

  /// The field's focus; null: the field's own.
  final FocusNode? focusNode;

  /// Whether it takes figures.
  final bool enabled;

  /// Whether each figure is written as a bead.
  final bool obscureText;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// What a screen reader calls it; null: the [labelText], else "One-time code".
  final String? semanticLabel;

  /// Called as the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code when its last slot fills.
  final ValueChanged<String>? onCompleted;

  /// Its look, over `components.textField`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('length', length))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawOtpController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscureText'),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onCompleted',
          onCompleted,
        ),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  State<LedgerCodeField> createState() => _LedgerCodeFieldState();
}

class _LedgerCodeFieldState extends State<LedgerCodeField> {
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final figure = t.figureSmall
        .sized(_figure)
        .line(_line)
        .copyWith(leadingDistribution: TextLeadingDistribution.even);
    final half = widget.length > 4 && widget.length.isEven
        ? widget.length ~/ 2
        : null;
    final field = RawOtpField(
      length: widget.length,
      controller: widget.controller,
      focusNode: _focus,
      enabled: widget.enabled,
      isError: widget.errorText != null || RawInputDecorator.isErrorOf(context),
      obscureText: widget.obscureText,
      autofocus: widget.autofocus,
      semanticLabel:
          widget.semanticLabel ??
          widget.labelText ??
          RawWidgetsLocalizations.of(context).oneTimeCodeLabel,
      onChanged: widget.onChanged,
      onCompleted: widget.onCompleted,
      layoutBuilder: (context, slots) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, slot) in slots.indexed) ...[
            if (i > 0) SizedBox(width: i == half ? _halfGap : _gap),
            slot,
          ],
        ],
      ),
      slotBuilder: (context, slot) {
        final so = LedgerStyleOf(
          [widget.style, t.components.textField],
          {
            if (!slot.enabled) WidgetState.disabled,
            if (slot.isError) WidgetState.error,
            if (slot.active && slot.focused) WidgetState.focused,
          },
        );
        final own = !slot.enabled
            ? t.border
            : slot.isError
            ? t.danger
            : slot.active && slot.focused
            ? t.textPrimary
            : t.headRule;
        final ink = so.edgeOver(own);
        // A side rings the slot in place of its rule, as on a field's line; a
        // plain one keeps an error's or a disabled slot's own colour.
        final ring = so.sideOver(own);
        final boxed =
            ring != null ||
            so.backgroundColor != null ||
            so.shadows != null ||
            ledgerGivesCorners(so);
        final shown = slot.obscured && slot.character.isNotEmpty
            ? '•'
            : slot.character;
        return Container(
          constraints: so.sized(
            const BoxConstraints.tightFor(width: _slot, height: _height),
          ),
          padding: so.padding(Directionality.of(context)),
          decoration: boxed
              ? BoxDecoration(
                  color: so.backgroundColor,
                  borderRadius: ledgerRadius(t, so, RawCorner.none),
                  border: ring == null ? null : Border.fromBorderSide(ring),
                  boxShadow: so.lift(null),
                )
              : null,
          child: LedgerSurface(
            style: LedgerSurfaceStyle(foregroundColor: ink),
            duration: LedgerTheme.of(context).motion.baseDuration,
            builder: (context, s, _) => Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  shown,
                  style: so.textStyleIn(
                    figure,
                    so.foregroundColor ??
                        (slot.enabled ? t.textPrimary : t.textTertiary),
                  ),
                ),
                // The caret on the slot the next figure goes in.
                if (slot.active && slot.focused && slot.character.isEmpty)
                  Container(width: _caret, height: _line, color: t.textPrimary),
                if (ring == null)
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    bottom: 0,
                    height: 1,
                    child: ColoredBox(color: s.foregroundColor),
                  ),
                // The double rule under the slot it writes in, drawn in.
                LedgerEase(
                  value: slot.active && slot.focused ? 1 : 0,
                  duration: LedgerTheme.of(context).motion.baseDuration,
                  builder: (context, drawn, _) => PositionedDirectional(
                    start: 0,
                    end: 0,
                    bottom: 1 + LedgerChromeMetrics.focusGap,
                    height: 1,
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: drawn.clamp(0.0, 1.0),
                      child: ColoredBox(color: s.foregroundColor),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    return RawInputDecorator(
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      focusNode: _focus,
      builder: (context, parts) => LedgerFieldFrame(
        parts: parts,
        displayLabel: widget.labelText,
        focusNode: _focus,
        labelCursor: SystemMouseCursors.text,
        ruled: false,
        // The cells at the line's start: the field's node is their width, the
        // box a tap reaches.
        line: Align(
          alignment: AlignmentDirectional.centerStart,
          child: parts.control,
        ),
      ),
      child: field,
    );
  }

  // Each slot 40 wide and 52 tall, 8 apart (20 between a code's halves);
  // its figure the serif at 28 on a 36 line; the caret 1.5.
  static const double _slot = 40;
  static const double _height = 52;
  static const double _gap = LedgerSpacing.s8;
  static const double _halfGap = LedgerSpacing.s20;
  static const double _figure = 28;
  static const double _line = 36;
  static const double _caret = 1.5;
}
