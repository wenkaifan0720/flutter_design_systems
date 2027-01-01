import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../glyphs.dart';
import '../theme.dart';
import '../helpers/image_failed.dart';
import '../helpers/kit_paint.dart';
import 'button.dart';
import 'icon_button.dart';
import 'pages.dart';
import 'feedback.dart';
import 'heatmap.dart' show MinimalRulerPicker;
import 'screen.dart';
import 'segmented.dart';
import 'sheet.dart';
import 'top_bar.dart';

/// Opens [image] for people to choose the area that your app uses, such as a
/// portrait for their account. Returns the area, or null when they cancel.
///
/// It is a page on a phone and a dialog in a wider window. [shapes] are the
/// shapes that the area can have: one, or up to four to choose from. Without them
/// it has any shape. Pass the area that was chosen last time as [value].
///
/// Show the area with a [RawCroppedImage], or cut the image with
/// [RawImageCrop.toImage].
///
/// ```dart
/// final crop = await showMinimalImageCropper(context, image: photo, shapes: const [RawImageCropShape.circle()]);
/// ```
Future<RawImageCrop?> showMinimalImageCropper(
  BuildContext context, {
  required ImageProvider image,
  RawImageCrop? value,
  List<RawImageCropShape> shapes = const [RawImageCropShape.free()],
}) {
  final screen = MediaQuery.sizeOf(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget page({required bool isDialog}) => themes.wrap(
    _CropPage(image: image, value: value, shapes: shapes, isDialog: isDialog),
  );
  return navigator.push(
    screen.shortestSide < MinimalLayout.compact
        ? MinimalPageRoute<RawImageCrop>(
            fullscreenDialog: true,
            builder: (_) => page(isDialog: false),
          )
        : MinimalBottomSheet.pageRoute<RawImageCrop>(
            context: context,
            builder: (_) => page(isDialog: true),
          ),
  );
}

// The page or the dialog of showMinimalImageCropper.
class _CropPage extends StatefulWidget {
  const _CropPage({
    required this.image,
    required this.value,
    required this.shapes,
    required this.isDialog,
  });

  final ImageProvider image;
  final RawImageCrop? value;
  final List<RawImageCropShape> shapes;
  final bool isDialog;

  @override
  State<_CropPage> createState() => _CropPageState();
}

class _CropPageState extends State<_CropPage> {
  late RawImageCrop? _crop = widget.value;

  @override
  Widget build(BuildContext context) => _cropper(
    image: widget.image,
    value: _crop,
    onChanged: (crop) => setState(() => _crop = crop),
    shapes: widget.shapes,
    autofocus: true,
    layoutBuilder: (context, details, image) {
      final words = RawWidgetsLocalizations.of(context);
      final body = _Layout(details: details, image: image);
      return MinimalScaffold(
        topBar: MinimalAppBar(
          title: words.cropImageLabel,
          // A back arrow is for a page that slides in from the side.
          leading: widget.isDialog
              ? null
              : MinimalIconButton(
                  const MinimalGlyph(RawGlyph.close),
                  semanticLabel: words.closeButtonTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                ),
        ),
        scroll: false,
        padding: EdgeInsets.zero,
        footer: MinimalSheetFooter(
          accessory: _ResetButton(details: details),
          leading: MinimalSheetAction.cancel(Text(words.cancelButtonLabel)),
          trailing: MinimalSheetAction(
            Text(words.doneButtonLabel),
            isDefaultAction: true,
            onPressed: details.frame.isEmpty || _crop == null
                ? null
                : () => Navigator.of(context).pop(_crop),
          ),
        ),
        body: widget.isDialog
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MinimalChromeMetrics.sheetPad,
                ),
                child: SizedBox(
                  height: math.min(560, MediaQuery.sizeOf(context).height * .6),
                  child: body,
                ),
              )
            : body,
      );
    },
  );
}

