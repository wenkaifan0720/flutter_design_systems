import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'text_field.dart';
import 'window_scope.dart';

export 'package:ui_core/ui_core.dart' show RawOtpController;

/// A box for each character of a code that was sent to the user.
///
/// ```dart
/// MacOs9OtpField(
///   labelText: 'Code from the message',
///   onCompleted: check,
/// )
/// ```
///
/// {@category Forms}
class MacOs9OtpField extends StatelessWidget {
  /// A field for a code of [length] characters.
  const MacOs9OtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.style,
  });

  /// How many characters the code has.
  final int length;

  /// The code; null lets the field keep it.
  final RawOtpController? controller;

  /// The focus node of the field.
  final FocusNode? focusNode;

  /// Called with the code after each change.
  final ValueChanged<String>? onChanged;

  /// Called with the code when its last character is there.
  final ValueChanged<String>? onCompleted;

  /// The label above the boxes.
  final String? labelText;

  /// What helps to fill in the code, in small letters under the boxes.
  final String? helperText;

  /// What is wrong with the code, in red under the boxes.
  final String? errorText;

  /// The name for screen readers, if there is no [labelText].
  final String? semanticLabel;

  /// Whether dots stand for the characters.
  final bool obscureText;

  /// Whether the field can be used.
  final bool enabled;

  /// Whether the field takes the focus when it appears.
  final bool autofocus;

  /// Its style, over [MacOs9ThemeData.textFieldStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final grid = MacOs9Grid.of(context);
    final theme = MacOs9Theme.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final layers = [style, theme.textFieldStyle];
    final letters = MacOs9StyleOf(
      layers,
      const {},
    ).text(touched ? theme.textTheme.heading : theme.textTheme.body);
    final line = macOs9LineOf(context, letters);
    final gap = touched ? 6 : 4;
    return MacOs9Field(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      child: LayoutBuilder(
        builder: (context, box) {
          // The boxes grow narrower to fit, never past a character's room.
          final room = box.maxWidth.isFinite
              ? ((box.maxWidth / grid.unit + 1e-3).floor() -
                        gap * (length - 1)) ~/
                    length
              : 1000;
          final width = math.max(line, math.min(room, line + 8));
          final height = math.max(line + 8, touched ? 44 : 24);
          return Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: RawOtpField(
              length: length,
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onCompleted: onCompleted,
              enabled: enabled,
              isError: errorText != null,
              obscureText: obscureText,
              autofocus: autofocus,
              semanticLabel: semanticLabel ?? labelText,
              layoutBuilder: (context, slots) => Row(
                mainAxisSize: MainAxisSize.min,
                spacing: grid.size(gap),
                children: slots,
              ),
              slotBuilder: (context, slot) =>
                  _slot(context, layers, letters, slot, (width, height)),
            ),
          );
        },
      ),
    );
  }

  Widget _slot(
    BuildContext context,
    List<MacOs9Style?> layers,
    TextStyle letters,
    RawOtpSlot slot,
    (int, int) size,
  ) {
    final c = MacOs9Theme.of(context).colors;
    final here = slot.active && slot.focused;
    final states = macOs9Shown(context, {
      if (here) WidgetState.focused,
      if (slot.isError) WidgetState.error,
      if (!enabled) WidgetState.disabled,
    });
    final look = MacOs9StyleOf(layers, states);
    final ink = look.foregroundColor ?? c.fieldText;
    return MacOs9Paint(
      size: size,
      painter: (canvas) {
        final (w, h) = size;
        macOs9FieldFace(
          canvas,
          0,
          0,
          w,
          h,
          c,
          states: states,
          color: look.backgroundColor ?? c.field,
        );
        if (here && !slot.filled) {
          final high = h - 2 * (h ~/ 4);
          canvas.rect(w ~/ 2, h ~/ 4, 1, high, ink);
        }
      },
      child: !slot.filled
          ? null
          : MacOs9Align(
              child: macOs9Label(
                Text(slot.obscured ? '•' : slot.character),
                style: letters,
                color: ink,
                alignment: Alignment.center,
              ),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('length', length, defaultValue: 6))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}
