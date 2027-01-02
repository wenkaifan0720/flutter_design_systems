import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../paint/canvas.dart';
import 'common.dart';

/// A picture, such as one of [MacOsXIcons].
///
/// ```dart
/// const MacOsXIcon(MacOsXIcons.folder)
/// ```
///
/// {@category Icons}
class MacOsXIcon extends StatelessWidget {
  /// Shows [icon].
  const MacOsXIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// The picture, one of [MacOsXIcons] or your own.
  final MacOsXIconData icon;

  /// Its width and height; null for the size it is drawn in.
  final double? size;

  /// The colour of a sign, which has only one; that of the text when null. A
  /// picture has its own colours.
  final Color? color;

  /// The name for a screen reader; null when the text beside it says the same.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? DefaultTextStyle.of(context).style.color!;
    final side = size ?? icon.size;
    final picture = MacOsXPaint(
      minSize: Size.square(side),
      painter: (canvas) {
        void draw() {
          canvas.canvas
            ..save()
            ..scale(side / icon.size);
          icon.painter(canvas.canvas, ink);
          canvas.canvas.restore();
        }

        final x = (canvas.size.width - side) / 2;
        final y = (canvas.size.height - side) / 2;
        if (icon.matchTextDirection) {
          canvas.canvas
            ..save()
            ..translate(x, y);
          draw();
          canvas.canvas.restore();
        } else {
          canvas.upright(x, y, side, draw);
        }
      },
    );
    if (semanticLabel == null) return ExcludeSemantics(child: picture);
    return Semantics(
      container: true,
      image: true,
      label: semanticLabel,
      child: picture,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// Draws a picture in an area of [MacOsXIconData.size]. A sign is drawn in
/// [color].
///
/// {@category Icons}
typedef MacOsXIconPainter = void Function(Canvas canvas, Color color);

/// A picture for a [MacOsXIcon].
///
/// {@category Icons}
@immutable
class MacOsXIconData {
  /// A picture in colours, 32 by 32, as for a tool bar.
  const MacOsXIconData(
    this.painter, {
    this.size = 32,
    this.matchTextDirection = false,
  });

  /// A sign in the colour of the text, 16 by 16, as for a button.
  const MacOsXIconData.sign(this.painter, {this.matchTextDirection = false})
    : size = 16;

  /// Draws it.
  final MacOsXIconPainter painter;

  /// The width and height that it is drawn for.
  final double size;

  /// Whether it is the other way round where the text runs from right to left, as
  /// an arrow is.
  final bool matchTextDirection;
}

/// This package's pictures and signs.
///
/// {@category Icons}
abstract final class MacOsXIcons {
  /// A folder.
  static const MacOsXIconData folder = MacOsXIconData(_folder);

  /// A sheet of paper with writing on it.
  static const MacOsXIconData document = MacOsXIconData(_document);

  /// A house, for the page where everything begins.
  static const MacOsXIconData home = MacOsXIconData(_home);

  /// Nine small gems, for a page that shows everything.
  static const MacOsXIconData all = MacOsXIconData(_all);

  /// A screen on its foot.
  static const MacOsXIconData display = MacOsXIconData(_display);

  /// A loudspeaker.
  static const MacOsXIconData sound = MacOsXIconData(_sound);

  /// A globe, for what comes from elsewhere.
  static const MacOsXIconData network = MacOsXIconData(_network);

  /// A disk in its box.
  static const MacOsXIconData disk = MacOsXIconData(_disk);

  /// A panel with three sliders.
  static const MacOsXIconData settings = MacOsXIconData(_settings);

  /// A heart, for what the user likes.
  static const MacOsXIconData favorite = MacOsXIconData(_favorite);

  /// An envelope.
  static const MacOsXIconData mail = MacOsXIconData(_mail);

  /// A magnifying glass.
  static const MacOsXIconData search = MacOsXIconData(_search);

  /// A person.
  static const MacOsXIconData person = MacOsXIconData(_person);

  /// A clock.
  static const MacOsXIconData clock = MacOsXIconData(_clock);

  /// A bin for what is thrown away.
  static const MacOsXIconData trash = MacOsXIconData(_trash);

  /// A sheet and a pencil, to write something new.
  static const MacOsXIconData compose = MacOsXIconData(_compose);

  /// A printer.
  static const MacOsXIconData printer = MacOsXIconData(_printer);

  /// A blue gem with an i, for a note.
  static const MacOsXIconData info = MacOsXIconData(_info);

  /// A yellow triangle, for what the user should think about first.
  static const MacOsXIconData warning = MacOsXIconData(_warning);

  /// A red gem, for what went wrong.
  static const MacOsXIconData error = MacOsXIconData(_error);

  /// A sheet of a calendar.
  static const MacOsXIconData calendar = MacOsXIconData(_calendar);

  /// A clipboard with ticks, for what there is to do.
  static const MacOsXIconData tasks = MacOsXIconData(_tasks);

  /// A speech bubble.
  static const MacOsXIconData chat = MacOsXIconData(_chat);

  /// Two persons.
  static const MacOsXIconData people = MacOsXIconData(_people);

  /// A small computer, for an agent.
  static const MacOsXIconData agent = MacOsXIconData(_agent);

  /// A sheet of paper with a plus, to begin something new.
  static const MacOsXIconData newDocument = MacOsXIconData(_newDocument);

  /// A red gem with a square, to stop something.
  static const MacOsXIconData stop = MacOsXIconData(_stop);

  /// Two arrows past each other, to take one thing for another.
  static const MacOsXIconData swap = MacOsXIconData(_swap);

  /// A green tick, for what is done.
  static const MacOsXIconData done = MacOsXIconData(_done);

  /// A blue gem with a question mark.
  static const MacOsXIconData help = MacOsXIconData(_help);

  /// An arrow out of a door, to sign out.
  static const MacOsXIconData signOut = MacOsXIconData(_signOut);

  /// The sign for more: three dots.
  static const MacOsXIconData more = MacOsXIconData.sign(_more);

  /// The sign of a cross, to close something.
  static const MacOsXIconData close = MacOsXIconData.sign(_close);

  /// The sign of a tick.
  static const MacOsXIconData check = MacOsXIconData.sign(_check);

  /// The sign of a triangle that points back, such as to the month before.
  static const MacOsXIconData previous = MacOsXIconData.sign(
    _previous,
    matchTextDirection: true,
  );

  /// The sign of a triangle that points on, such as to the month after.
  static const MacOsXIconData next = MacOsXIconData.sign(
    _next,
    matchTextDirection: true,
  );

  /// The sign for going back.
  static const MacOsXIconData back = MacOsXIconData.sign(
    _back,
    matchTextDirection: true,
  );

  /// The sign for going on.
  static const MacOsXIconData forward = MacOsXIconData.sign(
    _forward,
    matchTextDirection: true,
  );

  /// The sign of a plus, to add something.
  static const MacOsXIconData add = MacOsXIconData.sign(_add);

  /// The sign of a minus, to take something away.
  static const MacOsXIconData remove = MacOsXIconData.sign(_remove);

  /// The sign for a view with pictures.
  static const MacOsXIconData pictureView = MacOsXIconData.sign(_pictureView);

  /// The sign for a view with rows.
  static const MacOsXIconData listView = MacOsXIconData.sign(
    _listView,
    matchTextDirection: true,
  );

  /// The sign for a view with columns.
  static const MacOsXIconData columnView = MacOsXIconData.sign(
    _columnView,
    matchTextDirection: true,
  );
}

// The light comes from above, and everything stands on a soft shadow.

void _shape(
  Canvas canvas,
  Path path,
  List<int> colors, {
  List<double>? stops,
  int? line,
  double width = 1,
  bool sideways = false,
}) {
  final box = path.getBounds();
  canvas.drawPath(
    path,
    Paint()
      ..shader = LinearGradient(
        begin: sideways ? Alignment.centerLeft : Alignment.topCenter,
        end: sideways ? Alignment.centerRight : Alignment.bottomCenter,
        colors: [for (final color in colors) Color(color)],
        stops: stops,
      ).createShader(box),
  );
  if (line != null) _stroke(canvas, path, line, width);
}

void _stroke(
  Canvas canvas,
  Path path,
  int color, [
  double width = 1,
  StrokeCap cap = StrokeCap.butt,
]) => canvas.drawPath(
  path,
  Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = cap
    ..strokeJoin = StrokeJoin.round
    ..color = Color(color),
);

void _ground(Canvas canvas, double x, double y, double width, double height) {
  final box = Rect.fromCenter(
    center: Offset(x, y),
    width: width,
    height: height,
  );
  canvas
    ..save()
    ..translate(x, y)
    ..scale(width / height, 1)
    ..translate(-x, -y)
    ..drawCircle(
      box.center,
      height / 2,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x70000000), Color(0x38000000), Color(0x00000000)],
          stops: [0, .55, 1],
        ).createShader(Rect.fromCircle(center: box.center, radius: height / 2)),
    )
    ..restore();
}

