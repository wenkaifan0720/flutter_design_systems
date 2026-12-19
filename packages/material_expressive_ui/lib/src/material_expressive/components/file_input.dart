/// File input: a drop area that also opens the platform's picker, and the
/// files chosen so far.
///
/// Material 3 has no file input (an Android app opens the system picker
/// from a button); this one is for the web and desktop, drawn from
/// Expressive's surface, buttons, type and scheme roles. The package takes
/// no plugin: the app wires its own drop target and picker, and tells the
/// input when a drag hovers ([ExpressiveFileUpload.dragging]).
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

/// A file chosen in an [ExpressiveFileUpload]: its [name] and an optional
/// [detail] (its size, `2.4 MB`).
@immutable
class ExpressiveChosenFile {
  /// A file named [name].
  const ExpressiveChosenFile(this.name, {this.detail});

  /// The file's name: `receipt.pdf`.
  final String name;

  /// A second line: its size or type; none when null.
  final Widget? detail;
}

/// A file input: a drop area on `surfaceContainerLow` at the large corner
/// step, its edge a solid `outline` hairline as a field's (Material draws
/// no dashed edges: a surface's edge is a line), holding an `upload` glyph in
/// `primary`, [labelText] in `titleSmall`, [helperText] in `bodySmall` and
/// a tonal button that calls [onBrowse] (the app opens its picker). While
/// [dragging] (the app's drop target says a drag hovers) the area fills
/// `primaryContainer` under a solid 2dp `primary` edge; an [errorText]
/// draws the edge solid in `error` and says what is wrong under the area.
/// The chosen [files] list under it, each with a remove button calling
/// [onRemove] with its index. Material 3 has no file input; this is drawn
/// from its surface and buttons, and takes no plugin: the app wires its own
/// drop target and picker.
///
/// ```dart
/// ExpressiveFileUpload(labelText: 'Drop a receipt here', helperText: 'PDF or JPG, up to 10 MB', onBrowse: pickFiles, files: chosen, onRemove: remove)
/// ```
class ExpressiveFileUpload extends StatelessWidget {
  /// A drop area saying [labelText], opening the picker through [onBrowse].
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

  /// Stateful visual overrides before the file upload theme: the area's
  /// background and foreground, side, outline and padding, resolved for
  /// [WidgetState.dragged] while [dragging] and [WidgetState.error] with
  /// an [errorText].
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`, `side`,
  /// `shape`, `corners`, `padding`, `minimumSize`, `textStyle`, `iconSize`,
  /// `borderRadius`, `maximumSize`, `fixedSize`, `elevation` and `shadows`. A
  /// plain `side` or `outline` (the same out of error) keeps the error colour
  /// in error, at the side's width.
  final ExpressiveComponentThemeData? style;

  /// The browse button's focus node; one is made when null.
  final FocusNode? focusNode;

  /// Whether the browse button takes focus when first built.
  final bool autofocus;

  /// What the area asks for: `Drop a receipt here`.
  final String labelText;

  /// What it takes, under the label: `PDF or JPG, up to 10 MB`; none when
  /// null.
  final String? helperText;

  /// Opens the platform's picker; the button is disabled when null.
  final VoidCallback? onBrowse;

  /// The button's text; `Choose files` when null.
  final Widget? browseLabel;

  /// Whether a drag carrying files hovers over the area (the app's drop
  /// target sets it).
  final bool dragging;

  /// What is wrong with the last drop or choice, under the area; none when
  /// null.
  final String? errorText;

  /// The files chosen so far, listed under the area.
  final List<ExpressiveChosenFile> files;

  /// Removes the file at an index of [files]; no remove buttons when null.
  final ValueChanged<int>? onRemove;

  /// What a screen reader calls the area; `File input` when null.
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
        if (bounds == null)
          area
        else
          Center(
            widthFactor: 1,
            heightFactor: 1,
            child: ConstrainedBox(constraints: bounds, child: area),
          ),
        if (errorText case final message?) ExpressiveFieldError(Text(message)),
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

/// A chosen file: a document glyph, its name over its detail, a remove
/// button.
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

/// The area's edge on its own shape.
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
