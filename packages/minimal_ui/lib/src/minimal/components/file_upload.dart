/// A place for files.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../helpers/dash_paint.dart';
import '../helpers/error_under.dart';
import '../helpers/field.dart' show MinimalFieldErrorScope;
import '../helpers/styled.dart';
import '../component_themes.dart';
import '../localizations.dart';
import '../glyphs.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'button.dart';
import 'form_field.dart';
import 'icon_button.dart';
import 'pressable.dart';
import 'progress.dart';

/// A file in the list of a [MinimalFileUpload].
@immutable
class MinimalUploadFile {
  /// A file called [name].
  const MinimalUploadFile({
    required this.name,
    this.bytes,
    this.progress,
    this.error,
  });

  /// Its name.
  final String name;

  /// Its size in bytes; null doesn't show it.
  final int? bytes;

  /// How much is uploaded, from 0 to 1; null shows no progress.
  final double? progress;

  /// What went wrong, shown in red in place of the progress.
  final Widget? error;
}

/// A place to drop files or to press and choose them, with a list of [files]
/// below.
///
/// It doesn't open a file picker and doesn't take a drop by itself. Open the
/// picker in [onBrowse]; for a drop, use a package and set [dragOver].
///
/// ```dart
/// MinimalFileUpload(title: 'Drop a CSV here, or browse', link: 'browse', hint: 'Up to 10 MB', onBrowse: pick, files: uploads, onRemove: remove)
/// ```
class MinimalFileUpload extends StatelessWidget {
  /// A place for files titled [title].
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

  /// The title, which says what to drop or choose.
  final String title;

  /// The text in [title] that looks like a link, such as "browse". The whole
  /// area can be pressed.
  final String? link;

  /// A second line, such as the kinds of files and the largest size.
  final String? hint;

  /// Called when pressed, to open a file picker; null disables it.
  final VoidCallback? onBrowse;

  /// Whether files are being dragged over it, which your app has to find out.
  final bool dragOver;

  /// The files listed below it.
  final List<MinimalUploadFile> files;

  /// Called with a file when its remove button is pressed; null leaves the
  /// buttons out.
  final ValueChanged<MinimalUploadFile>? onRemove;

  /// Its style, over [MinimalComponentThemes.fileUpload]; [WidgetState.dragged]
  /// is while [dragOver] is true. `side` is the dashed line, `foregroundColor`
  /// and `textStyle` are the title's. The list of files doesn't use it.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  /// The error text under it. In a [MinimalFormField], give it to the field
  /// instead.
  final String? errorText;

  /// Whether the files are wrong: the border is red, without an error text.
  final bool invalid;

  /// [title], with [link] in it as a link.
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
      painter: MinimalDashPainter(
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
    // The message stands above the files.
    final told = minimalErrorUnder(
      errorText: errorText,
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

/// Draws [shape] with a dashed line, filled with [fill].