// A round gem: a dark rim, light that gathers below and a shine on top.
void _gem(Canvas canvas, double x, double y, double radius, List<int> colors) {
  final [rim, deep, light] = colors;
  final circle = Rect.fromCircle(center: Offset(x, y), radius: radius);
  canvas.drawOval(
    circle,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, .55),
        radius: .95,
        colors: [Color(light), Color(deep), Color(rim)],
        stops: const [0, .6, 1],
      ).createShader(circle),
  );
  _stroke(
    canvas,
    Path()..addOval(circle.deflate(radius * .035)),
    rim,
    radius * .09,
  );
  final shine = Rect.fromLTWH(
    x - radius * .66,
    y - radius * .9,
    radius * 1.32,
    radius * .92,
  );
  _shape(canvas, Path()..addOval(shine), [0xE6FFFFFF, 0x1AFFFFFF]);
}

Path _box(double x, double y, double w, double h, [double radius = 0]) => Path()
  ..addRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(radius)),
  );

Path _lines(List<double> points, {bool close = true}) => Path()
  ..addPolygon([
    for (var i = 0; i < points.length; i += 2) Offset(points[i], points[i + 1]),
  ], close);

void _folder(Canvas canvas, Color _) {
  _ground(canvas, 16, 27.5, 31, 5);
  _shape(
    canvas,
    Path()
      ..moveTo(3, 24)
      ..lineTo(3, 7.5)
      ..quadraticBezierTo(3, 5.5, 5, 5.5)
      ..lineTo(11, 5.5)
      ..quadraticBezierTo(12.4, 5.5, 13.1, 6.8)
      ..lineTo(14, 8.5)
      ..lineTo(27, 8.5)
      ..quadraticBezierTo(29, 8.5, 29, 10.5)
      ..lineTo(29, 24)
      ..close(),
    const [0xFF7FB2E6, 0xFF4C86C6],
    line: 0xFF335F94,
  );
  _shape(canvas, _box(5, 9.5, 22, 8), const [0xFFFFFFFF, 0xFFD6DCE4]);
  final front = Path()
    ..moveTo(2.2, 13)
    ..quadraticBezierTo(2, 11.5, 3.6, 11.5)
    ..lineTo(28.4, 11.5)
    ..quadraticBezierTo(30, 11.5, 29.8, 13)
    ..lineTo(28.6, 25)
    ..quadraticBezierTo(28.4, 26.5, 27, 26.5)
    ..lineTo(5, 26.5)
    ..quadraticBezierTo(3.6, 26.5, 3.4, 25)
    ..close();
  _shape(
    canvas,
    front,
    const [0xFFE3F1FF, 0xFFAED3F7, 0xFF8ABBEC, 0xFFB9DDFC],
    stops: const [0, .45, .5, 1],
  );
  canvas
    ..save()
    ..clipPath(front);
  for (var y = 13.5; y < 26; y += 2) {
    _stroke(canvas, _lines([2, y, 30, y], close: false), 0x24FFFFFF);
  }
  canvas.restore();
  _stroke(canvas, front, 0xFF3F72AD);
}

