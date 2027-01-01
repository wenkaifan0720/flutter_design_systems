/// An image that is decoded no larger than it is needed, and that knows how large
/// it was. Inside ui_core; not exported.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Decodes [image] at a part of its size. Each of these is an image of its own
/// in Flutter's cache; [evict] it when it is no longer needed.
class MeasuredImage extends ImageProvider<MeasuredImage> {
  /// Decodes [image] at [scaleOf] its size in pixels.
  MeasuredImage(this.image, this.scaleOf);

  /// The image.
  final ImageProvider image;

  /// How large to decode an image of this size; 1 and above is all of it.
  final double Function(Size size) scaleOf;

  late Object _key;
  Size? _size;

  /// The size of the whole image in its own pixels, for [decoded] of it.
  Size sizeOf(ui.Image decoded) =>
      _size ?? Size(decoded.width.toDouble(), decoded.height.toDouble());

  @override
  Future<MeasuredImage> obtainKey(ImageConfiguration configuration) =>
      image.obtainKey(configuration).then((key) {
        _key = key;
        return this;
      });

  @override
  ImageStreamCompleter loadImage(
    MeasuredImage key,
    ImageDecoderCallback decode,
  ) => image.loadImage(
    _key,
    (buffer, {getTargetSize}) => decode(
      buffer,
      getTargetSize: (width, height) {
        final own = getTargetSize?.call(width, height);
        final size = Size(
          (own?.width ?? width).toDouble(),
          (own?.height ?? height).toDouble(),
        );
        _size = size;
        final scale = scaleOf(size);
        if (scale >= 1) return own ?? const ui.TargetImageSize();
        int part(double length) => math.max(1, (length * scale).ceil());
        return ui.TargetImageSize(
          width: part(size.width),
          height: part(size.height),
        );
      },
    ),
  );

  /// Decodes it once, without keeping it in the cache. Dispose what it returns.
  Future<ImageInfo> load() {
    final loaded = Completer<ImageInfo>();
    final stream = resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    void end() {
      stream.removeListener(listener);
      unawaited(evict());
    }

    listener = ImageStreamListener(
      (info, _) {
        // An animation has more than one.
        if (loaded.isCompleted) return info.dispose();
        loaded.complete(info);
        // The listener can't be removed while it is being added.
        scheduleMicrotask(end);
      },
      onError: (error, stack) {
        if (loaded.isCompleted) return;
        loaded.completeError(error, stack);
        scheduleMicrotask(end);
      },
    );
    stream.addListener(listener);
    return loaded.future;
  }
}
