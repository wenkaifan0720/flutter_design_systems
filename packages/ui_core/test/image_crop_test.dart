import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/crop_view.dart';
import 'package:ui_core/ui_core.dart';

// 48 by 32: red and green above, blue and yellow below.
final Uint8List _jpeg = base64Decode(
  '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAMCAgICAgMCAgIDAwMDBAYEBAQEBAgGBgUGCQgK'
  'CgkICQkKDA8MCgsOCwkJDRENDg8QEBEQCgwSExIQEw8QEBD/2wBDAQMDAwQDBAgEBAgQCwkL'
  'EBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBD/wAAR'
  'CAAgADADAREAAhEBAxEB/8QAFgABAQEAAAAAAAAAAAAAAAAAAAcJ/8QAFBABAAAAAAAAAAAA'
  'AAAAAAAAAP/EABgBAQEBAQEAAAAAAAAAAAAAAAAJCAIH/8QAFBEBAAAAAAAAAAAAAAAAAAAA'
  'AP/aAAwDAQACEQMRAD8AiTypv0ABTXSL4ACZOVoAAFNdIvgAI0pQ9bAAaiodNKgAMulxWagA'
  'GoqHTSoAD//Z',
);

const _red = Color(0xFFDC1E1E), _green = Color(0xFF1EAA3C);
const _blue = Color(0xFF2846DC), _yellow = Color(0xFFF0D228);

// The same file with a note of how the camera was held, from 1 to 8.
Uint8List _held(int orientation) => Uint8List.fromList([
  ..._jpeg.take(2),
  0xFF, 0xE1, 0, 34, // APP1
  ...ascii.encode('Exif'), 0, 0,
  ...ascii.encode('MM'), 0, 42, 0, 0, 0, 8,
  0, 1, // one entry: the orientation, one short number
  0x01, 0x12, 0, 3, 0, 0, 0, 1, 0, orientation, 0, 0,
  0, 0, 0, 0,
  ..._jpeg.skip(2),
]);

void _expectColor(ui.Image image, ByteData bytes, Offset at, Color color) {
  final i = (at.dy.floor() * image.width + at.dx.floor()) * 4;
  final found = Color.fromARGB(
    bytes.getUint8(i + 3),
    bytes.getUint8(i),
    bytes.getUint8(i + 1),
    bytes.getUint8(i + 2),
  );
  int off(double a, double b) => ((a - b).abs() * 255).round();
  expect(
    math.max(
      math.max(off(found.r, color.r), off(found.g, color.g)),
      math.max(off(found.b, color.b), off(found.a, color.a)),
    ),
    lessThan(12),
    reason: '$found at $at of ${image.width} x ${image.height}, not $color',
  );
}