void _page(Canvas canvas, double x, double y, double w, double h, double fold) {
  _shape(
    canvas,
    _lines([
      ...[x, y, x + w - fold, y, x + w, y + fold],
      ...[x + w, y + h, x, y + h],
    ]),
    const [0xFFFFFFFF, 0xFFE9ECF0],
    line: 0xFF7E858E,
  );
  _shape(
    canvas,
    _lines([x + w - fold, y, x + w, y + fold, x + w - fold, y + fold]),
    const [0xFFFFFFFF, 0xFFBFC5CD],
    line: 0xFF7E858E,
  );
}

void _document(Canvas canvas, Color _) {
  _ground(canvas, 16, 29, 27, 4);
  _page(canvas, 5.5, 2.5, 20, 26, 7);
  for (final (i, right) in const [16.0, 23.0, 21.5, 23.0, 18.0].indexed) {
    final y = 9.5 + i * 3.5;
    _stroke(
      canvas,
      _lines([8.5, y, i == 0 ? 15 : right, y], close: false),
      i == 0 ? 0xFF3F78BD : 0xFF9AA1AA,
      i == 0 ? 2 : 1,
    );
  }
}

void _home(Canvas canvas, Color _) {
  _ground(canvas, 16, 28.5, 31, 5);
  _shape(canvas, _box(22, 5, 4, 9), const [0xFFC98F77, 0xFF9E5E45]);
  _shape(
    canvas,
    _lines([5.5, 15, 16, 6, 26.5, 15, 26.5, 28.5, 5.5, 28.5]),
    const [0xFFFFFFFF, 0xFFF3EFE4, 0xFFDDD5C2],
    line: 0xFF8D8674,
  );
  _shape(
    canvas,
    _lines([
      ...[16, 2.8, 30.3, 15, 28.3, 17.3],
      ...[16, 6.8, 3.7, 17.3, 1.7, 15],
    ]),
    const [0xFF7FB0E8, 0xFF2F62A8],
    line: 0xFF24497E,
  );
  _shape(canvas, _box(13.5, 19.5, 5, 9), const [
    0xFF6BA5E4,
    0xFF2D62AB,
  ], line: 0xFF24497E);
  _shape(
    canvas,
    Path()..addOval(const Rect.fromLTWH(13.7, 11.7, 4.6, 4.6)),
    const [0xFFD8ECFF, 0xFF8DBDEC],
    line: 0xFF6C6654,
  );
}

const List<int> _blue = [0xFF12357B, 0xFF3F85DB, 0xFFC2F1FF];
const List<int> _red = [0xFF7C0F0A, 0xFFDB3226, 0xFFFFC7A8];
const List<int> _yellow = [0xFF96620A, 0xFFF2B426, 0xFFFFFFB8];
const List<int> _green = [0xFF1D5B12, 0xFF55B534, 0xFFE2FFB0];
const List<int> _grey = [0xFF4D5158, 0xFFA3A9B3, 0xFFFFFFFF];

void _all(Canvas canvas, Color _) {
  const colors = [
    ...[_blue, _green, _yellow],
    ...[_yellow, _red, _blue],
    ...[_green, _blue, _grey],
  ];
  for (final (i, color) in colors.indexed) {
    final x = 6.5 + i % 3 * 9.5, y = 6.0 + i ~/ 3 * 9.5;
    _ground(canvas, x, y + 4.3, 9, 2.4);
    _gem(canvas, x, y, 4, color);
  }
}

void _display(Canvas canvas, Color _) {
  _ground(canvas, 16, 28.8, 22, 4);
  _shape(canvas, _lines([13, 22, 19, 22, 20, 27, 12, 27]), const [
    0xFF8B919A,
    0xFFD5D9DE,
  ], line: 0xFF666B73);
  _shape(canvas, _box(8.5, 26.2, 15, 2.3, 1), const [
    0xFFFFFFFF,
    0xFFAEB4BC,
  ], line: 0xFF666B73);
  _shape(canvas, _box(1.5, 3.5, 29, 19.5, 2), const [
    0xFFFFFFFF,
    0xFFDCE0E5,
    0xFFB6BCC4,
  ], line: 0xFF5D626A);
  final screen = _box(4, 6, 24, 14.5);
  _shape(canvas, screen, const [0xFF2C5BA6, 0xFF4C8AD8, 0xFF9CCBF6]);
  canvas
    ..save()
    ..clipPath(screen);
  _shape(canvas, _lines([4, 6, 28, 6, 28, 8, 4, 17]), const [
    0x80FFFFFF,
    0x1AFFFFFF,
  ]);
  canvas.restore();
  _stroke(canvas, screen, 0xFF1F3A66);
}

