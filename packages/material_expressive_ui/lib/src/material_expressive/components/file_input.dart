/// A place for files.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../elevation.dart';
import '../icons.dart';
import '../spacing.dart';
import '../strings.dart';
import '../theme.dart';
import 'buttons.dart';
import 'icon_buttons.dart';
import 'text_fields.dart';
import '../parts/child_widgets.dart';
import '../parts/part_style.dart';
import '../parts/corners.dart';
import '../parts/style_layers.dart';
import '../component_themes.dart';

import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';

/// A file that was chosen.
@immutable
class ExpressiveChosenFile {
  /// A file with [name].
  const ExpressiveChosenFile(this.name, {this.detail});

  /// The name of the file.
  final String name;

  /// A second line, such as its size; null for none.
  final Widget? detail;
}

/// A place to drop files or to choose them with a button, with a list of
/// [files] below.
///
/// It doesn't open a file picker and doesn't take a drop by itself. Open the
/// picker in [onBrowse]; for a drop, use a package and set [dragging].
///
/// ```dart
/// ExpressiveFileUpload(labelText: 'Drop a receipt here', helperText: 'PDF or JPG, up to 10 MB', onBrowse: pickFiles, files: chosen, onRemove: remove)
/// ```
class ExpressiveFileUpload extends StatelessWidget {
  /// A place for files that says [labelText].
  const ExpressiveFileUpload({
    required this.labelText,
    required this.onBrowse,
    this.helperText,
    this.browseLabel,
    this.dragging = false,
    this.errorText,
    this.files = const <ExpressiveChosenFile>[],
    this.onRemove,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.fileUploadTheme].
  ///
  /// While a file is over it, it is `WidgetState.dragged`. Doesn't use
  /// `overlayColor`, `iconColor`, `alignment`, `motion`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The focus node of the button; null creates one.
  final FocusNode? focusNode;

  /// Whether the button takes the focus when it first appears.
  final bool autofocus;

  /// The label.
  final String labelText;

  /// The help text under it, such as the kinds of files; null for none.
  final String? helperText;

  /// Called when the button is pressed, to open a file picker; null disables
  /// it.
  final VoidCallback? onBrowse;

  /// The label of the button; "Choose files" in the app's language when null.
  final Widget? browseLabel;

  /// Whether a dragged file is over it.
  final bool dragging;

  /// The error text under it; null when there is no error.
  final String? errorText;

  /// The chosen files.
  final List<ExpressiveChosenFile> files;

  /// Called with the index of a file when its button to remove it is pressed;
  /// null shows no such buttons.
  final ValueChanged<int>? onRemove;

  /// The name for a screen reader; "File input" in the app's language when
  /// null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final colors = t.colors;
    final strings = ExpressiveLocalizations.of(context);
    // Its own error, or the error of a field round it.
    final error = errorText != null || RawInputDecorator.isErrorOf(context);
    final states = <WidgetState>{
      if (dragging) WidgetState.dragged,
      if (error) WidgetState.error,
    };
    final own = ExpressivePartStyle(t.fileUploadTheme, style, states);
    final layered = t.fileUploadTheme.layeredUnder(style);
    // A style's outline (shape or radius), else its corners over the large
    // corner.
    final shape = expressiveOutline(t, layered, states, t.shapes.large);
    final side = own.side;
    // A plain side or outline colour (the same out of error) keeps the
    // error colour in error, at the side's width.
    final calm = <WidgetState>{...states}..remove(WidgetState.error);
    final sideColor =
        side != null && error && layered.side!.resolve(calm) == side
        ? null
        : side?.color;
    final outlineColor =
        own.outline != null &&
            error &&
            layered.outline!.resolve(calm) == own.outline
        ? null
        : own.outline;
    final edge =
        sideColor ??
        outlineColor ??
        (error
            ? colors.error
            : dragging
            ? colors.primary
            : colors.outline);
    final edgeWidth =
        side?.width ?? (error || dragging ? ExpressiveSpacing.s2 : 1.0);
    final ink = own.foreground;
    final area = Semantics(
      container: true,
      label: semanticLabel ?? strings.fileInput,
      hint: labelText,
      child: CustomPaint(
        foregroundPainter: _Edge(
          shape: shape,
          color: edge,
          width: edgeWidth,
          textDirection: Directionality.of(context),
        ),
        child: ExpressiveSurface(
          shape: shape,
          color:
              own.background ??
              (dragging ? colors.primaryContainer : colors.surfaceContainerLow),
          contentColor:
              ink ?? (dragging ? colors.onPrimaryContainer : colors.onSurface),
          padding: own.padding ?? const EdgeInsets.all(ExpressiveSpacing.s24),
          // A style's elevation and shadows under the area.
          componentStyle: ExpressiveComponentThemeData(
            elevation: layered.elevation,
            shadows: layered.shadows,
          ),
          states: states,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: ExpressiveSpacing.s8,
            children: <Widget>[
              ExcludeSemantics(
                child: ExpressiveGlyph(
                  RawGlyph.upload,
                  size: own.iconSize ?? ExpressiveSpacing.s32,
                  color:
                      ink ??
                      (dragging ? colors.onPrimaryContainer : colors.primary),
                ),
              ),
              Text(
                labelText,
                textAlign: TextAlign.center,
                style: own.text(
                  t.type.titleSmall,
                  color: dragging
                      ? colors.onPrimaryContainer
                      : colors.onSurface,
                ),
              ),
              if (helperText case final text?)
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: t.type.bodySmall.copyWith(
                    color:
                        ink ??
                        (dragging
                            ? colors.onPrimaryContainer
                            : colors.onSurfaceVariant),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: ExpressiveSpacing.s8),
                child: ExpressiveFilledButton.tonal(
                  // Over the drag's primary container the tonal key's own
                  // container would all but vanish: it takes the primary.
                  style: dragging
                      ? ExpressiveFilledButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                        )
                      : null,
                  icon: const Icon(ExpressiveSymbols.attachFile),
                  focusNode: focusNode,
                  autofocus: autofocus,
                  onPressed: onBrowse,
                  child: browseLabel ?? Text(strings.chooseFiles),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    // A style's least, most and own size bound the drop area.
    final bounds = expressiveSizeConstraints(
      own.minimumSize,
      own.maximumSize,
      own.fixedSize,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        RawErrorBelow(
          errorText: errorText,
          mergeSemantics: false,
          errorBuilder: (context, error) =>
              ExcludeSemantics(child: ExpressiveFieldError(error)),
          child: bounds == null
              ? area
              : Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: ConstrainedBox(constraints: bounds, child: area),
                ),
        ),
        for (var i = 0; i < files.length; i++)
          _FileRow(
            file: files[i],
            onRemove: onRemove == null ? null : () => onRemove!(i),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(StringProperty('labelText', labelText))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onBrowse', onBrowse))
      ..add(
        DiagnosticsProperty<Widget>(
          'browseLabel',
          browseLabel,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('dragging', value: dragging, ifTrue: 'dragging'))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        IterableProperty<ExpressiveChosenFile>(
          'files',
          files,
          defaultValue: const <ExpressiveChosenFile>[],
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<int>?>.has('onRemove', onRemove))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// One chosen file.
class _FileRow extends StatelessWidget {
  const _FileRow({required this.file, required this.onRemove});

  final ExpressiveChosenFile file;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final strings = ExpressiveLocalizations.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ExpressiveSpacing.s56),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: ExpressiveSpacing.s16),
        child: Row(
          spacing: ExpressiveSpacing.s16,
          children: <Widget>[
            ExcludeSemantics(
              child: Icon(
                ExpressiveSymbols.description,
                size: ExpressiveSpacing.s24,
                color: t.colors.onSurfaceVariant,
              ),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    file.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.type.bodyLarge.copyWith(color: t.colors.onSurface),
                  ),
                  if (file.detail case final detail?)
                    expressiveTextChild(
                      detail,
                      maxLines: 1,
                      style: t.type.bodySmall.copyWith(
                        color: t.colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (onRemove case final remove?)
              ExpressiveIconButton(
                const ExpressiveGlyph(RawGlyph.close),
                semanticLabel: strings.removeFile(file.name),
                onPressed: remove,
              ),
          ],
        ),
      ),
    );
  }
}

/// The border of the place.
class _Edge extends CustomPainter {
  const _Edge({
    required this.shape,
    required this.color,
    required this.width,
    required this.textDirection,
  });

  final OutlinedBorder shape;
  final Color color;
  final double width;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(width / 2);
    final path = shape.getOuterPath(rect, textDirection: textDirection);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(_Edge old) =>
      old.shape != shape ||
      old.color != color ||
      old.width != width ||
      old.textDirection != textDirection;
}