// The colours in the four quarters, in reading order.
Future<void> _expectQuarters(ui.Image image, List<Color> colors) async {
  final bytes = (await image.toByteData())!;
  final w = image.width / 4, h = image.height / 4;
  for (final (i, color) in colors.indexed) {
    _expectColor(
      image,
      bytes,
      Offset(i.isEven ? w : w * 3, i < 2 ? h : h * 3),
      color,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final photo = MemoryImage(_jpeg);
  const whole = RawImageCrop(rect: Rect.fromLTWH(0, 0, 48, 32));

  group('a crop', () {
    test('is equal by its content and goes to JSON and back', () {
      const crop = RawImageCrop(
        rect: Rect.fromLTWH(10, 20, 300, 200),
        angle: -3.5,
        quarterTurns: 1,
        isMirrored: true,
      );
      final json = jsonEncode(crop.toJson());
      expect(
        json,
        '{"left":10,"top":20,"width":300,"height":200,"angle":-3.5,'
        '"quarterTurns":1,"isMirrored":true}',
      );
      expect(RawImageCrop.fromJson(jsonDecode(json)), crop);
      expect(RawImageCrop.fromJson(jsonDecode(json)).hashCode, crop.hashCode);
      expect(crop.size, const Size(200, 300));
      expect(whole.toJson().keys, ['left', 'top', 'width', 'height']);
      expect(whole.size, const Size(48, 32));
    });

    test('is null for JSON that is something else', () {
      final good = whole.toJson();
      for (final json in [
        null,
        'left',
        <Object?>[],
        {...good}..remove('width'),
        {...good, 'width': 0},
        {...good, 'left': 'a'},
        {...good, 'angle': 46},
        {...good, 'quarterTurns': 4},
        {...good, 'quarterTurns': 1.5},
        {...good, 'top': double.nan},
      ]) {
        expect(RawImageCrop.fromJson(json), isNull, reason: '$json');
      }
      expect(RawImageCrop.fromJson(good), whole);
    });
  });

  group('the cut image', () {
    test('has the part, turned and then mirrored', () async {
      final quarters = <(int, bool), List<Color>>{
        (0, false): [_red, _green, _blue, _yellow],
        (1, false): [_blue, _red, _yellow, _green],
        (2, false): [_yellow, _blue, _green, _red],
        (3, false): [_green, _yellow, _red, _blue],
        (0, true): [_green, _red, _yellow, _blue],
        (1, true): [_red, _blue, _green, _yellow],
      };
      for (final MapEntry(key: (turns, mirrored), value: colors)
          in quarters.entries) {
        final cut = await RawImageCrop(
          rect: whole.rect,
          quarterTurns: turns,
          isMirrored: mirrored,
        ).toImage(photo, width: 100);
        expect(
          Size(cut.width.toDouble(), cut.height.toDouble()),
          turns.isOdd ? const Size(32, 48) : const Size(48, 32),
        );
        await _expectQuarters(cut, colors);
        cut.dispose();
      }
      final green = await const RawImageCrop(rect: Rect.fromLTWH(26, 2, 20, 12))
          .toImage(photo, width: 20);
      await _expectQuarters(green, [_green, _green, _green, _green]);
      green.dispose();
    });

    test(
      'is at most as wide as asked and never larger than the part',
      () async {
        for (final (width, size) in [
          (24, const Size(24, 16)),
          (48, const Size(48, 32)),
          (480, const Size(48, 32)),
          (1, const Size(1, 1)),
        ]) {
          final cut = await whole.toImage(photo, width: width);
          expect(Size(cut.width.toDouble(), cut.height.toDouble()), size);
          cut.dispose();
        }
      },
    );

    test('has no see-through edge, also of a turned image', () async {
      for (final crop in [
        whole,
        const RawImageCrop(rect: Rect.fromLTWH(8, 4, 32, 21), angle: 7),
      ]) {
        final cut = await crop.toImage(photo, width: 48);
        final bytes = (await cut.toByteData())!;
        for (var i = 3; i < bytes.lengthInBytes; i += 4) {
          expect(bytes.getUint8(i), 255, reason: 'pixel ${i ~/ 4} of $crop');
        }
        cut.dispose();
      }
    });

    test('is cut as people see it, however the camera was held', () async {
      for (var orientation = 1; orientation <= 8; orientation++) {
        final image = MemoryImage(_held(orientation));
        final isUpright = orientation <= 4;
        final crop = RawImageCrop(
          rect: Rect.fromLTWH(0, 0, isUpright ? 48 : 32, isUpright ? 32 : 48),
        );
        final cut = await crop.toImage(image, width: 48);
        await _expectQuarters(cut, switch (orientation) {
          1 => [_red, _green, _blue, _yellow],
          2 => [_green, _red, _yellow, _blue],
          3 => [_yellow, _blue, _green, _red],
          4 => [_blue, _yellow, _red, _green],
          5 => [_red, _blue, _green, _yellow],
          6 => [_blue, _red, _yellow, _green],
          7 => [_yellow, _green, _blue, _red],
          _ => [_green, _yellow, _red, _blue],
        });
        cut.dispose();
      }
    });

    test('of an image that can\'t be read fails, and again when it is asked '
        'again', () async {
      final broken = MemoryImage(Uint8List.fromList([1, 2, 3]));
      for (var i = 0; i < 2; i++) {
        await expectLater(whole.toImage(broken, width: 10), throwsA(anything));
      }
    });
  });

  testWidgets('RawCroppedImage shows the part in any Image', (tester) async {
    const crop = RawImageCrop(rect: Rect.fromLTWH(24, 0, 24, 16));
    final image = RawCroppedImage(photo, crop, width: 12);
    expect(image, RawCroppedImage(photo, crop, width: 12));
    expect(image, isNot(RawCroppedImage(photo, crop, width: 24)));
    await tester.runAsync(() async {
      await tester.pumpWidget(Center(child: Image(image: image)));
      await precacheImage(image, tester.element(find.byType(Image)));
    });
    await tester.pump();
    final shown = tester.widget<RawImage>(find.byType(RawImage)).image!;
    expect((shown.width, shown.height), (12, 8));
    // One for both, in the cache.
    final cache = PaintingBinding.instance.imageCache;
    final key = await image.obtainKey(ImageConfiguration.empty);
    expect(cache.containsKey(key), isTrue);
    expect(
      await RawCroppedImage(
        photo,
        crop,
        width: 12,
      ).obtainKey(ImageConfiguration.empty),
      key,
    );
    cache
      ..clear()
      ..clearLiveImages();
  });

  test('a shape has the name of its kind, or its own', () {
    final english = RawWidgetsLocalizations.forLocale(const Locale('en'));
    final german = RawWidgetsLocalizations.forLocale(const Locale('de'));
    expect(
      [
        const RawImageCropShape.free(),
        const RawImageCropShape.square(),
        const RawImageCropShape.circle(),
        const RawImageCropShape.ratio(16, 9),
        const RawImageCropShape.ratio(1.91, 1),
        const RawImageCropShape.ratio(3, 1, label: 'Cover'),
      ].map((shape) => shape.labelOf(english)),
      ['Free', 'Square', 'Circle', '16:9', '1.91:1', 'Cover'],
    );
    expect(const RawImageCropShape.square().labelOf(german), 'Quadrat');
    expect(const RawImageCropShape.free().aspectRatio, isNull);
    expect(const RawImageCropShape.ratio(16, 9).aspectRatio, 16 / 9);
  });

  test('a part in whole pixels is in the image, however it is turned', () {
    final random = math.Random(7);
    for (var i = 0; i < 4000; i++) {
      final size = Size(
        20.0 + random.nextInt(4000),
        20.0 + random.nextInt(4000),
      );
      final angle = random.nextBool() ? 0.0 : random.nextDouble() * 90 - 45;
      final room = CropRoom(size, angle);
      var part = Size(1 + random.nextDouble() * 3, 1 + random.nextDouble() * 3);
      part = part * room.growth(part) * (.1 + random.nextDouble() * .9);
      final center = room.hold(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        part,
      );
      expect(room.has(center, part), isTrue);
      final rect = room.whole(center, part);
      for (final side in [rect.left, rect.top, rect.width, rect.height]) {
        expect(side, side.roundToDouble());
      }
      expect(rect.isEmpty, isFalse);
      if (part.shortestSide < 8) continue;
      // Each corner, turned back into the image.
      final a = -angle * math.pi / 180;
      for (final corner in [
        rect.topLeft,
        rect.topRight,
        rect.bottomLeft,
        rect.bottomRight,
      ]) {
        final d = corner - rect.center;
        final at =
            rect.center +
            Offset(
              d.dx * math.cos(a) - d.dy * math.sin(a),
              d.dx * math.sin(a) + d.dy * math.cos(a),
            );
        expect(at.dx, inInclusiveRange(-.01, size.width + .01));
        expect(at.dy, inInclusiveRange(-.01, size.height + .01));
      }
      expect((rect.width - part.width).abs(), lessThan(5));
    }
  });
}