void _sound(Canvas canvas, Color _) {
  _ground(canvas, 13, 28, 24, 4);
  _shape(canvas, _box(2.5, 11.5, 7, 10, 1.5), const [
    0xFFF6F7F8,
    0xFF9CA2AB,
    0xFFC9CED4,
  ], line: 0xFF55595F);
  _shape(
    canvas,
    Path()
      ..moveTo(9.5, 11.8)
      ..quadraticBezierTo(14, 9.5, 17.5, 4.5)
      ..lineTo(17.5, 28)
      ..quadraticBezierTo(14, 23.5, 9.5, 21.2)
      ..close(),
    const [0xFFFFFFFF, 0xFFB4BAC2, 0xFF7C828B, 0xFFCDD2D8],
    stops: const [0, .4, .6, 1],
    line: 0xFF55595F,
  );
  _shape(
    canvas,
    Path()..addOval(const Rect.fromLTWH(14.8, 4.4, 5.6, 23.8)),
    const [0xFF2F3339, 0xFF70767F],
    line: 0xFF44484E,
  );
  for (final (i, color) in const [0xFF2C6CC9, 0xB32C6CC9, 0x662C6CC9].indexed) {
    final reach = 4.5 + i * 3.7;
    canvas.drawArc(
      Rect.fromCenter(
        center: const Offset(18, 16.3),
        width: reach * 2 + 1.5,
        height: reach * 2 + 5,
      ),
      -.72,
      1.44,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.7
        ..color = Color(color),
    );
  }
}

void _network(Canvas canvas, Color _) {
  _ground(canvas, 16, 29, 26, 4);
  const globe = Rect.fromLTWH(3, 2.5, 26, 26);
  canvas.drawOval(
    globe,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.15, .5),
        radius: .95,
        colors: [Color(0xFFA9DCFF), Color(0xFF3C7FD6), Color(0xFF123B86)],
        stops: [0, .6, 1],
      ).createShader(globe),
  );
  canvas
    ..save()
    ..clipPath(Path()..addOval(globe));
  for (final width in const [0.0, 12.0, 21.0]) {
    _stroke(
      canvas,
      Path()..addOval(
        Rect.fromCenter(center: globe.center, width: width, height: 26),
      ),
      0xB3E8F5FF,
      .9,
    );
  }
  for (final (y, bend) in const [(8.0, -2.0), (15.5, 0.0), (23.0, 2.0)]) {
    _stroke(
      canvas,
      Path()
        ..moveTo(2, y)
        ..quadraticBezierTo(16, y - bend * 1.6, 30, y),
      0xB3E8F5FF,
      .9,
    );
  }
  _shape(canvas, Path()..addOval(const Rect.fromLTWH(7, 3, 18, 11)), const [
    0xCCFFFFFF,
    0x0DFFFFFF,
  ]);
  canvas.restore();
  _stroke(canvas, Path()..addOval(globe.deflate(.3)), 0xFF0F2F6B);
}

void _disk(Canvas canvas, Color _) {
  _ground(canvas, 16, 27.5, 32, 5);
  _shape(canvas, _lines([6, 6.5, 26, 6.5, 30.5, 18, 1.5, 18]), const [
    0xFFF8F9FA,
    0xFFC3C8CF,
  ], line: 0xFF62676F);
  _shape(canvas, Path()..addOval(const Rect.fromLTWH(8, 8.2, 16, 8.2)), const [
    0xFFAEB4BC,
    0xFFEFF1F3,
  ], line: 0xFF90969F);
  _shape(canvas, Path()..addOval(const Rect.fromLTWH(14, 11, 4, 2.2)), const [
    0xFF70767F,
    0xFFB0B6BE,
  ]);
  _shape(canvas, _box(1.5, 18, 29, 8.5, 1.5), const [
    0xFFE9EBEE,
    0xFFA4AAB3,
    0xFF8A9099,
  ], line: 0xFF55595F);
  for (var x = 5.5; x < 17; x += 2.5) {
    _stroke(canvas, _lines([x, 20.5, x, 24], close: false), 0xFF6D737C);
  }
  _gem(canvas, 26, 22.3, 1.7, _green);
}

void _settings(Canvas canvas, Color _) {
  _ground(canvas, 16, 28.5, 30, 4);
  _shape(canvas, _box(3.5, 3.5, 25, 24.5, 2.5), const [
    0xFFFFFFFF,
    0xFFE2E5E9,
    0xFFC2C7CE,
  ], line: 0xFF6A7078);
  for (final (x, y) in const [(9.5, 19.0), (16.0, 10.5), (22.5, 15.5)]) {
    _shape(canvas, _box(x - 1.1, 7, 2.2, 17.5, 1.1), const [
      0xFF666B73,
      0xFFA9AFB7,
    ]);
    _ground(canvas, x, y + 2.9, 7, 2.6);
    _gem(canvas, x, y, 2.9, _blue);
  }
}

void _favorite(Canvas canvas, Color _) {
  _ground(canvas, 16, 28.5, 18, 4);
  final heart = Path()
    ..moveTo(16, 28)
    ..cubicTo(11, 22.5, 2.5, 17.5, 2.5, 10.5)
    ..cubicTo(2.5, 3, 12.5, 1.5, 16, 8)
    ..cubicTo(19.5, 1.5, 29.5, 3, 29.5, 10.5)
    ..cubicTo(29.5, 17.5, 21, 22.5, 16, 28)
    ..close();
  _shape(
    canvas,
    heart,
    const [0xFFE0564A, 0xFFC4170F, 0xFFFF8A6B],
    stops: const [0, .45, 1],
    line: 0xFF7C0F0A,
  );
  for (final x in const [4.8, 17.2]) {
    _shape(canvas, Path()..addOval(Rect.fromLTWH(x, 4.6, 10, 7)), const [
      0xD9FFFFFF,
      0x1AFFFFFF,
    ]);
  }
}

void _mail(Canvas canvas, Color _) {
  _ground(canvas, 16, 26.5, 32, 5);
  _shape(canvas, _box(1.5, 6.5, 29, 19, 1), const [
    0xFFFFFFFF,
    0xFFE6E9ED,
    0xFFCBD0D7,
  ], line: 0xFF757B84);
  _stroke(
    canvas,
    _lines([2, 25, 13, 15.5, 19, 15.5, 30, 25], close: false),
    0xFFAAB0B9,
  );
  _shape(
    canvas,
    Path()
      ..moveTo(1.8, 6.5)
      ..lineTo(14.3, 17.2)
      ..quadraticBezierTo(16, 18.6, 17.7, 17.2)
      ..lineTo(30.2, 6.5)
      ..close(),
    const [0xFFFFFFFF, 0xFFD9DEE5],
    line: 0xFF757B84,
  );
  _gem(canvas, 16, 16.4, 3.4, _blue);
}