/// Lets people choose the area of an image that your app uses, in a page of your
/// own. [showMinimalImageCropper] opens one for you.
///
/// People move the image under the frame and zoom with two fingers, the wheel or a
/// double tap. Below it are a ruler to straighten it and buttons to turn and to
/// mirror it. With a ratio they can also drag the corners of the frame, and its
/// sides where any shape will do.
///
/// It fills its space. Where the height has no limit, as in a page that scrolls, the
/// image gets three quarters of the width.
///
/// ```dart
/// MinimalImageCropper(image: photo, value: crop, onChanged: (value) => setState(() => crop = value), shapes: const [RawImageCropShape.ratio(16, 9), RawImageCropShape.square()])
/// ```
class MinimalImageCropper extends StatelessWidget {
  /// A cropper for [image].
  const MinimalImageCropper({
    super.key,
    required this.image,
    required this.value,
    required this.onChanged,
    this.shapes = const [RawImageCropShape.free()],
    this.semanticLabel,
  }) : assert(shapes.length > 0 && shapes.length <= 4);

  /// The image.
  final ImageProvider image;

  /// The area that is chosen. Null is the largest part of the first shape, in the
  /// middle.
  final RawImageCrop? value;

  /// Called with the new part, also while the image moves, and once as it has
  /// loaded when [value] is null. Null disables it.
  final ValueChanged<RawImageCrop>? onChanged;

  /// The shapes that the area can have: one, or up to four to choose from.
  final List<RawImageCropShape> shapes;

  /// The name for a screen reader; "Crop image" when null, in the app's language.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => _cropper(
    image: image,
    value: value,
    onChanged: onChanged,
    shapes: shapes,
    semanticLabel: semanticLabel,
    layoutBuilder: (context, details, image) =>
        _Layout(details: details, image: image, hasReset: true),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ImageProvider>('image', image))
      ..add(
        DiagnosticsProperty<RawImageCrop>('value', value, defaultValue: null),
      )
      ..add(ObjectFlagProperty<Function>.has('onChanged', onChanged))
      ..add(IterableProperty<RawImageCropShape>('shapes', shapes))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// ui_core's cropper as Minimal draws it, in a layout of its own.
Widget _cropper({
  required ImageProvider image,
  required RawImageCrop? value,
  required ValueChanged<RawImageCrop>? onChanged,
  required List<RawImageCropShape> shapes,
  String? semanticLabel,
  bool autofocus = false,
  required RawImageCropLayoutBuilder layoutBuilder,
}) => RawImageCropper(
  image: image,
  value: value,
  onChanged: onChanged,
  shapes: shapes,
  semanticLabel: semanticLabel,
  autofocus: autofocus,
  padding: const EdgeInsets.all(MinimalSpacing.s24),
  loadingBuilder: (context, progress) =>
      MinimalCircularProgressIndicator(value: progress, size: 24),
  errorBuilder: (context, retry) => MinimalImageFailed(retry: retry),
  frameBuilder: (context, details) => CustomPaint(
    painter: _FramePainter(
      details,
      context.minimalTheme,
      minimalBackgroundColor(context),
    ),
    size: Size.infinite,
  ),
  layoutBuilder: layoutBuilder,
);

// The image with its controls below, or beside it on a phone on its side.
class _Layout extends StatelessWidget {
  const _Layout({
    required this.details,
    required this.image,
    this.hasReset = false,
  });

  final RawImageCropDetails details;
  final Widget image;
  final bool hasReset;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, space) {
      final controls = _Controls(details: details, hasReset: hasReset);
      if (space.maxHeight < 360 && space.maxWidth >= 560) {
        return Row(
          children: [
            Expanded(child: image),
            SizedBox(
              width: 280,
              child: Center(child: SingleChildScrollView(child: controls)),
            ),
          ],
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          space.hasBoundedHeight
              ? Expanded(child: image)
              : SizedBox(height: space.maxWidth * .75, child: image),
          controls,
        ],
      );
    },
  );
}

// The shapes, and a ruler between the buttons to turn and to mirror.
class _Controls extends StatelessWidget {
  const _Controls({required this.details, required this.hasReset});

