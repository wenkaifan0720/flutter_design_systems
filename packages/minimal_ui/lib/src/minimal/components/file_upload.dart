/// A place to drop or pick files, and the files on their way up.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../helpers/field.dart' show MinimalFieldErrorScope;
import '../helpers/styled.dart';
import '../component_themes.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../glyphs.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'button.dart';
import 'form_field.dart';
import 'icon_button.dart';
import 'pressable.dart';
import 'progress.dart';

/// One file in a [MinimalFileUpload]'s list: its [name], its size in
/// [bytes], and its [progress] (0..1) while it uploads; [error] when it
/// failed.
@immutable
class MinimalUploadFile {
  /// A file the upload lists.
  const MinimalUploadFile({
    required this.name,
    this.bytes,
    this.progress,
    this.error,
  });

  /// Its name.
  final String name;

  /// Its size, printed beside the name.
  final int? bytes;

  /// 0..1 while it uploads; null once it is up (or before it starts).
  final double? progress;

  /// Why it failed, printed in the destructive colour.
  final Widget? error;
}

/// A drop zone for files — an attachment, an import, a profile picture: a
/// dashed frame on the `shapes.medium` step with an upload glyph, [title]
/// and a quiet [hint] (the kinds and the size it takes), and under it the
/// [files] on their way up, each with its size, its progress and a remove
/// button.
///
/// The zone is a control: a tap (or Enter) calls [onBrowse], where the app
/// opens its file picker. [link] names the text in [title] that say so
/// (`browse`): they print as a [MinimalLink]'s do, in the accent's colour with
/// a thin underline, while the whole zone stays the one control. Dropping
/// is the app's: it wires its platform's drop target and passes [dragOver]
/// while a drag hovers, and only then the zone's dash and glyph turn to the
/// full text colour, no tint — the zone saying it will take the drop. A hovering
/// pointer alone changes nothing.
///
/// ```dart
/// MinimalFileUpload(title: 'Drop a CSV here, or browse', link: 'browse', hint: 'Up to 10 MB', onBrowse: pick, files: uploads, onRemove: remove)
/// ```
class MinimalFileUpload extends StatelessWidget {
  /// A drop target titled [title].
  const MinimalFileUpload({
    super.key,
    required this.title,
    this.link,
    this.hint,
    this.onBrowse,
    this.dragOver = false,
    this.files = const [],
    this.onRemove,
    this.style,
    this.errorText,
    this.invalid = false,
  });

  /// What to drop or choose.
  final String title;

  /// The text in [title] that open the picker (`browse`), marked as a
  /// link's while [onBrowse] is set; null, or words [title] does not hold,
  /// mark nothing.
  final String? link;

  /// A line under the title: the types and the size allowed.
  final String? hint;

  /// Opens the app's file picker; null disables the zone.
  final VoidCallback? onBrowse;

  /// A drag carrying files hovers over the zone.
  final bool dragOver;

  /// The files chosen so far, listed under it.
  final List<MinimalUploadFile> files;

  /// Removes a file from the list; null shows no remove buttons.
  final ValueChanged<MinimalUploadFile>? onRemove;

  /// The zone's style, over `components.fileUpload`, for its state
  /// (`dragged` while [dragOver], `disabled` without [onBrowse]): `side`
  /// (or `edge`) its dash's colour and width, `fill` its background, `shape`,
  /// `borderRadius` and `corners` its outline, `shadows` and `depth` a
  /// lift, `padding` its space, `minimumSize`, `maximumSize` and
  /// `fixedSize` its size, `foreground` and `textStyle` the title's colour and
  /// type (the hint keeps the quiet text colour), `iconColor` and `iconSize` the
  /// upload glyph, and `overlay` and `tapTargetSize` its press. The file
  /// rows under it keep the look's list rows.
  final MinimalStyle? style;

  /// What is wrong, under the zone in the destructive colour, as a
  /// [MinimalFormField] prints it; the zone's dash and focus ring turn destructive and it is
  /// heard as invalid. Inside a [MinimalFormField], leave it null and give
  /// the field the error.
  final String? errorText;