void _search(Canvas canvas, Color _) {
  _ground(canvas, 17, 29, 24, 3.6);
  _stroke(
    canvas,
    _lines([20.5, 19.5, 27, 26.5], close: false),
    0xFF2D3036,
    5,
    StrokeCap.round,
  );
  _stroke(
    canvas,
    _lines([21, 19.3, 27.2, 25.9], close: false),
    0xFF8A9099,
    1.6,
    StrokeCap.round,
  );
  const glass = Rect.fromLTWH(3.5, 2.5, 19, 19);
  canvas.drawOval(
    glass,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(0, .5),
        colors: [Color(0xE6E4F6FF), Color(0xE692C5F2), Color(0xE65A93D6)],
      ).createShader(glass),
  );
  _shape(
    canvas,
    Path()..addOval(const Rect.fromLTWH(6.5, 4.2, 13, 8.5)),
    const [0xE6FFFFFF, 0x1AFFFFFF],
  );
  _stroke(canvas, Path()..addOval(glass), 0xFF55595F, 3);
  _stroke(canvas, Path()..addOval(glass), 0xFFDDE1E6, 1.5);
}

void _person(Canvas canvas, Color _) {
  _ground(canvas, 16, 28.5, 28, 4);
  _shape(
    canvas,
    Path()
      ..moveTo(4, 28)
      ..quadraticBezierTo(4, 17.5, 13, 17)
      ..lineTo(19, 17)
      ..quadraticBezierTo(28, 17.5, 28, 28)
      ..close(),
    const [0xFF3668B4, 0xFF4C8BDD, 0xFFB4E4FF],
    line: 0xFF17386F,
  );
  _shape(
    canvas,
    Path()
      ..moveTo(7, 24)
      ..quadraticBezierTo(8, 18.6, 14, 18.2)
      ..lineTo(18, 18.2)
      ..quadraticBezierTo(24, 18.6, 25, 24)
      ..quadraticBezierTo(16, 20.5, 7, 24)
      ..close(),
    const [0xB3FFFFFF, 0x1AFFFFFF],
  );
  _gem(canvas, 16, 10, 7.5, _blue);
}

void _clock(Canvas canvas, Color _) {
  _ground(canvas, 16, 29, 26, 4);
  const face = Rect.fromLTWH(3, 2.5, 26, 26);
  _shape(canvas, Path()..addOval(face), const [
    0xFFFFFFFF,
    0xFFA8AEB6,
  ], line: 0xFF5D626A);
  _shape(
    canvas,
    Path()..addOval(face.deflate(2.7)),
    const [0xFFDDE3EA, 0xFFFFFFFF],
    line: 0xFF8A9099,
    width: .8,
  );
  for (final (x, y) in const [
    (0.0, -1.0),
    (1.0, 0.0),
    (0.0, 1.0),
    (-1.0, 0.0),
  ]) {
    final middle = face.center;
    _stroke(
      canvas,
      _lines([
        ...[middle.dx + x * 7.2, middle.dy + y * 7.2],
        ...[middle.dx + x * 9, middle.dy + y * 9],
      ], close: false),
      0xFF3F78BD,
      1.5,
    );
  }
  _stroke(
    canvas,
    _lines([16, 15.5, 16, 8.5], close: false),
    0xFF24272C,
    1.6,
    StrokeCap.round,
  );
  _stroke(
    canvas,
    _lines([16, 15.5, 20.8, 18.2], close: false),
    0xFF24272C,
    1.6,
    StrokeCap.round,
  );
  canvas.drawCircle(face.center, 1.4, Paint()..color = const Color(0xFFC4170F));
}

void _trash(Canvas canvas, Color _) {
  _ground(canvas, 16, 28.5, 25, 4.5);
  _shape(
    canvas,
    Path()
      ..moveTo(7, 9)
      ..lineTo(25, 9)
      ..lineTo(23.2, 27)
      ..quadraticBezierTo(16, 29.5, 8.8, 27)
      ..close(),
    const [0xFF8F959E, 0xFFF4F5F7, 0xFFB6BCC4, 0xFF7E848D],
    stops: const [0, .3, .7, 1],
    sideways: true,
    line: 0xFF55595F,
  );
  for (final (top, foot) in const [
    (11.0, 12.0),
    (14.3, 14.6),
    (17.7, 17.4),
    (21.0, 20.0),
  ]) {
    _stroke(
      canvas,
      _lines([top, 12, foot, 25.5], close: false),
      0x80464A50,
      1.1,
      StrokeCap.round,
    );
  }
  _shape(canvas, _box(13.3, 3, 5.4, 3, 1.3), const [
    0xFFDDE1E6,
    0xFF8F959E,
  ], line: 0xFF55595F);
  _shape(
    canvas,
    Path()
      ..moveTo(5.5, 9.5)
      ..quadraticBezierTo(6, 5.3, 16, 5.3)
      ..quadraticBezierTo(26, 5.3, 26.5, 9.5)
      ..quadraticBezierTo(16, 11.3, 5.5, 9.5)
      ..close(),
    const [0xFFFFFFFF, 0xFFA4AAB3],
    line: 0xFF55595F,
  );
}

