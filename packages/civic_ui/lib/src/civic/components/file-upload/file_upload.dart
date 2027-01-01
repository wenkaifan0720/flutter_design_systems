import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/corners.dart';
import '../../parts/field_frame.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/paint.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../link/link.dart';

/// A field for a file that is sent with a form: a button to choose it, and its
/// name.
///
/// Open the platform's file dialog in [onChoose] and set [fileName]. For files
/// that are dropped, set [dragging] yourself.
///
/// ```dart
/// CivicFileUpload(
///   labelText: 'Upload proof of address',
///   helperText: 'A council tax bill or a tenancy agreement, as a PDF or a photo.',
///   chooseLabel: 'Choose file',
///   emptyLabel: 'No file chosen',
///   removeLabel: 'Remove',
///   fileName: proof?.name,
///   onChoose: pickProof,
///   onRemoved: () => setState(() => proof = null),
/// )
/// ```
class CivicFileUpload extends StatelessWidget {
  /// A field for a file.
  const CivicFileUpload({
    super.key,
    required this.chooseLabel,
    required this.emptyLabel,
    required this.onChoose,
    this.removeLabel,
    this.onRemoved,
    this.fileName,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.isError = false,
    this.dragging = false,
    this.focusNode,
    this.style,
  });

  /// The label of the button, such as "Choose file".
  final String chooseLabel;

  /// The text while there is no file, such as "No file chosen".
  final String emptyLabel;

  /// Called to choose a file; null disables it.
  final VoidCallback? onChoose;

  /// The label of the link that removes the file. Without it there is no link.
  final String? removeLabel;

  /// Called to remove the file; null shows no link.
  final VoidCallback? onRemoved;

  /// The name of the chosen file; null for none.
  final String? fileName;

  /// The label.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// A widget as the label, instead of [labelText].
  final Widget? label;

  /// A widget as the help text, instead of [helperText].
  final Widget? helper;

  /// A widget as the error text, instead of [errorText]. When it isn't a
  /// [Text], set [errorText] too, for a screen reader.
  final Widget? error;

  /// Whether it has a red border without an error text of its own.
  final bool isError;

  /// Whether a file is dragged over it. It then has an outline.
  final bool dragging;

  /// The focus node of the button; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [CivicThemeData.fileUploadStyle]. The button isn't
  /// changed.
  ///
  /// Doesn't use `fill`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `shadows`. Also uses `iconColor`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final wrong =
        errorText != null ||
        error != null ||
        isError ||
        RawInputDecorator.isErrorOf(context);
    final so = RawStyleOf(
      [style, t.fileUploadStyle],
      {
        if (wrong) WidgetState.error,
        if (onChoose == null) WidgetState.disabled,
      },
    );
    final name = fileName;
    final remove = onRemoved;
    final said = civicFieldText(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: label,
      helper: helper,
      error: error,
    );
    // The row's pointer and press are its button's: the row is the one
    // button, so its button answers wherever on the row the pointer is.
    return _RowStates(
      builder: (context, held) => RawInputDecorator(
        labelText: said.label,
        helperText: said.helper,
        errorText: said.error,
        isError: error != null,
        builder: (context, parts) {
          // The error's frame round the control: an app's side, else red.
          final stateSide = civicSignalSide(t, so);
          final frame =
              stateSide ??
              BorderSide(
                color: so.sideColor ?? so.side?.color ?? t.danger,
                width: so.side?.width ?? CivicMetrics.edge * 2,
              );
          // The same widgets stand in error and out of it, so the button
          // keeps its focus as an error comes and goes.
          final framed = wrong || stateSide != null;
          final control = DecoratedBox(
            decoration: !framed
                ? const BoxDecoration()
                : civicGivesOutline(so)
                ? ShapeDecoration(
                    shape: civicShape(t, so, RawCorner.none, side: frame),
                  )
                : BoxDecoration(border: Border.fromBorderSide(frame)),
            child: Padding(
              padding: !framed
                  ? EdgeInsets.zero
                  : so.padding(Directionality.of(context)) ??
                        const EdgeInsets.all(CivicSpacing.s12),
              child: parts.control,
            ),
          );
          final choose = onChoose;
          // A dragged file's outline, a step out from the row.
          final target = CustomPaint(
            foregroundPainter: dragging && choose != null
                ? _DragOutline(t.action)
                : null,
            child: control,
          );
          return CivicFieldFrame(
            parts: civicFieldSlots(
              context,
              parts,
              label: label,
              helper: helper,
              error: error,
            ),
            // A press anywhere on the row chooses a file, as a browser's file
            // input takes one on its words too: the row is the one button a
            // screen reader hears. The remove link keeps its own press.
            control: choose == null
                ? target
                : MouseRegion(
                    cursor: SystemMouseCursors.click,
                    // A finger's hover (the web sends one as it lifts) is no
                    // pointer resting there: no exit ever follows it.
                    onEnter: (event) => _hover(held, event),
                    onHover: (event) => _hover(held, event),
                    onExit: (_) => held.update(WidgetState.hovered, false),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      onTapDown: (_) => held.update(WidgetState.pressed, true),
                      onTapUp: (_) => held.update(WidgetState.pressed, false),
                      onTapCancel: () =>
                          held.update(WidgetState.pressed, false),
                      onTap: choose,
                      child: target,
                    ),
                  ),
          );
        },
        child: Wrap(
          spacing: CivicSpacing.s16,
          runSpacing: CivicSpacing.s12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CivicButton.secondary(
              onPressed: onChoose,
              focusNode: focusNode,
              statesController: held,
              expand: false,
              icon: const CivicGlyph(RawGlyph.upload),
              child: Text(chooseLabel),
            ),
            if (name == null)
              Text(
                emptyLabel,
                style: text.body
                    .copyWith(color: so.foregroundColor ?? t.textSecondary)
                    .merge(so.textStyle),
              )
            else
              Wrap(
                spacing: CivicSpacing.s12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: CivicSpacing.s8,
                    children: [
                      Icon(
                        LucideIcons.fileCheck,
                        size: so.iconSize ?? 22,
                        color: so.iconColor ?? t.success,
                        applyTextScaling: true,
                      ),
                      Flexible(
                        child: Text(
                          name,
                          style: text.label
                              .copyWith(color: so.foregroundColor)
                              .merge(so.textStyle),
                        ),
                      ),
                    ],
                  ),
                  if (remove != null && removeLabel != null)
                    CivicLink(
                      onPressed: remove,
                      semanticLabel: '$removeLabel $name',
                      child: Text(removeLabel!),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('fileName', fileName, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onChoose', onChoose))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRemoved', onRemoved))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

// The choose button's states, kept for its row.
void _hover(WidgetStatesController held, PointerEvent event) {
  if (event.kind != PointerDeviceKind.touch) {
    held.update(WidgetState.hovered, true);
  }
}

class _RowStates extends StatefulWidget {
  const _RowStates({required this.builder});

  final Widget Function(BuildContext context, WidgetStatesController held)
  builder;

  @override
  State<_RowStates> createState() => _RowStatesState();
}

class _RowStatesState extends State<_RowStates> {
  final _held = WidgetStatesController();

  @override
  void dispose() {
    _held.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _held);
}

/// The outline while a file is dragged over it.
class _DragOutline extends CustomPainter {
  const _DragOutline(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const width = CivicMetrics.edge * 2;
    canvas.drawRect(
      (Offset.zero & size).inflate(CivicSpacing.s8 - width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_DragOutline oldDelegate) => oldDelegate.color != color;
}
