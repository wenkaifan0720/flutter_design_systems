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

/// A document the reader sends with their answers: the question, then a
/// secondary button that chooses the file ([onChoose]; the app opens the
/// platform's picker) and, once one is chosen, its name with a link to
/// remove it. The file's name is words, so it reads at any size and in
/// either direction. In error the control stands in the error's doubled
/// edge, as a field's box does; the button keeps its own look. The package
/// takes no drops itself: an app that does sets [dragging] while a file is
/// over the row, and an outline in the link colour stands round it.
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
  /// A file to send.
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

  /// The button's words: Choose file.
  final String chooseLabel;

  /// What stands while none is chosen: No file chosen.
  final String emptyLabel;

  /// Opens the picker; null disables it.
  final VoidCallback? onChoose;

  /// The remove link's words.
  final String? removeLabel;

  /// Called by the remove link; null shows none.
  final VoidCallback? onRemoved;

  /// The chosen file's name; null while none is.
  final String? fileName;

  /// The question.
  final String? labelText;

  /// What file is wanted.
  final String? helperText;

  /// What to fix; null while it is fine.
  final String? errorText;

  /// The label as a widget, in place of [labelText]: a [Text] is set as the
  /// label's words are, and a screen reader hears its text.
  final Widget? label;

  /// The help as a widget, in place of [helperText].
  final Widget? helper;

  /// The error as a widget, in place of [errorText]: it puts the field in
  /// error. A screen reader hears a [Text]'s words; for any other widget give
  /// [errorText] too.
  final Widget? error;

  /// Whether it takes the error edge with no words of its own: an upload
  /// under a fieldset's question, which says what is wrong.
  final bool isError;

  /// Whether a dragged file is over the row: a doubled edge in the link
  /// colour stands round it, a step out, taking no room, until the file
  /// leaves or is let go. An upload that is off stays as it is.
  final bool dragging;

  /// The choose button's focus; an error summary's link focuses it.
  final FocusNode? focusNode;

  /// Overrides for this upload's look: [CivicStyle]'s foreground (the text
  /// beside the button: the file's name, or that none is chosen), textStyle
  /// (those words), iconColor (the chosen file's mark) and edge (the error
  /// edge); then [CivicThemeData.fileUploadStyle]. The button takes its own.
  ///
  /// Reads only `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `textStyle` and `iconSize`.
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

/// The outline a dragged file draws round a [CivicFileUpload]'s row: a
/// doubled edge a step out from it, painted over what lies there, so the row
/// keeps its place.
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
