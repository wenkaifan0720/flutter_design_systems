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

export 'package:ui_core/ui_core.dart' show RawOtpController;

/// A box for each character of a code that was sent to the user.
///
/// ```dart
/// Win95OtpField(
///   labelText: 'Code from the message',
///   onCompleted: check,
/// )
/// ```
///
/// {@category Forms}
class Win95OtpField extends StatelessWidget {
  /// A field for a code of [length] characters.
  const Win95OtpField({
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

  /// Its style, over [Win95ThemeData.textFieldStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    final theme = Win95Theme.of(context);
    final touched = Win95Theme.isTouched(context);
    final layers = [style, theme.textFieldStyle];
    final letters = Win95StyleOf(
      layers,
      const {},
    ).text(touched ? theme.textTheme.heading : theme.textTheme.body);
    final line = win95LineOf(context, letters);
    final gap = touched ? 6 : 4;
    return Win95Field(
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
          final height = math.max(line + 8, touched ? 44 : 21);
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
    List<Win95Style?> layers,
    TextStyle letters,
    RawOtpSlot slot,
    (int, int) size,
  ) {
    final c = Win95Theme.of(context).colors;
    final here = slot.active && slot.focused;
    final states = {
      if (here) WidgetState.focused,
      if (slot.isError) WidgetState.error,
      if (!enabled) WidgetState.disabled,
    };
    final look = Win95StyleOf(layers, states);
    final ink =
        look.foregroundColor ?? (enabled ? c.fieldText : c.disabledText);
    return Win95Paint(
      size: size,
      painter: (canvas) {
        final (w, h) = size;
        win95ListFrame(
          canvas,
          c,
          ground: look.backgroundColor ?? (enabled ? c.field : c.face),
        );
        // A character that the next one replaces is highlighted, as selected text.
        if (here && slot.filled) canvas.rect(2, 2, w - 4, h - 4, c.selection);
        if (here && !slot.filled) {
          final high = h - 2 * (h ~/ 4);
          canvas.rect(w ~/ 2, h ~/ 4, 1, high, ink);
        }
      },
      child: !slot.filled
          ? null
          : Win95Align(
              child: win95Label(
                context,
                Text(slot.obscured ? '*' : slot.character),
                style: letters,
                color: here ? c.onSelection : ink,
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