void _compose(Canvas canvas, Color _) {
  _ground(canvas, 15, 29, 26, 4);
  _page(canvas, 4.5, 3.5, 19, 25, 6.5);
  for (final y in const [12.5, 16.0, 19.5]) {
    _stroke(canvas, _lines([7.5, y, 15, y], close: false), 0xFF9AA1AA);
  }
  canvas
    ..save()
    ..translate(11.5, 25.5)
    ..rotate(-.82);
  _shape(
    canvas,
    _lines([0, 0, 4.5, -2.3, 4.5, 2.3]),
    const [0xFFF7DDB4, 0xFFD9AE72],
    line: 0xFF7A5A24,
    width: .8,
  );
  _shape(
    canvas,
    _box(4.5, -2.3, 14, 4.6),
    const [0xFFFFE680, 0xFFF5AE1F, 0xFFC97B0A],
    line: 0xFF7A4F08,
    width: .8,
  );
  _shape(
    canvas,
    _box(18.5, -2.3, 2, 4.6),
    const [0xFFFFFFFF, 0xFF8A9099],
    line: 0xFF55595F,
    width: .8,
  );
  _shape(
    canvas,
    _box(20.5, -2.3, 3.2, 4.6, 1.4),
    const [0xFFFFB3A6, 0xFFC4170F],
    line: 0xFF7C0F0A,
    width: .8,
  );
  _shape(canvas, _lines([0, 0, 1.6, -.8, 1.6, .8]), const [
    0xFF24272C,
    0xFF24272C,
  ]);
  canvas.restore();
}

void _printer(Canvas canvas, Color _) {
  _ground(canvas, 16, 28, 32, 5);
  _shape(canvas, _box(8.5, 2.5, 15, 11), const [
    0xFFFFFFFF,
    0xFFDDE1E6,
  ], line: 0xFF7E858E);
  _shape(
    canvas,
    Path()
      ..moveTo(4.5, 11.5)
      ..lineTo(27.5, 11.5)
      ..lineTo(30.5, 16.5)
      ..lineTo(30.5, 24)
      ..quadraticBezierTo(30.5, 25.5, 29, 25.5)
      ..lineTo(3, 25.5)
      ..quadraticBezierTo(1.5, 25.5, 1.5, 24)
      ..lineTo(1.5, 16.5)
      ..close(),
    const [0xFFF8F9FA, 0xFFC6CBD2, 0xFF9CA2AB],
    line: 0xFF55595F,
  );
  _stroke(canvas, _lines([2, 16.5, 30, 16.5], close: false), 0xFFFFFFFF);
  _shape(canvas, _box(6.5, 19, 19, 2.5, 1.2), const [0xFF2D3036, 0xFF70767F]);
  _shape(canvas, _lines([8.5, 20.5, 23.5, 20.5, 25, 28.5, 7, 28.5]), const [
    0xFFDDE1E6,
    0xFFFFFFFF,
  ], line: 0xFF7E858E);
  _gem(canvas, 27.3, 18.8, 1.2, _green);
}

void _letter(Canvas canvas, double y, double foot, double width, int color) {
  final paint = Paint()..color = Color(color);
  canvas
    ..drawCircle(Offset(16, y), width * .62, paint)
    ..drawPath(_box(16 - width / 2, y + 3.4, width, foot - y - 3.4, .6), paint);
}

void _info(Canvas canvas, Color _) {
  _ground(canvas, 16, 29, 26, 4);
  _gem(canvas, 16, 15.5, 13, _blue);
  _letter(canvas, 8.8, 22.5, 3.8, 0xFFFFFFFF);
}

void _warning(Canvas canvas, Color _) {
  _ground(canvas, 16, 28.5, 32, 4.5);
  final sign = Path()
    ..moveTo(13.9, 4)
    ..quadraticBezierTo(16, .9, 18.1, 4)
    ..lineTo(30, 24.5)
    ..quadraticBezierTo(31.3, 27.5, 28, 27.5)
    ..lineTo(4, 27.5)
    ..quadraticBezierTo(.7, 27.5, 2, 24.5)
    ..close();
  _shape(
    canvas,
    sign,
    const [0xFFFFE98A, 0xFFF7BE1E, 0xFFFFF29A],
    stops: const [0, .5, 1],
    line: 0xFF8F5E07,
  );
  _shape(
    canvas,
    Path()
      ..moveTo(16, 4)
      ..lineTo(23, 16)
      ..quadraticBezierTo(16, 18.5, 9, 16)
      ..close(),
    const [0xCCFFFFFF, 0x26FFFFFF],
  );
  final ink = Paint()..color = const Color(0xFF3B2A05);
  canvas
    ..drawPath(_lines([14, 9.5, 18, 9.5, 17.2, 19.5, 14.8, 19.5]), ink)
    ..drawCircle(const Offset(16, 22.8), 1.8, ink);
}

void _error(Canvas canvas, Color _) {
  _ground(canvas, 16, 29, 26, 4);
  _gem(canvas, 16, 15.5, 13, _red);
  for (final side in const [-1.0, 1.0]) {
    _stroke(
      canvas,
      _lines([
        ...[16 - 5 * side, 10.5],
        ...[16 + 5 * side, 20.5],
      ], close: false),
      0xFFFFFFFF,
      3.4,
      StrokeCap.round,
    );
  }
}

void _back(Canvas canvas, Color color) {
  final ink = Paint()..color = color;
  canvas
    ..drawPath(macOsXTriangleSideways(2, 8, 7, 11), ink)
    ..drawRect(const Rect.fromLTWH(8.5, 6.5, 5, 3), ink);
}

void _forward(Canvas canvas, Color color) {
  canvas
    ..save()
    ..translate(16, 0)
    ..scale(-1, 1);
  _back(canvas, color);
  canvas.restore();
}

void _add(Canvas canvas, Color color) {
  final ink = Paint()
    ..isAntiAlias = false
    ..color = color;
  canvas
    ..drawRect(const Rect.fromLTWH(3, 7, 10, 2), ink)
    ..drawRect(const Rect.fromLTWH(7, 3, 2, 10), ink);
}

void _remove(Canvas canvas, Color color) => canvas.drawRect(
  const Rect.fromLTWH(3, 7, 10, 2),
  Paint()
    ..isAntiAlias = false
    ..color = color,
);

