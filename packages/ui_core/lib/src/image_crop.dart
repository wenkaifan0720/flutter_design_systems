/// @docImport 'image_cropper.dart';
/// The area of an image that people chose, as a value, and the image cut to it.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'internal/measured_image.dart';
import 'localizations.dart';

/// The area of an image that people chose in a [RawImageCropper], and how they
/// turned it.
///
/// An app saves it beside the image, and shows the area with a
/// [RawCroppedImage].
///
/// ```dart
/// const RawImageCrop(rect: Rect.fromLTWH(400, 0, 3000, 3000))
/// ```
///
/// To cut the image on a server, cut out [rect], turn that by [quarterTurns] and
/// then mirror it. With an [angle] the rectangle is tilted around its middle.
/// Apply the image's own EXIF orientation first: the pixels are counted in the
/// image as people see it.
///
/// {@category Media & data}
@immutable
class RawImageCrop {
  /// The area [rect] of an image.
  const RawImageCrop({
    required this.rect,
    this.angle = 0,
    this.quarterTurns = 0,
    this.isMirrored = false,
  }) : assert(angle >= -45 && angle <= 45),
       assert(quarterTurns >= 0 && quarterTurns < 4);

  /// The area, in whole pixels of the image before it is turned.
  final Rect rect;

  /// How far the image is turned clockwise under the rectangle, in degrees from
  /// -45 to 45, such as to level a horizon.
  final double angle;

  /// How often the area is turned clockwise by 90 degrees, from 0 to 3.
  final int quarterTurns;

  /// Whether the area is mirrored left to right, after it is turned.
  final bool isMirrored;

  /// The size of the area in pixels, as it is turned.
  Size get size => quarterTurns.isOdd ? rect.size.flipped : rect.size;

  /// The crop that [toJson] wrote, or null for anything else.
  static RawImageCrop? fromJson(Object? json) {
    if (json is! Map) return null;
    double? number(String name, [double? otherwise]) => switch (json[name]) {
      final num n when n.isFinite => n.toDouble(),
      null => otherwise,
      _ => null,
    };
    final left = number('left'), top = number('top');
    final width = number('width'), height = number('height');
    final angle = number('angle', 0), turns = number('quarterTurns', 0);
    if (left == null || top == null || width == null || height == null) {
      return null;
    }
    if (angle == null || turns == null || width <= 0 || height <= 0) {
      return null;
    }
    if (angle.abs() > 45 || !const [0, 1, 2, 3].contains(turns)) return null;
    return RawImageCrop(
      rect: Rect.fromLTWH(left, top, width, height),
      angle: angle,
      quarterTurns: turns.toInt(),
      isMirrored: json['isMirrored'] == true,
    );
  }

  /// It as JSON, for `jsonEncode`. [fromJson] reads it.
  Map<String, Object?> toJson() => {
    'left': _short(rect.left),
    'top': _short(rect.top),
    'width': _short(rect.width),
    'height': _short(rect.height),
    if (angle != 0) 'angle': _short(angle),
    if (quarterTurns != 0) 'quarterTurns': quarterTurns,
    if (isMirrored) 'isMirrored': true,
  };

  // A whole number without its ".0".
  static num _short(double n) => n == n.roundToDouble() ? n.toInt() : n;

  /// Returns the area of [image] as an image [width] pixels wide, such as to
  /// upload it. It is narrower when the area has fewer pixels.
  ///
  /// You dispose the image. To only show the area, use a [RawCroppedImage].
  ///
  /// ```dart
  /// final cut = await crop.toImage(photo, width: 512);
  /// final png = await cut.toByteData(format: ui.ImageByteFormat.png);
  /// cut.dispose();
  /// ```
  ///
  /// The future fails when the image can't be loaded, and in a browser also when
  /// it comes from a server that doesn't allow its use (CORS).
  Future<ui.Image> toImage(ImageProvider image, {required int width}) async {
    assert(width > 0);
    final scale = math.min(1.0, width / size.width);
    final source = MeasuredImage(
      image,
      (size) => math.min(scale * 2, _mostPixels / size.longestSide),
    );
    final info = await source.load();
    try {
      return await _cut(info.image, source.sizeOf(info.image), scale);
    } finally {
      info.dispose();
    }
  }

  // The image is decoded at twice the size for a sharp result, but not above
  // this length, where it needs 64 MB, unless the result is larger itself.
  static const double _mostPixels = 4096;

