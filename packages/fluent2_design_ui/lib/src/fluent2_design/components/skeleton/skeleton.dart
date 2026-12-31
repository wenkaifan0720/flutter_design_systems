import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../../theme.dart';

import 'package:ui_core/ui_core.dart';

import '../../styled.dart';

/// The colour of a skeleton.
enum Fluent2SkeletonAppearance {
  /// Solid grey, the default.
  opaque,

  /// Half transparent, for a coloured background or a picture.
  translucent,
}

/// How a skeleton moves.
enum Fluent2SkeletonAnimation {
  /// A light band that moves across, the default.
  wave,

  /// Fading out and in.
  pulse,
}

/// The shape of a [Fluent2SkeletonItem].
enum Fluent2SkeletonShape {
  /// A rounded rectangle, as for a line of text.
  rectangle,

  /// A circle, as for an avatar.
  circle,

  /// A square, as for a picture.
  square,
}

/// Grey shapes in the place of content that is still loading. Lay out
/// [Fluent2SkeletonItem]s the way the content will be.
///
/// ```dart
/// Fluent2Skeleton(child: Row(children: [Fluent2SkeletonItem(shape: Fluent2SkeletonShape.circle, size: 32), SizedBox(width: 12), Expanded(child: Fluent2SkeletonItem())]))
/// ```
class Fluent2Skeleton extends StatelessWidget {
  /// A skeleton with the shapes in [child].
  const Fluent2Skeleton({
    required this.child,
    this.appearance = Fluent2SkeletonAppearance.opaque,
    this.animation = Fluent2SkeletonAnimation.wave,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The shapes.
  final Widget child;

  /// The colour.
  final Fluent2SkeletonAppearance appearance;

  /// How it moves. With reduced motion it stands still.
  final Fluent2SkeletonAnimation animation;

  /// The name for a screen reader; "Loading" in the app's language when null.
  final String? semanticLabel;

  /// Its style, over [Fluent2ComponentThemes.skeleton], around the whole
  /// component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.skeleton],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => Semantics(
    label: semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    role: SemanticsRole.loadingSpinner,
    excludeSemantics: true,
    child: RawLoopBuilder(
      time: animation == Fluent2SkeletonAnimation.wave
          ? const Duration(seconds: 3)
          : const Duration(seconds: 1),
      running: Fluent2Motion.on(context),
      builder: (context, beat, child) => _SkeletonScope(
        beat: Fluent2Motion.on(context) ? beat : null,
        appearance: appearance,
        animation: animation,
        child: child!,
      ),
      child: child,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(
        EnumProperty<Fluent2SkeletonAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2SkeletonAppearance.opaque,
        ),
      )
      ..add(
        EnumProperty<Fluent2SkeletonAnimation>(
          'animation',
          animation,
          defaultValue: Fluent2SkeletonAnimation.wave,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _SkeletonScope extends InheritedWidget {
  const _SkeletonScope({
    required this.beat,
    required this.appearance,
    required this.animation,
    required super.child,
  });

  // How far the round has gone; null while nothing moves.
  final double? beat;
  final Fluent2SkeletonAppearance appearance;
  final Fluent2SkeletonAnimation animation;

  @override
  bool updateShouldNotify(_SkeletonScope old) =>
      beat != old.beat ||
      appearance != old.appearance ||
      animation != old.animation;
}

/// A shape in a [Fluent2Skeleton].
///
/// ```dart
/// Fluent2SkeletonItem(size: 12, width: 160)
/// ```
class Fluent2SkeletonItem extends StatelessWidget {
  /// A shape; by default a rectangle that is 16 tall and as wide as its parent.
  const Fluent2SkeletonItem({
    this.shape = Fluent2SkeletonShape.rectangle,
    this.size = 16,
    this.width,
    this.style,
    super.key,
  }) : assert(size > 0, 'a placeholder of some size'),
       assert(width == null || width >= 0, 'a width is never negative');

  /// The shape.
  final Fluent2SkeletonShape shape;

  /// The height of a rectangle, or the width and height of a circle or square.
  final double size;

  /// The width of a rectangle; when null it fills the parent, or is 160 in a
  /// [Row].
  final double? width;

  /// Its style, over [Fluent2ComponentThemes.skeleton], around the whole
  /// component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.skeleton],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final scope = context.dependOnInheritedWidgetOfExactType<_SkeletonScope>();
    final translucent =
        scope?.appearance == Fluent2SkeletonAppearance.translucent;
    final pulse = scope?.animation == Fluent2SkeletonAnimation.pulse;
    final c = t.colors;
    final base = translucent ? c.neutralStencil1Alpha : c.neutralStencil1;
    final band = translucent
        ? (const Color(0x00000000), c.neutralStencil1Alpha)
        : (c.neutralStencil1, c.neutralStencil2);
    final radius = switch (shape) {
      Fluent2SkeletonShape.rectangle => t.radiusMedium,
      Fluent2SkeletonShape.circle => size / 2,
      Fluent2SkeletonShape.square => Fluent2Radius.none,
    };
    final w = shape == Fluent2SkeletonShape.rectangle
        ? (width ?? double.infinity)
        : size;
    return LimitedBox(
      maxWidth: w.isFinite ? w : 160,
      child: SizedBox(
        width: w,
        height: size,
        child: CustomPaint(
          painter: _ItemPainter(
            beat: scope?.beat,
            pulse: pulse,
            base: base,
            from: band.$1,
            to: band.$2,
            radius: radius,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(
        EnumProperty<Fluent2SkeletonShape>(
          'shape',
          shape,
          defaultValue: Fluent2SkeletonShape.rectangle,
        ),
      )
      ..add(DoubleProperty('size', size, defaultValue: 16))
      ..add(DoubleProperty('width', width, defaultValue: null));
  }
}

class _ItemPainter extends CustomPainter {
  _ItemPainter({
    required this.beat,
    required this.pulse,
    required this.base,
    required this.from,
    required this.to,
    required this.radius,
  });

  final double? beat;
  final bool pulse;
  final Color base;
  final Color from;
  final Color to;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final beat = this.beat;
    if (pulse) {
      // 1 to 0.4 and back, as Fluent's keyframes run.
      final o = beat == null ? 1.0 : 1 - 0.6 * (1 - (2 * beat - 1).abs());
      canvas.drawRRect(
        shape,
        Paint()..color = base.withValues(alpha: base.a * o),
      );
      return;
    }
    canvas.drawRRect(shape, Paint()..color = base);
    if (beat == null) return;
    // The band sweeps from one width before the shape to one past it,
    // easing in and out.
    final eased = Curves.easeInOut.transform(beat);
    final x = -size.width + eased * size.width * 2;
    final band = Rect.fromLTWH(x, 0, size.width, size.height);
    canvas.save();
    canvas.clipRRect(shape);
    canvas.drawRect(
      band,
      Paint()
        ..shader = LinearGradient(
          colors: [from, to, from],
          stops: const [0, 0.5, 1],
        ).createShader(band),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ItemPainter old) =>
      old.pulse != pulse ||
      old.base != base ||
      old.from != from ||
      old.to != to ||
      old.radius != radius ||
      old.beat != beat;
}