// Lines a pixel wide round what stands at [boxes].
void _outlines(Canvas canvas, Color color, List<Rect> boxes) {
  final ink = Paint()
    ..isAntiAlias = false
    ..color = color;
  for (final box in boxes) {
    canvas
      ..drawRect(Rect.fromLTWH(box.left, box.top, box.width, 1), ink)
      ..drawRect(Rect.fromLTWH(box.left, box.bottom - 1, box.width, 1), ink)
      ..drawRect(Rect.fromLTWH(box.left, box.top + 1, 1, box.height - 2), ink)
      ..drawRect(
        Rect.fromLTWH(box.right - 1, box.top + 1, 1, box.height - 2),
        ink,
      );
  }
}

void _pictureView(Canvas canvas, Color color) {
  final ink = Paint()
    ..isAntiAlias = false
    ..color = color;
  for (final at in const [
    Offset(3, 3),
    Offset(9, 3),
    Offset(3, 9),
    Offset(9, 9),
  ]) {
    canvas.drawRect(at & const Size(4, 4), ink);
  }
}

void _listView(Canvas canvas, Color color) {
  final ink = Paint()
    ..isAntiAlias = false
    ..color = color;
  for (var y = 3.0; y < 13; y += 3) {
    canvas
      ..drawRect(Rect.fromLTWH(2, y, 2, 1), ink)
      ..drawRect(Rect.fromLTWH(5, y, 9, 1), ink);
  }
}

void _columnView(Canvas canvas, Color color) => _outlines(canvas, color, const [
  Rect.fromLTWH(1, 3, 5, 10),
  Rect.fromLTWH(5, 3, 5, 10),
  Rect.fromLTWH(9, 3, 5, 10),
]);

void _calendar(Canvas canvas, Color _) {
  _ground(canvas, 16, 29, 28, 4);
  _shape(canvas, _box(4, 5, 24, 23.5, 1), const [
    0xFFFFFFFF,
    0xFFDDE2E9,
  ], line: 0xFF6F7785);
  _shape(
    canvas,
    _box(4, 5, 24, 7, 1),
    const [0xFFFFB0A2, 0xFFDF4434, 0xFFC4220F],
    stops: const [0, .5, 1],
    line: 0xFF8D1D12,
  );
  for (var i = 0; i < 6; i++) {
    _shape(canvas, _box(8 + i % 3 * 6, 15.5 + i ~/ 3 * 6, 4, 3.2), [
      i == 4 ? 0xFFD8392A : 0xFF9FB0C8,
      i == 4 ? 0xFFD8392A : 0xFF8CA0BC,
    ]);
  }
}

void _tasks(Canvas canvas, Color _) {
  _ground(canvas, 16, 29.5, 25, 4);
  _shape(canvas, _box(6, 5, 20, 24, 1), const [
    0xFFFFFFFF,
    0xFFDDE2E9,
  ], line: 0xFF6F7785);
  _shape(canvas, _box(11.5, 3, 9, 5, 1), const [
    0xFFF7F8FA,
    0xFFA4ABB6,
  ], line: 0xFF6F7785);
  for (final y in const [13.5, 19.5, 25.0]) {
    _stroke(canvas, _lines([15, y, 23, y], close: false), 0xFF8796AC, 1.8);
    if (y > 20) {
      _stroke(canvas, _lines([9, y, 12, y], close: false), 0xFF8796AC, 1.8);
    } else {
      _stroke(
        canvas,
        _lines([8.5, y - .5, 10.3, y + 1.5, 13.3, y - 2.5], close: false),
        0xFF1F8A2C,
        1.9,
      );
    }
  }
}

void _chat(Canvas canvas, Color _) {
  _ground(canvas, 15, 28.5, 24, 4);
  final bubble = Path()
    ..moveTo(3, 6)
    ..quadraticBezierTo(3, 4, 5, 4)
    ..lineTo(26, 4)
    ..quadraticBezierTo(28, 4, 28, 6)
    ..lineTo(28, 18)
    ..quadraticBezierTo(28, 20, 26, 20)
    ..lineTo(14.5, 20)
    ..lineTo(8, 27)
    ..lineTo(8, 20)
    ..lineTo(5, 20)
    ..quadraticBezierTo(3, 20, 3, 18)
    ..close();
  _shape(
    canvas,
    bubble,
    const [0xFFE3F1FF, 0xFFA5CCF4, 0xFF74A9E4, 0xFF9CC8F2],
    stops: const [0, .35, .5, 1],
    line: 0xFF2F5A96,
  );
  _stroke(canvas, _lines([8, 9.5, 23, 9.5], close: false), 0xFF2F5A96, 1.8);
  _stroke(canvas, _lines([8, 14, 18, 14], close: false), 0xFF2F5A96, 1.8);
}

void _people(Canvas canvas, Color color) {
  // The one behind is green.
  canvas
    ..save()
    ..translate(9.5, -.5)
    ..scale(.72);
  _ground(canvas, 16, 28.5, 28, 4);
  _shape(canvas, _shoulders(), const [
    0xFF2F7A22,
    0xFF55B534,
    0xFFD5FFA6,
  ], line: 0xFF1D5B12);
  _gem(canvas, 16, 10, 7.5, _green);
  canvas
    ..restore()
    ..save()
    ..translate(-3, 4.5)
    ..scale(.86);
  _person(canvas, color);
  canvas.restore();
}

Path _shoulders() => Path()
  ..moveTo(4, 28)
  ..quadraticBezierTo(4, 17.5, 13, 17)
  ..lineTo(19, 17)
  ..quadraticBezierTo(28, 17.5, 28, 28)
  ..close();