  Future<ui.Image> _cut(ui.Image image, Size own, double scale) async {
    final width = math.max(1, (size.width * scale).round());
    final height = math.max(1, (size.height * scale).round());
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..translate(width / 2, height / 2)
      ..scale(width / size.width * (isMirrored ? -1 : 1), height / size.height)
      ..rotate(quarterTurns * math.pi / 2 + angle * math.pi / 180)
      ..translate(-rect.center.dx, -rect.center.dy)
      ..drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Offset.zero & own,
        Paint()
          ..filterQuality = FilterQuality.medium
          // An edge of the image that is the edge of the area is not see-through.
          ..isAntiAlias = false,
      );
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(width, height);
    } finally {
      picture.dispose();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is RawImageCrop &&
      other.rect == rect &&
      other.angle == angle &&
      other.quarterTurns == quarterTurns &&
      other.isMirrored == isMirrored;

  @override
  int get hashCode => Object.hash(rect, angle, quarterTurns, isMirrored);

  @override
  String toString() => 'RawImageCrop(${toJson()})';
}

/// The shape of the area that people choose in a [RawImageCropper].
///
/// {@category Media & data}
@immutable
class RawImageCropShape {
  /// A rectangle of any shape. People also drag its sides.
  const RawImageCropShape.free({this.label})
    : width = null,
      height = null,
      isCircle = false;

  /// A rectangle as wide to its height as [width] to [height], such as 16 to 9.
  const RawImageCropShape.ratio(
    double this.width,
    double this.height, {
    this.label,
  }) : assert(width > 0 && height > 0),
       isCircle = false;

  /// A square.
  const RawImageCropShape.square({this.label})
    : width = 1,
      height = 1,
      isCircle = false;

  /// A circle, such as for the portrait of an account.
  ///
  /// The crop is the square around it: an avatar is round already, and the
  /// image can be used in other places too.
  const RawImageCropShape.circle({this.label})
    : width = 1,
      height = 1,
      isCircle = true;

  /// The width, against the [height]; null for any.
  final double? width;

  /// The height, against the [width]; null for any.
  final double? height;

  /// Whether it is a circle.
  final bool isCircle;

  /// The name, such as "Cover"; null uses that of the shape, such as "16:9" or
  /// "Square", in the app's language.
  final String? label;

  /// The width divided by the height; null for any.
  double? get aspectRatio => switch ((width, height)) {
    (final width?, final height?) => width / height,
    _ => null,
  };

  /// The [label], or the name of the shape.
  String labelOf(RawWidgetsLocalizations localizations) {
    if (label case final label?) return label;
    final width = this.width, height = this.height;
    if (width == null || height == null) return localizations.freeShapeLabel;
    if (isCircle) return localizations.circleShapeLabel;
    if (width == height) return localizations.squareShapeLabel;
    String number(double n) => localizations.formatDecimal(n);
    return '${number(width)}:${number(height)}';
  }

  @override
  bool operator ==(Object other) =>
      other is RawImageCropShape &&
      other.width == width &&
      other.height == height &&
      other.isCircle == isCircle &&
      other.label == label;

  @override
  int get hashCode => Object.hash(width, height, isCircle, label);

  @override
  String toString() => switch ((width, height)) {
    _ when isCircle => 'RawImageCropShape.circle()',
    (final width?, final height?) => 'RawImageCropShape.ratio($width, $height)',
    _ => 'RawImageCropShape.free()',
  };
}

/// The area of an image that [crop] says, for an `Image`, an avatar or a
/// `DecorationImage`.
///
/// It cuts the image when it is first shown and keeps only the area in Flutter's
/// image cache, as `ResizeImage` does with a smaller copy.
///
/// ```dart
/// RawCroppedImage(photo, crop, width: 256)
/// ```
///
/// {@category Media & data}
class RawCroppedImage extends ImageProvider<Object> {
  /// The area [crop] of [image].
  const RawCroppedImage(this.image, this.crop, {required this.width})
    : assert(width > 0);

  /// The whole image.
  final ImageProvider image;

  /// The area.
  final RawImageCrop crop;

  /// The width in pixels: the width on the screen times the device pixel ratio.
  /// It is narrower when the area has fewer pixels.
  final int width;

  @override
  Future<Object> obtainKey(ImageConfiguration configuration) =>
      image.obtainKey(configuration).then((key) => (key, crop, width));

  @override
  ImageStreamCompleter loadImage(Object key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(_load(key));

  Future<ImageInfo> _load(Object key) async {
    try {
      return ImageInfo(image: await crop.toImage(image, width: width));
    } on Object {
      // The next one to show it tries again.
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
      rethrow;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is RawCroppedImage &&
      other.image == image &&
      other.crop == crop &&
      other.width == width;

  @override
  int get hashCode => Object.hash(image, crop, width);

  @override
  String toString() => 'RawCroppedImage($image, $crop, width: $width)';
}
