/// Files attached to an entry (a receipt's photo, a statement), in Ledger's
/// hand: a ruled slip to attach them and a line for each.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../format.dart';
import '../../parts/cap_center.dart';
import '../../parts/corners.dart';
import '../../parts/face.dart';
import '../../parts/pointer_wash.dart';
import '../../localizations.dart';
import '../../theme.dart';
import '../icon-button/icon_button.dart';
import '../pressable/pressable.dart';
import '../../parts/content.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// One attached file: its [name], its [bytes], how far it has gone up
/// ([progress], 0 to 1; null once it is in) and what went wrong ([errorText]).
@immutable
class LedgerFile {
  /// A file named [name] of [bytes].
  const LedgerFile(
    this.name, {
    required this.bytes,
    this.progress,
    this.errorText,
  });

  /// Its name, as shown.
  final String name;

  /// Its size.
  final int bytes;

  /// How far it has gone up, 0 to 1; null once it is in.
  final double? progress;

  /// Why it did not go up; null when nothing went wrong.
  final String? errorText;
}

/// Files attached to an entry: a slip ruled round in the dashed rule, a
/// paperclip and [hintText] on it, that opens the app's picker ([onPick]) when
/// pressed (its rule turns to the text colour under a pointer, the stamp's sink
/// while held, the double rule with focus); then each of [files] on a line
/// of its own, its name in the medium and its size in the mono, a rule
/// filling under it in the text colour as it goes up, its error in the vermilion,
/// and the cross that takes it off ([onRemove]). Its [labelText] in the small
/// capitals over the slip. [onPick] null holds the slip in the tertiary text colour. An app that takes drops sets
/// [dragging] while a file is over the slip, and it reads as under a pointer.
///
/// ```dart
/// LedgerFileUpload(labelText: 'Receipts', note: Text('Up to 10 MB each'), files: const [LedgerFile('Blue Fern.jpg', bytes: 182000)], onPick: () {}, onRemove: (f) {})
/// ```
class LedgerFileUpload extends StatelessWidget {
  /// A slip to attach files, and [files] under it.
  const LedgerFileUpload({
    required this.onPick,
    this.files = const [],
    this.onRemove,
    this.labelText,
    this.hintText,
    this.note,
    this.style,
    this.errorText,
    this.dragging = false,
    super.key,
  });

  /// Opens the picker; null holds the slip.
  final VoidCallback? onPick;

  /// The files attached.
  final List<LedgerFile> files;

  /// Takes a file off; null shows no cross.
  final ValueChanged<LedgerFile>? onRemove;

  /// The small capitals over the slip.
  final String? labelText;

  /// The slip's text.
  /// Null says `LedgerLocalizations.attachHint` ("Attach a photo or a PDF" in English).
  final String? hintText;

  /// The note under the slip's text, in the mono: the app's own limits
  /// ("Up to 10 MB each"); null shows none.
  final Widget? note;

  /// Its look, over `components.fileUpload`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  /// What is wrong with the files as a whole ("Attach a receipt"), under the
  /// slip in the danger ink, as a field writes its error: the slip's dashes
  /// in the danger red, and the slip heard as invalid, the error as its
  /// hint. A file's own trouble is its [LedgerFile.errorText].
  final String? errorText;