  /// Whether the value is wrong with no message of its own (shadcn/ui's
  /// `aria-invalid`): the zone's dash and focus ring in the destructive colour, heard
  /// as invalid.
  final bool invalid;

  /// [title], its [link] words in a link's colour and underline (as
  /// [MinimalLink] draws them) while the zone can browse. Words only: the
  /// zone takes the tap.
  TextSpan _title(MinimalThemeData t) {
    final link = this.link;
    if (link == null || link.isEmpty || onBrowse == null) {
      return TextSpan(text: title);
    }
    final at = title.lastIndexOf(link);
    if (at < 0) return TextSpan(text: title);
    return TextSpan(
      children: [
        TextSpan(text: title.substring(0, at)),
        TextSpan(
          text: link,
          style: TextStyle(
            color: t.primaryText,
            decoration: TextDecoration.underline,
            decorationColor: t.primaryText.withValues(alpha: 0.5),
            decorationThickness: 1,
          ),
        ),
        TextSpan(text: title.substring(at + link.length)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final wrong =
        invalid || errorText != null || MinimalFieldErrorScope.of(context);
    final so = RawStyleOf(
      [style, t.components.fileUpload],
      {
        if (onBrowse == null) WidgetState.disabled,
        if (dragOver) WidgetState.dragged,
        if (wrong) WidgetState.error,
      },
    );
    final shape = so.outlineOr(t, RawCorner.medium, t.shapes.medium);
    final dash = so.side;
    final lift = so.lift(t, null);
    final box = so.boxConstraints();
    final hint = this.hint;
    Widget face = CustomPaint(
      painter: _DashPainter(
        shape: shape,
        // A drag over it says where the files go, in error or not.
        color:
            dash?.color ??
            so.sideColor ??
            (dragOver
                ? t.foreground
                : wrong
                ? t.destructive
                : t.input),
        fill: so.backgroundColor ?? t.card,
        width: dash?.width ?? t.borderWidth,
        textDirection: Directionality.of(context),
      ),
      child: Padding(
        padding:
            so.paddingIn(context) ??
            const EdgeInsets.symmetric(
              horizontal: MinimalSpacing.s20,
              vertical: MinimalSpacing.s24,
            ),
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MinimalGlyph(
                RawGlyph.upload,
                size: so.iconSize ?? MinimalIconSize.i24,
                color:
                    so.iconColor ??
                    (dragOver ? t.foreground : t.mutedForeground),
              ),
              const SizedBox.square(dimension: MinimalSpacing.s12),
              Text.rich(
                _title(t),
                textAlign: TextAlign.center,
                style: so.text(
                  t.body.medium,
                  so.foregroundColor ?? t.foreground,
                ),
              ),
              if (hint != null) ...[
                const SizedBox.square(dimension: MinimalSpacing.s4),
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: t.bodySmall.c(t.mutedForeground),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (lift != null) {
      face = DecoratedBox(
        decoration: minimalFrame(shape, shadows: lift),
        child: face,
      );
    }
    if (box != const BoxConstraints()) {
      face = ConstrainedBox(constraints: box, child: face);
    }
    final zone = MinimalPressable(
      onPressed: onBrowse,
      enabled: onBrowse != null,
      shape: shape,
      style: so.press,
      semanticLabel: hint == null ? title : '$title. $hint',
      invalid: wrong,
      child: face,
    );
    final message = errorText;
    // The message under the zone, as a form field prints it, above the
    // files.
    final told = message == null
        ? zone
        : MinimalFormField(
            errorText: message,
            enabled: onBrowse != null,
            child: zone,
          );
    if (files.isEmpty) return told;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        told,
        const SizedBox.square(dimension: MinimalSpacing.s8),
        for (final file in files) _FileRow(file: file, onRemove: onRemove),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(StringProperty('link', link, defaultValue: null))
      ..add(StringProperty('hint', hint, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onBrowse', onBrowse))
      ..add(FlagProperty('dragOver', value: dragOver, ifTrue: 'dragOver'))
      ..add(IterableProperty<MinimalUploadFile>('files', files))
      ..add(
        ObjectFlagProperty<ValueChanged<MinimalUploadFile>>.has(
          'onRemove',
          onRemove,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'));
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({required this.file, required this.onRemove});

  final MinimalUploadFile file;
  final ValueChanged<MinimalUploadFile>? onRemove;

  // A file's size: 512 B, 820 KB, 2.4 MB; in another language in its units,
  // digits and decimal sign (2,4 MB, 2,4 Mo).
  static String _sizeIn(BuildContext context, int bytes) =>
      (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
      ? size(bytes)
      : RawWidgetsLocalizations.of(context).formatFileSize(bytes, binary: true);

  static String size(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final progress = file.progress;
    final error = file.error;
    final bytes = file.bytes;
    final remove = onRemove;
    return Container(
      constraints: BoxConstraints(minHeight: t.rowHeight),
      decoration: BoxDecoration(border: Border(bottom: t.rule)),
      padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s8),
      // The glyph, the name, the size and the remove button share the first
      // line, centred on it; the progress or the error runs under the name
      // alone, ending where the remove button starts.
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              MinimalIcon(
                error == null ? LucideIcons.file : LucideIcons.fileX,
                size: MinimalIconSize.i16,
                color: error == null ? t.mutedForeground : t.destructiveText,
              ),
              const SizedBox.square(dimension: MinimalChromeMetrics.rowIconGap),
              Expanded(
                child: Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.body.c(t.foreground),
                ),
              ),
              if (bytes != null) ...[
                const SizedBox.square(dimension: MinimalSpacing.s8),
                Text(
                  _sizeIn(context, bytes),
                  style: t.mono.c(t.mutedForeground),
                ),
              ],
              if (remove != null) ...[
                const SizedBox.square(dimension: MinimalSpacing.s8),
                MinimalIconButton(
                  const MinimalGlyph(RawGlyph.close),
                  size: MinimalButtonSize.small,
                  variant: MinimalIconButtonVariant.ghost,
                  semanticLabel: MinimalLocalizations.of(context)
                      .removeFile(file.name),
                  onPressed: () => remove(file),
                ),
              ],
            ],
          ),
          if (error != null || progress != null)
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: MinimalIconSize.i16 + MinimalChromeMetrics.rowIconGap,
                // The remove button's square and the gap before it; the
                // button's square already leaves air under the name.
                end: remove == null
                    ? 0
                    : MinimalSpacing.s8 +
                          t.density.height(MinimalChromeMetrics.controlSm),
                top: error == null && remove == null ? MinimalSpacing.s4 : 0,
              ),
              child: error != null
                  ? minimalText(error, style: t.bodySmall.c(t.destructiveText))
                  : MinimalLinearProgressIndicator(
                      value: progress,
                      semanticLabel: file.name,
                    ),
            ),
        ],
      ),
    );
  }
}

/// The zone's frame: [fill] inside [shape] and its outline dashed, so the
/// zone reads as a place to put something rather than a card.
class _DashPainter extends CustomPainter {
  const _DashPainter({
    required this.shape,
    required this.color,
    required this.fill,
    required this.width,
    required this.textDirection,
  });

  final OutlinedBorder shape;
  final Color color;
  final Color fill;
  final double width;
  final TextDirection textDirection;

  static const double _dash = 5;
  static const double _gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawPath(
      shape.getOuterPath(rect, textDirection: textDirection),
      Paint()..color = fill,
    );
    // The dash runs on its own centre line, concentric with the edge.
    final outline = MinimalShapes.inset(
      shape,
      width / 2,
    ).getOuterPath(rect.deflate(width / 2), textDirection: textDirection);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    // A rim of 0 draws no dashes.
    if (width <= 0) return;
    for (final metric in outline.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + _dash), paint);
        d += _dash + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) =>
      old.shape != shape ||
      old.color != color ||
      old.fill != fill ||
      old.width != width ||
      old.textDirection != textDirection;
}
