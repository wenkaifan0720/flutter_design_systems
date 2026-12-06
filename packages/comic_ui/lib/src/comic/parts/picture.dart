// A picture from an ImageProvider, with a stand-in until it loads.
import 'package:flutter/widgets.dart';

/// [image] drawn to [fit], with [placeholder] in its place until its first frame, and for good if it fails to load.
/// The picture is decoration: the part that shows it gives it its label.
Widget comicPicture(
  ImageProvider image, {
  required Widget placeholder,
  BoxFit fit = BoxFit.cover,
}) => Image(
  image: image,
  fit: fit,
  excludeFromSemantics: true,
  gaplessPlayback: true,
  frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
      wasSynchronouslyLoaded || frame != null ? child : placeholder,
  errorBuilder: (context, error, stackTrace) => placeholder,
);