  final RawImageCropDetails details;
  final bool hasReset;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final shapes = details.shapes;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MinimalChromeMetrics.gutter,
            vertical: MinimalSpacing.s12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: MinimalSpacing.s12,
            children: [
              if (shapes.length > 1)
                MinimalSegmentedButton<RawImageCropShape>(
                  expand: false,
                  segments: [
                    for (final shape in shapes)
                      MinimalButtonSegment(shape, Text(shape.labelOf(words))),
                  ],
                  value: details.shape,
                  onChanged: details.onShapeChanged,
                ),
              // A turn to the left is one in every language.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    MinimalIconButton(
                      const MinimalGlyph(MinimalGlyphs.turnLeft),
                      semanticLabel: words.turnLeftTooltip,
                      onPressed: details.turnLeft,
                    ),
                    Expanded(
                      child: MinimalRulerPicker(
                        value: details.angle,
                        onChanged: details.onAngleChanged,
                        min: -45,
                        max: 45,
                        step: .5,
                        valueFormat: const RawChartValueFormat(suffix: '°'),
                        semanticLabel: words.straightenLabel,
                      ),
                    ),
                    MinimalIconButton(
                      const MinimalGlyph(MinimalGlyphs.mirror),
                      semanticLabel: words.mirrorTooltip,
                      onPressed: details.mirror,
                    ),
                  ],
                ),
              ),
              if (hasReset) _ResetButton(details: details),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResetButton extends StatelessWidget {
  const _ResetButton({required this.details});

  final RawImageCropDetails details;

  @override
  Widget build(BuildContext context) => MinimalButton(
    variant: MinimalButtonVariant.ghost,
    onPressed: details.reset,
    child: Text(RawWidgetsLocalizations.of(context).resetButtonLabel),
  );
}

// The background's colour over what is cut away, the frame, its handles, and lines
// while something moves.
class _FramePainter extends CustomPainter {
  _FramePainter(this.details, this.theme, this.background);

  final RawImageCropDetails details;
  final MinimalThemeData theme;
  final Color background;

  static const double _corner = 20, _bar = 24, _stroke = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = details.frame;
    if (frame.isEmpty) return;
    final isCircle = details.shape.isCircle;
    final part = Path();
    isCircle ? part.addOval(frame) : part.addRect(frame);
    final moves = details.isMoving || details.isTurning;
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addPath(part, Offset.zero),
      Paint()..color = background.withValues(alpha: moves ? .6 : .8),
    );
    if (moves) _paintLines(canvas, frame, details.isTurning ? 9 : 3, part);
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..color = details.isFocused ? theme.ring : theme.foreground
      ..strokeWidth = details.isFocused ? theme.focusWidth : 1;
    final edge = frame.inflate(ink.strokeWidth / 2);
    isCircle ? canvas.drawOval(edge, ink) : canvas.drawRect(edge, ink);
    for (final handle in details.handles) {
      _paintHandle(canvas, frame, handle);
    }
  }

  void _paintLines(Canvas canvas, Rect frame, int parts, Path part) {
    final path = Path();
    for (var i = 1; i < parts; i++) {
      final x = frame.left + frame.width * i / parts;
      final y = frame.top + frame.height * i / parts;
      path
        ..moveTo(x, frame.top)
        ..lineTo(x, frame.bottom)
        ..moveTo(frame.left, y)
        ..lineTo(frame.right, y);
    }
    // Light with a dark edge, to be seen on any photo.
    final line = Paint()..style = PaintingStyle.stroke;
    canvas
      ..save()
      ..clipPath(part)
      ..drawPath(
        path,
        line
          ..color = const Color(0x40000000)
          ..strokeWidth = 2,
      )
      ..drawPath(
        path,
        line
          ..color = const Color(0xB3FFFFFF)
          ..strokeWidth = 1,
      )
      ..restore();
  }

  void _paintHandle(Canvas canvas, Rect frame, Alignment handle) {
    final isActive = handle == details.activeHandle;
    final stroke = isActive ? _stroke + 2 : _stroke;
    final edge = frame.inflate(stroke / 2);
    final at = handle.withinRect(edge);
    final path = Path();
    if (handle.x != 0 && handle.y != 0) {
      final length = math.min(_corner, frame.shortestSide / 3);
      path
        ..moveTo(at.dx - handle.x * length, at.dy)
        ..lineTo(at.dx, at.dy)
        ..lineTo(at.dx, at.dy - handle.y * length);
    } else {
      final length = handle.x == 0
          ? Offset(math.min(_bar, frame.width / 3) / 2, 0)
          : Offset(0, math.min(_bar, frame.height / 3) / 2);
      path
        ..moveTo(at.dx - length.dx, at.dy - length.dy)
        ..lineTo(at.dx + length.dx, at.dy + length.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = isActive ? theme.ring : theme.foreground,
    );
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.theme != theme ||
      old.background != background ||
      old.details != details;
}