void _agent(Canvas canvas, Color _) {
  _ground(canvas, 16, 29, 24, 4);
  _shape(canvas, _lines([12.5, 22, 19.5, 22, 21, 26.5, 11, 26.5]), const [
    0xFF8B919A,
    0xFFD5D9DE,
  ], line: 0xFF565F6D);
  _shape(canvas, _box(8, 26, 16, 2.5, .8), const [
    0xFFF7F8FA,
    0xFFA4ABB6,
  ], line: 0xFF565F6D);
  _shape(canvas, _box(4.5, 3, 23, 19, 2.2), const [
    0xFFFFFFFF,
    0xFFD3D8DF,
    0xFFA4ABB6,
  ], line: 0xFF565F6D);
  final screen = _box(7.5, 6, 17, 12.5, 1.2);
  _shape(canvas, screen, const [0xFF7FA9EE, 0xFF1E4FB0], line: 0xFF1D3A72);
  canvas
    ..save()
    ..clipPath(screen);
  _shape(canvas, _lines([7.5, 6, 24.5, 6, 24.5, 9.5, 7.5, 14]), const [
    0x66FFFFFF,
    0x1AFFFFFF,
  ]);
  canvas.restore();
  for (final x in const [12.5, 19.5]) {
    _stroke(
      canvas,
      _lines([x, 10.3, x, 13.2], close: false),
      0xFFFFFFFF,
      2.1,
      StrokeCap.round,
    );
  }
}

void _newDocument(Canvas canvas, Color _) {
  _ground(canvas, 15, 29, 25, 4);
  _page(canvas, 5.5, 2.5, 18, 26, 6.5);
  _gem(canvas, 21.5, 22.5, 7, _green);
  _stroke(
    canvas,
    _lines([21.5, 18.6, 21.5, 26.4], close: false),
    0xFFFFFFFF,
    2.4,
  );
  _stroke(
    canvas,
    _lines([17.6, 22.5, 25.4, 22.5], close: false),
    0xFFFFFFFF,
    2.4,
  );
}

void _stop(Canvas canvas, Color _) {
  _ground(canvas, 16, 29, 26, 4);
  _gem(canvas, 16, 15.5, 13, _red);
  _shape(canvas, _box(11, 10.5, 10, 10, 1), const [0xFFFFFFFF, 0xFFF1F1F1]);
}

void _swap(Canvas canvas, Color _) {
  _shape(
    canvas,
    _lines([
      ...[4, 11.5, 18, 11.5, 18, 6.5, 27.5, 14.5],
      ...[18, 22, 18, 17.5, 4, 17.5],
    ]),
    const [0xFF9CC4F8, 0xFF2F62B8],
    line: 0xFF163A80,
  );
  _shape(
    canvas,
    _lines([
      ...[28.5, 25.5, 16, 25.5, 16, 29.5, 7.5, 22.8],
      ...[16, 16.5, 16, 20.5, 28.5, 20.5],
    ]),
    const [0xFFC4F0A6, 0xFF4BA334],
    line: 0xFF2C6D1F,
  );
}

void _done(Canvas canvas, Color _) {
  _ground(canvas, 15, 27.5, 18, 4);
  _shape(
    canvas,
    _lines([4.5, 17, 9.5, 12.8, 14, 18, 25, 5, 29.3, 8.7, 15, 27]),
    const [0xFFC9F4B2, 0xFF55B534, 0xFF2F8A1C],
    line: 0xFF246318,
    width: 1.2,
  );
}

void _help(Canvas canvas, Color _) {
  _ground(canvas, 16, 29, 26, 4);
  _gem(canvas, 16, 15.5, 13, _blue);
  _stroke(
    canvas,
    Path()
      ..moveTo(11.8, 12)
      ..quadraticBezierTo(12, 8, 16.2, 8)
      ..quadraticBezierTo(20.5, 8.1, 20.5, 11.6)
      ..quadraticBezierTo(20.5, 13.6, 18.2, 15)
      ..quadraticBezierTo(16.3, 16.2, 16.3, 18),
    0xFFFFFFFF,
    2.8,
    StrokeCap.round,
  );
  canvas.drawCircle(
    const Offset(16.3, 22.4),
    1.8,
    Paint()..color = const Color(0xFFFFFFFF),
  );
}

void _signOut(Canvas canvas, Color _) {
  _ground(canvas, 14, 29, 24, 4);
  _shape(canvas, _box(5, 4, 14, 24, 1), const [
    0xFFA9CDF5,
    0xFF3F74BD,
  ], line: 0xFF234A82);
  _shape(
    canvas,
    _lines([
      ...[13, 12.5, 21.5, 12.5, 21.5, 7.5, 30, 16.3],
      ...[21.5, 25, 21.5, 20, 13, 20],
    ]),
    const [0xFFFFE3A8, 0xFFEA8A1A],
    line: 0xFF9C5A0D,
  );
}

void _more(Canvas canvas, Color color) {
  final ink = Paint()..color = color;
  for (final x in const [3.2, 8.0, 12.8]) {
    canvas.drawCircle(Offset(x, 8), 1.6, ink);
  }
}

void _sign(Canvas canvas, List<double> points, Color color) => canvas.drawPath(
  _lines(points, close: false),
  Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.1
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = color,
);

void _close(Canvas canvas, Color color) {
  _sign(canvas, const [4, 4, 12, 12], color);
  _sign(canvas, const [12, 4, 4, 12], color);
}

void _check(Canvas canvas, Color color) =>
    _sign(canvas, const [3.5, 8.6, 6.6, 11.8, 12.5, 4.4], color);

void _previous(Canvas canvas, Color color) => canvas.drawPath(
  macOsXTriangleSideways(4, 8, 7.5, 11.5),
  Paint()..color = color,
);

void _next(Canvas canvas, Color color) {
  canvas
    ..save()
    ..translate(16, 0)
    ..scale(-1, 1);
  _previous(canvas, color);
  canvas.restore();
}