  /// Whether a dragged file is over the slip: its paper takes the pointer's
  /// wash and its rule and words turn to the text colour, as under a pointer,
  /// until the file leaves or is let go. A held slip stays as it is.
  final bool dragging;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPick', onPick))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('dragging', value: dragging, ifTrue: 'dragging'))
      ..add(IterableProperty<LedgerFile>('files', files))
      ..add(
        ObjectFlagProperty<ValueChanged<LedgerFile>>.has('onRemove', onRemove),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(ledgerSlotProperty('note', note, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final live = onPick != null;
    final direction = Directionality.of(context);
    final at = LedgerStyleOf([style, t.components.fileUpload], const {});
    final corners = ledgerRadius(t, at, RawCorner.full).resolve(direction);
    // Its own error, or the error of a field round it.
    final wrong = errorText != null || RawInputDecorator.isErrorOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LedgerSpacing.s8,
      children: [
        if (labelText case final l?)
          ExcludeSemantics(
            child: Text(
              upperCaseFor(l, Localizations.maybeLocaleOf(context)),
              style: t.label.colored(t.textSecondary),
            ),
          ),
        LedgerPressable(
          onTap: onPick,
          semanticLabel: labelText == null
              ? hintText
              : '$labelText: ${hintText ?? LedgerLocalizations.of(context).attachHint}',
          borderRadius: corners,
          isError: wrong,
          hint: errorText,
          child: Builder(
            builder: (context) {
              // A dragged file over it reads as a pointer does.
              final hot =
                  LedgerPressStates.isHot(context) || (dragging && live);
              final so = LedgerStyleOf(
                [style, t.components.fileUpload],
                {
                  if (!live) WidgetState.disabled,
                  if (hot) WidgetState.hovered,
                  if (wrong) WidgetState.error,
                },
              );
              // A dragged file washes the paper as a pointer does; under a
              // pointer the pressable lays that wash itself.
              return LedgerPointerWash(
                states: {
                  if (dragging && live && !LedgerPressStates.isHot(context))
                    WidgetState.hovered,
                },
                borderRadius: corners,
                child: LedgerSurface(
                  style: LedgerSurfaceStyle(
                    foregroundColor:
                        so.foregroundColor ??
                        (!live
                            ? t.textTertiary
                            : hot
                            ? t.textPrimary
                            : t.textSecondary),
                    rule:
                        so.side?.color ??
                        so.sideColor ??
                        (!live
                            ? t.border
                            : wrong
                            ? t.danger
                            : hot
                            ? t.textPrimary
                            : t.borderStrong),
                  ),
                  builder: (context, s, _) => Container(
                    constraints: so.sized(const BoxConstraints()),
                    decoration: BoxDecoration(
                      color: so.backgroundColor,
                      borderRadius: corners,
                      boxShadow: so.lift(null),
                    ),
                    child: CustomPaint(
                      painter: _Dashed(
                        color: s.rule!,
                        radius: corners.topLeft.x,
                      ),
                      child: Padding(
                        padding:
                            so.padding(direction) ??
                            const EdgeInsets.symmetric(
                              horizontal: LedgerSpacing.s16,
                              vertical: LedgerSpacing.s20,
                            ),
                        child: Row(
                          spacing: LedgerSpacing.s12,
                          children: [
                            Icon(
                              LucideIcons.paperclip,
                              size: so.iconSize ?? _glyph,
                              color: s.foregroundColor,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: LedgerSpacing.s2,
                                children: [
                                  // Alone on its line, its capitals stand on the
                                  // clip's middle, level with the clip.
                                  if (note == null)
                                    ledgerCapCenter(
                                      t.rowTitle,
                                      Text(
                                        hintText ??
                                            LedgerLocalizations.of(context)
                                                .attachHint,
                                        style: so.textStyleIn(
                                          t.rowTitle,
                                          s.foregroundColor,
                                        ),
                                      ),
                                    )
                                  else
                                    Text(
                                      hintText ??
                                          LedgerLocalizations.of(context)
                                              .attachHint,
                                      style: so.textStyleIn(
                                        t.rowTitle,
                                        s.foregroundColor,
                                      ),
                                    ),
                                  if (note case final n?)
                                    ledgerText(
                                      n,
                                      upper: true,
                                      style: t.meta.colored(t.textTertiary),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (errorText case final e?)
          // The slip says it as its hint.
          ExcludeSemantics(
            child: Text(
              e,
              style: t.bodySmall.sized(12).line(16).colored(t.over),
            ),
          ),
        for (final f in files) _FileLine(file: f, onRemove: onRemove),
      ],
    );
  }

  static const double _glyph = 20;
}

/// A file's line: its name and size, the rule filling as it goes up, its
/// cross.
class _FileLine extends StatelessWidget {
  const _FileLine({required this.file, required this.onRemove});

  final LedgerFile file;
  final ValueChanged<LedgerFile>? onRemove;

  // A file's size: 820 KB, 2.4 MB; in another language in its units, digits
  // and decimal sign (2,4 MB, 2,4 Mo).
  static String _size(BuildContext context, int bytes) =>
      (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') != 'en'
      ? RawWidgetsLocalizations.of(context).formatFileSize(bytes)
      : bytes >= 1000000
      ? '${(bytes / 1000000).toStringAsFixed(1)} MB'
      : '${(bytes / 1000).round()} KB';

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final p = file.progress;
    final wrong = file.errorText != null;
    final state = wrong
        ? file.errorText!
        : p == null
        ? _size(context, file.bytes)
        : '${(p * 100).round()}% · ${_size(context, file.bytes)}';
    return Semantics(
      container: true,
      label: '${file.name}, $state',
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.hairline)),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: LedgerSpacing.s4),
              child: Row(
                spacing: LedgerSpacing.s12,
                children: [
                  ExcludeSemantics(
                    // A file's own mark is the file's; only the wrong one is
                    // a state an app's glyphs may draw.
                    child: wrong
                        ? LedgerRoleGlyph(
                            RawGlyph.error,
                            LucideIcons.circleAlert,
                            size: _glyph,
                            color: t.danger,
                          )
                        : Icon(
                            LucideIcons.fileText,
                            size: _glyph,
                            color: t.textSecondary,
                          ),
                  ),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            LedgerFormat.unbroken(file.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.rowTitle.colored(t.textPrimary),
                          ),
                          Text(
                            upperCaseFor(
                              state,
                              Localizations.maybeLocaleOf(context),
                            ),
                            semanticsLabel: state,
                            maxLines: 2,
                            style: t.meta.colored(
                              wrong ? t.danger : t.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (onRemove case final remove?)
                    LedgerIconButton(
                      const LedgerRoleGlyph(RawGlyph.clear, LucideIcons.x),
                      semanticLabel: LedgerLocalizations.of(context)
                          .removeFile(file.name),
                      size: LedgerIconButtonSize.small,
                      tapAlignment: AlignmentDirectional.centerEnd,
                      onPressed: () => remove(file),
                    ),
                ],
              ),
            ),
            // The rule under the line fills in the ink as the file goes up.
            if (p != null && !wrong)
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 0,
                height: 2,
                child: LedgerEase(
                  value: p.clamp(0.0, 1.0),
                  builder: (context, at, _) => FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: at.clamp(0.0, 1.0),
                    child: ColoredBox(color: t.textPrimary),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static const double _glyph = 18;
}

/// The slip's dashed rule: 4 on, 3 off, round its corners.
class _Dashed extends CustomPainter {
  _Dashed({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ).deflate(.5),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += _on + _off) {
        canvas.drawPath(metric.extractPath(d, d + _on), paint);
      }
    }
  }

  static const double _on = 4;
  static const double _off = 3;

  @override
  bool shouldRepaint(_Dashed old) => old.color != color || old.radius != radius;
}
