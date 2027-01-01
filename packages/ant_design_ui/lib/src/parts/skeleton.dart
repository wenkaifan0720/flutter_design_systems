import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/sight.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

enum _Kind { lines, block, text, avatar, button, input }

/// Grey shapes in the place of a content that is still loading.
///
/// ```dart
/// const AntSkeleton(avatar: true, rows: 2)
/// ```
///
/// {@category Feedback}
class AntSkeleton extends StatelessWidget {
  /// A title and [rows] lines of text, and an [avatar] if you like.
  const AntSkeleton({
    super.key,
    this.avatar = false,
    this.title = true,
    int? rows,
    this.round = false,
    this.active = true,
    this.semanticLabel,
    this.style,
  }) : rows = rows ?? (avatar || !title ? 2 : 3),
       _kind = _Kind.lines,
       size = AntSize.large,
       width = null,
       height = 0,
       textStyle = null;

  /// A block, such as for a picture or a card.
  const AntSkeleton.block({
    super.key,
    this.width,
    this.height = 96,
    this.active = true,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.block,
       avatar = false,
       title = false,
       rows = 0,
       round = false,
       size = AntSize.middle,
       textStyle = null;

  /// A line of text.
  const AntSkeleton.text({
    super.key,
    this.width,
    this.textStyle,
    this.active = true,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.text,
       avatar = false,
       title = false,
       rows = 0,
       round = false,
       size = AntSize.middle,
       height = 0;

  /// The place of an avatar; a circle, or a square when [round] is false.
  const AntSkeleton.avatar({
    super.key,
    this.size = AntSize.middle,
    this.width,
    this.round = true,
    this.active = true,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.avatar,
       avatar = true,
       title = false,
       rows = 0,
       height = 0,
       textStyle = null;

  /// The place of a button.
  const AntSkeleton.button({
    super.key,
    this.size = AntSize.middle,
    this.width,
    this.round = false,
    this.active = true,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.button,
       avatar = false,
       title = false,
       rows = 0,
       height = 0,
       textStyle = null;

  /// The place of a field.
  const AntSkeleton.input({
    super.key,
    this.size = AntSize.middle,
    this.width,
    this.active = true,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.input,
       avatar = false,
       title = false,
       rows = 0,
       round = false,
       height = 0,
       textStyle = null;

  final _Kind _kind;

  /// Whether there is a circle before the lines.
  final bool avatar;

  /// Whether there is a title above the lines.
  final bool title;

  /// The number of lines.
  final int rows;

  /// Whether the corners are fully round.
  final bool round;

  /// The size of the avatar, the button or the field.
  final AntSize size;

  /// The width. When null, a block and a line of text take all the space, and
  /// the others have the usual width of what they stand for.
  final double? width;

  /// The height of a block.
  final double height;

  /// The text style, which sets the height of a line; the [DefaultTextStyle]
  /// when null.
  final TextStyle? textStyle;

  /// Whether a light moves over it.
  final bool active;

  /// The name for a screen reader, such as "Loading"; null says nothing. Set it
  /// on only one of several.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.skeletonStyle].
  ///
  /// Uses only `backgroundColor` and `borderRadius`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(
      context,
      [style, AntTheme.of(context).skeletonStyle],
      const {},
      size: size,
      control: _kind != _Kind.avatar,
    );
    final high = part.height;
    final corner = part.corners.sm;
    final whole = switch (_kind) {
      _Kind.lines => part.isMobile ? _phoneLines(part) : _lines(part),
      _Kind.block => _piece(part, width, height, part.isMobile ? 0 : corner),
      _Kind.text => _text(context, part),
      _Kind.avatar => _piece(
        part,
        width ?? high,
        width ?? high,
        round ? (width ?? high) / 2 : corner,
      ),
      _Kind.button => _piece(
        part,
        width ?? high * 2,
        high,
        round ? high / 2 : corner,
      ),
      _Kind.input => _piece(part, width ?? high * 5, high, corner),
    };
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: whole)
        : Semantics(container: true, label: label, child: whole);
  }

  Widget _piece(AntPart part, double? width, double height, double radius) =>
      _Grey(part, width: width, height: height, radius: radius, active: active);

  // As high as the line it stands for, so that nothing jumps.
  Widget _text(BuildContext context, AntPart part) {
    final words = textStyle ?? DefaultTextStyle.of(context).style;
    final line = MediaQuery.textScalerOf(context).scale(words.fontSize ?? 14);
    final room = line * ((words.height ?? 1.5) - 1) / 2;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: room < 0 ? 0 : room),
      child: _piece(part, width, line, part.corners.xs * 2),
    );
  }

  Widget _part(double share, Widget child) => FractionallySizedBox(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: share,
    child: child,
  );

  Widget _lines(AntPart part) {
    final m = part.still;
    Widget line(double share) =>
        _part(share, _piece(part, null, 16, part.corner(round ? 8 : 4)));
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title) ...[
          if (avatar) SizedBox(height: m.sm),
          line(rows == 0 ? 1 : (avatar ? 0.5 : 0.38)),
          if (rows > 0) SizedBox(height: avatar ? 28 : m.controlHeightSmall),
        ],
        for (var i = 0; i < rows; i++) ...[
          if (i > 0) SizedBox(height: m.controlHeight / 2),
          line(i == rows - 1 && i > 1 ? 0.61 : 1),
        ],
      ],
    );
    if (!avatar) return text;
    final side = m.controlHeightLarge;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: m.base,
      children: [
        _piece(
          part,
          side,
          side,
          title && rows == 0 ? part.corners.lg : side / 2,
        ),
        Expanded(child: text),
      ],
    );
  }

  Widget _phoneLines(AntPart part) {
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title) ...[
          const SizedBox(height: 16),
          _part(0.45, _piece(part, null, 32, round ? 16 : 2)),
          const SizedBox(height: 16),
        ],
        for (var i = 0; i < rows; i++) ...[
          SizedBox(height: i == 0 && title ? 0 : 12),
          _part(
            i == rows - 1 && rows > 1 ? 0.65 : 1,
            _piece(part, null, 18, round ? 9 : 2),
          ),
        ],
        const SizedBox(height: 12),
      ],
    );
    return !avatar
        ? text
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _piece(part, 44, 44, 22),
              ),
              Expanded(child: text),
            ],
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('avatar', value: avatar, ifTrue: 'avatar'))
      ..add(IntProperty('rows', rows, defaultValue: 0))
      ..add(FlagProperty('active', value: active, ifFalse: 'still'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _Grey extends StatelessWidget {
  const _Grey(
    this.part, {
    required this.width,
    required this.height,
    required this.radius,
    required this.active,
  });

  final AntPart part;
  final double? width;
  final double height, radius;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final runs = active && !rawReduceMotionOf(context) && AntSight.of(context);
    final low =
        part.look.backgroundColor ??
        (part.isMobile
            ? const Color.fromRGBO(190, 190, 190, 0.2)
            : c.fillSecondary);
    return LimitedBox(
      maxWidth: 160,
      child: SizedBox(
        width: width ?? double.infinity,
        height: height,
        child: RawLoopBuilder(
          time: const Duration(milliseconds: 1400),
          together: true,
          running: runs,
          builder: (context, turn, _) => CustomPaint(
            painter: _Light(
              at: Curves.ease.transform(turn),
              low: low,
              high: !runs
                  ? low
                  : part.isMobile
                  ? const Color.fromRGBO(129, 129, 129, 0.24)
                  : c.fill,
              corners:
                  part.look.borderRadius?.resolve(part.direction) ??
                  BorderRadius.circular(radius),
            ),
          ),
        ),
      ),
    );
  }
}

// A grey four times as wide as the piece, with the light in it, that goes over
// it from its start to its end.
class _Light extends CustomPainter {
  _Light({
    required this.at,
    required this.low,
    required this.high,
    required this.corners,
  });

  final double at;
  final Color low, high;
  final BorderRadius corners;

  @override
  void paint(Canvas canvas, Size size) {
    final box = corners.toRRect(Offset.zero & size).scaleRadii();
    if (low == high) return canvas.drawRRect(box, Paint()..color = low);
    // The canvas moves and not the gradient, which a browser would keep once for
    // every place.
    final moved = Offset(-3 * size.width * (1 - at), 0);
    canvas
      ..save()
      ..translate(moved.dx, 0)
      ..drawRRect(
        box.shift(-moved),
        Paint()
          ..shader = RawLinearGradient(
            colors: [low, high, low],
            stops: const [0.25, 0.37, 0.63],
          ).createShader(Rect.fromLTWH(0, 0, size.width * 4, size.height)),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Light old) =>
      old.at != at ||
      old.low != low ||
      old.high != high ||
      old.corners != corners;
}
