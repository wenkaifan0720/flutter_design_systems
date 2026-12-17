import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'field.dart';
import 'kit.dart';
import '../material/merge.dart';

/// A field for a figure: typed, or stepped with the minus and plus keys at
/// its end. The arrow keys step it by [step], Page Up and Page Down by
/// [pageStep]; a screen reader hears it as a value it can raise and lower.
///
/// ```dart
/// PolariscopeNumberField(
///   label: 'Hours',
///   value: hours,
///   min: 0,
///   max: 24,
///   step: 0.5,
///   fractionDigits: 1,
///   onChanged: (v) => setState(() => hours = v),
/// )
/// ```
///
/// {@category Inputs}
class PolariscopeNumberField extends StatelessWidget {
  /// A field holding [value], reporting each new value to [onChanged]; null
  /// [onChanged] disables it.
  const PolariscopeNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.pageStep,
    this.fractionDigits,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.merge,
  });

  /// The figure; null while the field is empty.
  final double? value;

  /// Called with each new figure, or null when the field is cleared.
  final ValueChanged<double?>? onChanged;

  /// The lowest figure.
  final double? min;

  /// The highest figure.
  final double? max;

  /// How far a key or an arrow steps it.
  final double step;

  /// How far Page Up and Page Down step it; ten steps when null.
  final double? pageStep;

  /// The digits after the point it shows and keeps.
  final int? fractionDigits;

  /// The text, when the caller holds it.
  final TextEditingController? controller;

  /// Its focus.
  final FocusNode? focusNode;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  /// The words over it.
  final String? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// An error under it, drawn as a notch in its window.
  final String? errorText;

  /// What a screen reader calls it; [label] when null.
  final String? semanticLabel;

  /// How a screen reader says a figure.
  final String Function(double value)? semanticFormatterCallback;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final error = errorText != null;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      window: RawNumberField(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        step: step,
        pageStep: pageStep,
        fractionDigits: fractionDigits,
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel ?? label,
        semanticFormatterCallback: semanticFormatterCallback,
        fieldBuilder: (context, field) => PaneText(
          controller: field.controller,
          focusNode: field.focusNode,
          keyboardType: field.keyboardType,
          inputFormatters: field.inputFormatters,
          onEditingComplete: field.onEditingComplete,
          hintText: hintText,
          enabled: enabled,
        ),
        buttonBuilder: (context, button) => FieldKey(
          icon: PolariscopeIcon(
            button.isIncrement ? PolariscopeIcons.plus : PolariscopeIcons.minus,
          ),
          states: button.states,
        ),
        layoutBuilder: (context, field, decrement, increment) => FocusWithin(
          typing: true,
          builder: (context, focused) => FieldWindow(
            kind: PolariscopeNumberField,
            merge: merge,
            focused: focused,
            typing: true,
            enabled: enabled,
            error: error,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                error ? kFieldNotchRoom : 14,
                12,
                8,
                12,
              ),
              child: Row(
                children: [
                  Expanded(child: field),
                  const Gap(8),
                  decrement,
                  const Gap(4),
                  increment,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A one-time code in [length] cells, typed or pasted at once. It fills
/// from the system's suggested code where the platform offers one.
///
/// The cells are one window: the cell taking the next character carries
/// the caret, an error notches the window's start.
///
/// {@category Inputs}
class PolariscopeOtpField extends StatelessWidget {
  /// A code of [length] characters.
  const PolariscopeOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.label,
    this.helperText,
    this.errorText,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.semanticLabel,
    this.merge,
  });

  /// How many characters the code has.
  final int length;

  /// The code, when the caller holds it.
  final RawOtpController? controller;

  /// Its focus.
  final FocusNode? focusNode;

  /// Called with the code as it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code once every cell holds a character.
  final ValueChanged<String>? onCompleted;

  /// The words over it.
  final String? label;

  /// Help under it.
  final String? helperText;

  /// An error under it.
  final String? errorText;

  /// Whether the characters are hidden.
  final bool obscureText;

  /// Whether it takes a code.
  final bool enabled;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  /// What a screen reader calls it; [label] when null.
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final error = errorText != null;
    final scaler = MediaQuery.textScalerOf(context);
    final cellWide = math.max(36.0, scaler.scale(20) + 18);
    final style = theme.textTheme.title.copyWith(
      color: enabled ? c.ink : c.annealedInk,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      window: LayoutBuilder(
        builder: (context, box) {
          // The cells narrow, never past a glyph's room, to fit the width.
          final room =
              box.maxWidth - (error ? kFieldNotchRoom : 8) - 8 - (length - 1);
          final cell = math.max(
            scaler.scale(20) * 0.8,
            math.min(cellWide, room / length),
          );
          return Align(
            alignment: AlignmentDirectional.centerStart,
            child: FocusWithin(
              typing: true,
              builder: (context, focused) => FieldWindow(
                kind: PolariscopeOtpField,
                merge: merge,
                focused: focused,
                typing: true,
                enabled: enabled,
                error: error,
                minHeight: math.max(52, scaler.scale(22) + 24),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    error ? kFieldNotchRoom : 8,
                    0,
                    8,
                    0,
                  ),
                  child: RawOtpField(
                    length: length,
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: onChanged,
                    onCompleted: onCompleted,
                    enabled: enabled,
                    isError: error,
                    obscureText: obscureText,
                    autofocus: autofocus,
                    semanticLabel: semanticLabel ?? label,
                    textDirection: TextDirection.ltr,
                    layoutBuilder: (context, slots) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < slots.length; i++) ...[
                          // The rules say how many characters the code
                          // takes: faint ink, not the hairline rule.
                          if (i > 0)
                            _CellRule(height: cell * 0.7, color: c.inkFaint),
                          slots[i],
                        ],
                      ],
                    ),
                    slotBuilder: (context, slot) => SizedBox(
                      width: cell,
                      height: math.max(52, scaler.scale(22) + 24),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          ReliefText(
                            slot.obscured && slot.filled ? '•' : slot.character,
                            style: style,
                          ),
                          if (slot.active && slot.focused && !slot.filled)
                            Container(
                              width: 2,
                              height: cell * 0.6,
                              color: c.ink,
                            ),
                          if (slot.active && slot.focused && slot.filled)
                            Positioned(
                              left: 8,
                              right: 8,
                              bottom: 10,
                              child: Container(height: 2, color: c.ink),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CellRule extends StatelessWidget {
  const _CellRule({required this.height, required this.color});

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: height, color: color);
}

/// Words gathered as tags in a field: typed and ended with Enter or a
/// separator, or chosen from [options] as they are typed. Backspace in the
/// empty entry reaches the last tag; a screen reader removes one with its
/// actions.
///
/// {@category Inputs}
class PolariscopeTagInput<T extends Object> extends StatelessWidget {
  /// A field holding [values], reporting each new list to [onChanged].
  const PolariscopeTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.displayStringForOption = _words,
    this.onCreate,
    this.maxTags,
    this.separators = const [','],
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.merge,
  });

  static String _words(Object option) => option.toString();

  /// The tags.
  final List<T> values;

  /// Called with the new list of tags.
  final ValueChanged<List<T>> onChanged;

  /// Suggestions, filtered by what is typed.
  final Iterable<T> options;

  /// How a tag reads.
  final String Function(T value) displayStringForOption;

  /// Turns typed words into a tag; null takes only [options].
  final T? Function(String text)? onCreate;

  /// The most tags it holds.
  final int? maxTags;

  /// Typed characters that end a tag.
  final List<String> separators;

  /// The entry's text, when the caller holds it.
  final TextEditingController? controller;

  /// The entry's focus.
  final FocusNode? focusNode;

  /// The words over it.
  final String? label;

  /// Shown while the entry is empty.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// An error under it.
  final String? errorText;

  /// Whether it takes tags.
  final bool enabled;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final error = errorText != null;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      window: IgnorePointer(
        ignoring: !enabled,
        child: RawTagInput<T>(
          values: values,
          onChanged: onChanged,
          options: options,
          displayStringForOption: displayStringForOption,
          onCreate: onCreate,
          maxTags: maxTags,
          separators: separators,
          controller: controller,
          focusNode: focusNode,
          semanticLabel: label,
          fieldBuilder: (context, field) => PaneText(
            controller: field.controller,
            focusNode: field.focusNode,
            hintText: values.isEmpty ? hintText : null,
            enabled: enabled,
            onSubmitted: (_) => field.submit(),
          ),
          tagBuilder: (context, value, tag) => _Tag(
            label: displayStringForOption(value),
            focused: tag.focused,
            enabled: enabled,
            onDeleted: tag.onDeleted,
          ),
          optionBuilder: (context, option, states) => PolariscopeMenuItem(
            label: displayStringForOption(option),
            states: states,
          ),
          surfaceBuilder: (context, list) => Padding(
            padding: const EdgeInsets.only(top: 6),
            child: PolariscopeMenuSurface(
              child: Padding(padding: const EdgeInsets.all(6), child: list),
            ),
          ),
          layoutBuilder: (context, tags, field) => FocusWithin(
            typing: true,
            builder: (context, focused) => FieldWindow(
              kind: PolariscopeTagInput,
              merge: merge,
              focused: focused,
              typing: true,
              enabled: enabled,
              error: error,
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  error ? kFieldNotchRoom : 10,
                  8,
                  10,
                  8,
                ),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ...tags,
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 96,
                        minHeight: 30,
                      ),
                      child: IntrinsicWidth(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(start: 4),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: 1,
                            child: field,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.focused,
    required this.enabled,
    required this.onDeleted,
  });

  final String label;
  final bool focused;
  final bool enabled;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final ink = enabled ? c.ink : c.annealedInk;
    final scaler = MediaQuery.textScalerOf(context);
    final h = math.max(30.0, scaler.scale(14) + 14);
    return SizedBox(
      height: h,
      child: Moulding(
        mould: Mould(ground: groundOf(context), radius: h / 2, residual: 0.6),
        focused: focused,
        enabled: enabled,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: ReliefText(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.label.copyWith(
                    color: ink,
                    fontSize: 14,
                  ),
                ),
              ),
              const Gap(2),
              // The screen reader removes a tag with its action: the cross
              // is for the pointer alone.
              MouseRegion(
                cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: enabled ? onDeleted : null,
                  child: SizedBox.square(
                    dimension: h - 6,
                    child: Center(
                      child: PolariscopeIcon(
                        PolariscopeIcons.close,
                        size: 14,
                        color: enabled ? c.inkSoft : c.annealedInk,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A box to add files through: a message, a key that opens the platform's
/// picker ([onPressed]), and the files chosen so far, each with a key to
/// take it away.
///
/// The picking itself is the app's (a file_picker plugin or a platform
/// channel): this part shows the request and the result.
///
/// {@category Inputs}
class PolariscopeFileUpload extends StatelessWidget {
  /// A box listing [files] by name.
  const PolariscopeFileUpload({
    super.key,
    required this.onPressed,
    required this.buttonLabel,
    this.files = const [],
    this.onRemoved,
    this.label,
    this.message,
    this.helperText,
    this.errorText,
    this.merge,
  });

  /// Opens the picker; null disables the box.
  final VoidCallback? onPressed;

  /// The key's words.
  final String buttonLabel;

  /// The files' names.
  final List<String> files;

  /// Called with the index of a file to take away; null shows no keys.
  final ValueChanged<int>? onRemoved;

  /// The words over it.
  final String? label;

  /// What it takes ('PDF or PNG, up to 10 MB').
  final String? message;

  /// Help under it.
  final String? helperText;

  /// An error under it.
  final String? errorText;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final enabled = onPressed != null;
    final error = errorText != null;
    final remove = RawWidgetsLocalizations.of(context).deleteButtonTooltip;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      window: Semantics(
        container: true,
        label: label,
        child: FieldWindow(
          kind: PolariscopeFileUpload,
          merge: merge,
          focused: false,
          enabled: enabled,
          error: error,
          minHeight: 96,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              error ? kFieldNotchRoom : 16,
              16,
              16,
              16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PolariscopeIcon(
                      PolariscopeIcons.upload,
                      size: 22,
                      color: enabled ? c.inkSoft : c.annealedInk,
                    ),
                    if (message != null)
                      ReliefText(
                        message!,
                        style: theme.textTheme.small.copyWith(
                          color: enabled ? c.inkSoft : c.annealedInk,
                        ),
                      ),
                    PolariscopeButton(
                      onPressed: onPressed,
                      icon: const PolariscopeIcon(PolariscopeIcons.plus),
                      child: Text(buttonLabel),
                    ),
                  ],
                ),
                for (var i = 0; i < files.length; i++) ...[
                  if (i == 0)
                    const Gap(12)
                  else
                    Container(height: 1, color: c.rule),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Row(
                      children: [
                        Expanded(
                          child: ReliefText(
                            files[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.body.copyWith(color: c.ink),
                          ),
                        ),
                        if (onRemoved != null)
                          RawButton(
                            onPressed: () => onRemoved!(i),
                            semanticLabel: '$remove ${files[i]}',
                            builder: (context, states, _) => FieldKey(
                              icon: const PolariscopeIcon(
                                PolariscopeIcons.close,
                              ),
                              states: states,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A rating in stars: tapped or dragged, stepped with the arrow keys, read
/// as a value a screen reader can raise and lower. [readOnly] shows a
/// rating that cannot be changed.
///
/// {@category Inputs}
class PolariscopeRating extends StatelessWidget {
  /// A rating of [value] out of [count].
  const PolariscopeRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.count = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.size = 28,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.merge,
  });

  /// The rating.
  final double value;

  /// Called with each new rating; null disables it.
  final ValueChanged<double>? onChanged;

  /// How many stars.
  final int count;

  /// Whether a half star can be chosen.
  final bool allowHalf;

  /// Whether it only shows the rating.
  final bool readOnly;

  /// A star's size.
  final double size;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its focus.
  final FocusNode? focusNode;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    final enabled = onChanged != null && !readOnly;
    return FocusWithin(
      builder: (context, focused) => RawRating(
        value: value,
        onChanged: onChanged,
        itemCount: count,
        allowHalf: allowHalf,
        readOnly: readOnly,
        semanticLabel: semanticLabel,
        focusNode: focusNode,
        autofocus: autofocus,
        layoutBuilder: (context, items) {
          final row = Row(mainAxisSize: MainAxisSize.min, children: items);
          if (readOnly) return row;
          // A rating that can change is a strip of plastic the stars are
          // printed on: it takes the press and the focus.
          return Moulding(
            kind: PolariscopeRating,
            merge: merge,
            mould: Mould(
              ground: onChanged == null ? c.annealed : groundOf(context),
              radius: size / 2 + 6,
              residual: 0.5,
              annealed: onChanged == null,
            ),
            focused: focused,
            enabled: enabled,
            child: Padding(padding: const EdgeInsets.all(6), child: row),
          );
        },
        itemBuilder: (context, item) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: CustomPaint(
            size: Size.square(size),
            painter: _StarPainter(
              fill: item.fill,
              ink: onChanged == null && !readOnly ? c.annealedInk : c.key,
              outline: onChanged == null && !readOnly
                  ? c.annealedInk
                  : c.inkSoft,
              preview: item.isPreview,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter({
    required this.fill,
    required this.ink,
    required this.outline,
    required this.preview,
    required this.rtl,
  });

  final double fill;
  final Color ink;
  final Color outline;
  final bool preview;
  final bool rtl;

  Path _star(Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + size.height * 0.04;
    final r = size.width * 0.47;
    final r2 = r * 0.45;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final rr = i.isEven ? r : r2;
      final p = Offset(cx + rr * math.cos(a), cy + rr * math.sin(a));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final star = _star(size);
    if (fill > 0) {
      final w = size.width * fill;
      canvas
        ..save()
        ..clipRect(
          rtl
              ? Rect.fromLTWH(size.width - w, 0, w, size.height)
              : Rect.fromLTWH(0, 0, w, size.height),
        )
        ..drawPath(
          star,
          Paint()..color = preview ? ink.withValues(alpha: ink.a * 0.55) : ink,
        )
        ..restore();
    }
    canvas.drawPath(
      star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round
        ..color = fill >= 1 && !preview ? ink : outline,
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.fill != fill ||
      old.ink != ink ||
      old.outline != outline ||
      old.preview != preview ||
      old.rtl != rtl;
}

/// A range's two values, as [PolariscopeRangeSlider] holds them.
typedef PolariscopeRangeValues = RawRangeValues;

/// A range between two pins in one slot: dragged, tapped (the nearer pin
/// comes), stepped with the arrow keys once a pin has focus.
///
/// {@category Inputs}
class PolariscopeRangeSlider extends StatefulWidget {
  /// A range of [values] between [min] and [max].
  const PolariscopeRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.onChangeStart,
    this.onChangeEnd,
    this.startLabel,
    this.endLabel,
    this.semanticFormatterCallback,
    this.merge,
  });

  /// The range.
  final PolariscopeRangeValues values;

  /// Called with each new range; null disables it.
  final ValueChanged<PolariscopeRangeValues>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How many steps the range snaps to; null for none.
  final int? divisions;

  /// The least room between the pins.
  final double minGap;

  /// Called when a drag starts.
  final ValueChanged<PolariscopeRangeValues>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<PolariscopeRangeValues>? onChangeEnd;

  /// What a screen reader calls the start pin.
  final String? startLabel;

  /// What a screen reader calls the end pin.
  final String? endLabel;

  /// How a screen reader says a value.
  final String Function(double value)? semanticFormatterCallback;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  State<PolariscopeRangeSlider> createState() => _RangeSliderState();
}

class _RangeSliderState extends State<PolariscopeRangeSlider>
    with KeyStates<PolariscopeRangeSlider> {
  static const _h = 32.0;

  // The pin a finger is down on, from the pointer itself: the pins lie over
  // the track and take the touch, and a drag only claims it past the touch
  // slop, so the press shows on the down rather than when the pin moves.
  int? _touched;

  void _down(PointerDownEvent e, double width) {
    final span = widget.max - widget.min;
    final usable = width - _h;
    if (span <= 0 || !usable.isFinite || usable <= 0) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    double centre(double v) {
      final f = ((v - widget.min) / span).clamp(0.0, 1.0);
      return _h / 2 + usable * (rtl ? 1 - f : f);
    }

    final x = e.localPosition.dx;
    final a = (x - centre(widget.values.start)).abs();
    final b = (x - centre(widget.values.end)).abs();
    setState(() => _touched = b < a ? 1 : 0);
  }

  void _up(PointerEvent _) {
    if (_touched != null) setState(() => _touched = null);
  }

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    final enabled = widget.onChanged != null;
    return LayoutBuilder(
      builder: (context, box) {
        // RawRangeSlider's own length when its width is unbounded.
        final w = box.maxWidth.isFinite ? box.maxWidth : 144.0;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final span = widget.max - widget.min;
        // The pins' centres: the track runs between them at the ends, the
        // plastic half a pin past it each way.
        Offset pin(double v) {
          final f = span <= 0 ? 0.0 : ((v - widget.min) / span).clamp(0.0, 1.0);
          return Offset(_h / 2 + (w - _h) * (rtl ? 1 - f : f), _h / 2);
        }

        final a = pin(widget.values.start);
        final b = pin(widget.values.end);
        final focus = focusedKey;
        final pressed = enabled ? _touched ?? pressedKey : null;
        final at = pressed ?? focus;
        // The plastic holds the whole slider, its pins too: a press or a
        // drag on a pin loads the plastic under it, and the load follows
        // the pointer.
        return Listener(
          onPointerDown: enabled ? (e) => _down(e, w) : null,
          onPointerUp: _up,
          onPointerCancel: _up,
          child: Moulding(
            kind: PolariscopeRangeSlider,
            merge: widget.merge,
            mould: Mould(
              ground: enabled ? groundOf(context) : c.annealed,
              radius: _h / 2,
              annealed: !enabled,
              slot: _slot(w),
            ),
            pressed: pressed != null,
            focused: focus != null,
            focusBox: at == null
                ? null
                : Rect.fromCircle(center: at == 0 ? a : b, radius: _h / 2),
            enabled: enabled,
            core: 11,
            child: _slider(c, enabled),
          ),
        );
      },
    );
  }

  static Rect _slot(double w) =>
      Rect.fromLTRB(12, _h / 2 - 2, w - 12, _h / 2 + 2);

  Widget _slider(PolariscopeColors c, bool enabled) {
    return RawRangeSlider(
      values: widget.values,
      onChanged: widget.onChanged,
      min: widget.min,
      max: widget.max,
      divisions: widget.divisions,
      minGap: widget.minGap,
      onChangeStart: widget.onChangeStart,
      onChangeEnd: widget.onChangeEnd,
      startLabel: widget.startLabel,
      endLabel: widget.endLabel,
      semanticFormatterCallback: widget.semanticFormatterCallback,
      thumbSize: const Size(_h, _h),
      thumbBuilder: (context, index, states) {
        reportKey(index, states);
        return const SizedBox.square(dimension: _h);
      },
      trackBuilder: (context, track) => LayoutBuilder(
        builder: (context, box) {
          // The track's box runs between the pins' centres at the ends;
          // the print reaches half a pin past it each way.
          final inner = box.maxWidth;
          final w = inner + _h;
          final rtl = Directionality.of(context) == TextDirection.rtl;
          double x(double f) => _h / 2 + inner * (rtl ? 1 - f : f);
          final off = !track.enabled;
          return SizedBox(
            width: inner,
            height: _h,
            child: OverflowBox(
              minWidth: w,
              maxWidth: w,
              child: CustomPaint(
                size: Size(w, _h),
                painter: _RangePainter(
                  slot: _slot(w),
                  a: Offset(x(track.start), _h / 2),
                  b: Offset(x(track.end), _h / 2),
                  fill: off ? c.annealedInk : c.key,
                  groove: off
                      ? c.annealed
                      : c.isDay
                      ? c.inkSoft.withValues(alpha: 0.7)
                      : c.rule,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RangePainter extends CustomPainter {
  _RangePainter({
    required this.slot,
    required this.a,
    required this.b,
    required this.fill,
    required this.groove,
  });

  final Rect slot;
  final Offset a;
  final Offset b;
  final Color fill;
  final Color groove;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(slot.height / 2);
    final lo = math.min(a.dx, b.dx);
    final hi = math.max(a.dx, b.dx);
    canvas
      ..drawRRect(RRect.fromRectAndRadius(slot, r), Paint()..color = groove)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(lo, slot.top + 0.5, hi, slot.bottom - 0.5),
          r,
        ),
        Paint()..color = fill,
      )
      ..drawCircle(a, 10, Paint()..color = fill)
      ..drawCircle(b, 10, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_RangePainter old) =>
      old.slot != slot ||
      old.a != a ||
      old.b != b ||
      old.fill != fill ||
      old.groove != groove;
}
