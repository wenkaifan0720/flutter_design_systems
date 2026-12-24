// The light and the shade inside a sunken shape. Each is a colour everywhere outside the shape moved a little, its edge
// soft, on a canvas clipped to the shape.
import 'package:flutter/widgets.dart';

// The round box an outline was made from: a path does not say what was put into it.
final _boxes = Expando<RRect>('the round box of an outline');

/// The outline of [box], which [neumorphicPaintInside] still knows as a round box. Nothing is added to it afterwards.
Path neumorphicRound(RRect box) {
  final path = Path()..addRRect(box);
  _boxes[path] = box;
  return path;
}

/// Lays [color] inside [shape] everywhere but over [shape] moved [by], its edge softened by [blur]. [canvas] is clipped
/// to [shape]; [pad] is how far outside it the colour has to start for the soft edge to be full there.
///
/// In a round box ([neumorphicRound]) the colour is laid over the shape and a soft box taken out of it. Blurred as one
/// outline with a hole, the web's engine draws a picture of it for every place a scroll takes it to, and keeps them all.
/// Any other shape, and a box whose corners differ, is still drawn so.
void neumorphicPaintInside(
  Canvas canvas,
  Path shape,
  Offset by,
  Color color, {
  required double blur,
  required double pad,
}) {
  final soft = MaskFilter.blur(BlurStyle.normal, blur);
  final box = _boxes[shape];
  if (box != null && _oneCorner(box)) {
    // The colour is laid down opaque and thinned with the whole layer: thinned
    // first, its soft edge would be rounded twice and step.
    canvas
      ..saveLayer(
        box.outerRect,
        Paint()..color = Color.from(alpha: color.a, red: 0, green: 0, blue: 0),
      )
      ..drawColor(color.withValues(alpha: 1), BlendMode.srcOver)
      ..drawRRect(
        box.shift(by),
        Paint()
          ..blendMode = BlendMode.dstOut
          ..maskFilter = soft,
      )
      ..restore();
    return;
  }
  canvas.drawPath(
    Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(shape.getBounds().inflate(pad))
      ..addPath(shape, by),
    Paint()
      ..isAntiAlias = true
      ..color = color
      ..maskFilter = soft,
  );
}

// Whether [box] has one round corner all four ways: the only kind whose soft
// edge the engine works out without a picture.
bool _oneCorner(RRect box) {
  final r = box.tlRadius;
  return r.x == r.y &&
      r == box.trRadius &&
      r == box.brRadius &&
      r == box.blRadius;
}
