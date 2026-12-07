/// Finishes for the glaze and the porcelain page.
library;

import 'package:flutter/widgets.dart';

/// Strength of the specular light and the fraction of a surface occupied by its lens.
@immutable
class GlossGlaze {
  /// Mould a glaze with independently adjustable strength, height and lens.
  const GlossGlaze({this.strength = 1, this.highlight = .34, this.lens = 1});

  /// Reflected light relative to the published finish.
  final double strength;

  /// Height of the highlight as a fraction of the surface.
  final double highlight;

  /// Strength of the upper specular lens.
  final double lens;

  /// Diffuse porcelain without a lens.
  static const matte = GlossGlaze(strength: .15, lens: 0);

  /// A short, soft highlight.
  static const satin = GlossGlaze(strength: .6, highlight: .22, lens: .55);

  /// The published jade finish.
  static const glossy = GlossGlaze();

  /// A deep, highly polished gel.
  static const candy = GlossGlaze(strength: 1.2, highlight: .48, lens: 1.35);

  /// Copies the supplied finish parameters.
  GlossGlaze copyWith({double? strength, double? highlight, double? lens}) =>
      GlossGlaze(
        strength: strength ?? this.strength,
        highlight: highlight ?? this.highlight,
        lens: lens ?? this.lens,
      );
  @override
  bool operator ==(Object other) =>
      other is GlossGlaze &&
      other.strength == strength &&
      other.highlight == highlight &&
      other.lens == lens;
  @override
  int get hashCode => Object.hash(strength, highlight, lens);

  /// Between two finishes.
  static GlossGlaze lerp(GlossGlaze a, GlossGlaze b, double t) => a == b
      ? a
      : GlossGlaze(
          strength: a.strength + (b.strength - a.strength) * t,
          highlight: a.highlight + (b.highlight - a.highlight) * t,
          lens: a.lens + (b.lens - a.lens) * t,
        );
}

/// Finish over the porcelain page, or an app's own [Decoration].
@immutable
class GlossPageTexture {
  const GlossPageTexture._(this._decoration);

  /// Plain porcelain.
  static const plain = GlossPageTexture._(null);

  /// Fine, regularly spaced horizontal stripes.
  factory GlossPageTexture.pinstripes({
    double spacing = 5,
    double opacity = .065,
  }) => GlossPageTexture._(_Grain(_Texture.stripes, spacing, opacity));

  /// Fine metal grain.
  static const brushed = GlossPageTexture._(_Grain(_Texture.brushed, 3, .10));

  /// Woven linen.
  static const linen = GlossPageTexture._(_Grain(_Texture.linen, 4, .10));

  /// Any decoration, including a [BoxDecoration] with a bundled image.
  const GlossPageTexture.decoration(Decoration decoration)
    : _decoration = decoration;
  final Decoration? _decoration;

  /// Paint over [color] beneath the page content.
  Widget page(Color color, Widget child) => ColoredBox(
    color: color,
    child: _decoration == null
        ? child
        : DecoratedBox(decoration: _decoration, child: child),
  );
}

enum _Texture { stripes, brushed, linen }

class _Grain extends Decoration {
  const _Grain(this.kind, this.spacing, this.opacity);
  final _Texture kind;
  final double spacing, opacity;
  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _GrainPainter(this);
}

class _GrainPainter extends BoxPainter {
  _GrainPainter(this.texture);
  final _Grain texture;
  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final rect = offset & configuration.size!;
    if (texture.spacing <= 0 || !texture.spacing.isFinite) return;
    final paint = Paint()..strokeWidth = .65;
    canvas.save();
    canvas.clipRect(rect);
    var row = 0;
    for (var y = rect.top; y < rect.bottom; y += texture.spacing, row++) {
      paint.color = Color.fromRGBO(0, 0, 0, texture.opacity.clamp(0, 1));
      if (texture.kind == _Texture.brushed) {
        for (
          var x = rect.left - 30 + (row * 17) % 23;
          x < rect.right;
          x += 43
        ) {
          canvas.drawLine(
            Offset(x, y),
            Offset(x + 12 + (row * 7) % 17, y),
            paint,
          );
        }
      } else {
        canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), paint);
      }
      if (texture.kind != _Texture.stripes) {
        paint.color = Color.fromRGBO(
          255,
          255,
          255,
          texture.opacity.clamp(0, 1),
        );
        canvas.drawLine(
          Offset(rect.left, y + 1),
          Offset(rect.right, y + 1),
          paint,
        );
      }
    }
    if (texture.kind == _Texture.linen) {
      for (var x = rect.left; x < rect.right; x += texture.spacing) {
        canvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), paint);
      }
    }
    canvas.restore();
  }
}
