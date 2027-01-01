// MinimalImageCropper and showMinimalImageCropper: what the page and the dialog
// give back, their controls, and the room they have on small screens.
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart' show RawImageCropper;

import 'world_checks.dart';

class _Photo extends ImageProvider<_Photo> {
  const _Photo(this.image);

  final ui.Image? image;

  @override
  Future<_Photo> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_Photo key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(
        image == null
            ? Future.error(StateError('no photo'))
            : SynchronousFuture(ImageInfo(image: image!.clone())),
      );
}

const _phone = Size(390, 844);
const _desk = Size(1280, 900);

void _window(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _app(
  Widget home, {
  Locale? locale,
  TextDirection? direction,
  double textScale = 1,
}) => MinimalApp(
  light: MinimalThemeData.standard(Brightness.light),
  brightness: Brightness.light,
  locale: locale,
  supportedLocales: RawWidgetsLocalizations.supportedLocales,
  builder: (context, app) => MediaQuery.withClampedTextScaling(
    minScaleFactor: textScale,
    maxScaleFactor: textScale,
    child: direction == null
        ? app!
        : Directionality(textDirection: direction, child: app!),
  ),
  home: home,
);

Finder _button(String label) => find.byWidgetPredicate(
  (w) => w is MinimalIconButton && w.semanticLabel == label,
);

MinimalButton _textButton(WidgetTester tester, String label) =>
    tester.widget(find.widgetWithText(MinimalButton, label));

void main() {
  late ui.Image image;
  late _Photo photo;
  setUpAll(() async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawPaint(Paint()..color = const Color(0xFF4A7A5A));
    image = await recorder.endRecording().toImage(1200, 800);
    photo = _Photo(image);
  });
  tearDownAll(() => image.dispose());

  // Opens the page; what it gives back stands in the list.
  Future<List<RawImageCrop?>> open(
    WidgetTester tester, {
    RawImageCrop? value,
    List<RawImageCropShape> shapes = const [RawImageCropShape.free()],
  }) async {
    final given = <RawImageCrop?>[];
    await tester.pumpWidget(
      _app(
        MinimalScaffold(
          body: Builder(
            builder: (context) => MinimalButton(
              onPressed: () async => given.add(
                await showMinimalImageCropper(
                  context,
                  image: photo,
                  value: value,
                  shapes: shapes,
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    return given;
  }

  for (final size in [_phone, _desk]) {
    testWidgets('${size.width.round()} wide: Done gives the part, and every '
        'other way out nothing', (tester) async {
      _window(tester, size);
      final given = await open(
        tester,
        shapes: const [RawImageCropShape.circle()],
      );
      expect(find.text('Crop image'), findsOne);
      expect(
        tester.getSize(find.byType(RawImageCropper)).width,
        size == _phone ? 390 : lessThan(600),
      );
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(
        given.single,
        const RawImageCrop(rect: Rect.fromLTWH(200, 0, 800, 800)),
      );

      for (final leave in <Future<void> Function()>[
        () => tester.tap(find.text('Cancel')),
        () => tester.tap(_button('Close')),
        if (size == _desk) () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
        () => tester.binding.handlePopRoute(),
      ]) {
        given.clear();
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        await tester.drag(find.byType(RawImageCropper), const Offset(40, 0));
        await tester.pumpAndSettle();
        await leave();
        await tester.pumpAndSettle();
        expect(find.byType(RawImageCropper), findsNothing);
        expect(given, [null]);
      }
    });
  }

  testWidgets('it turns, mirrors, straightens and takes another shape, and '
      'Reset undoes it', (tester) async {
    _window(tester, _desk);
    final given = await open(
      tester,
      shapes: const [
        RawImageCropShape.ratio(16, 9),
        RawImageCropShape.square(),
      ],
    );
    expect(_textButton(tester, 'Reset').onPressed, isNull);
    await tester.tap(find.text('Square'));
    await tester.tap(_button('Rotate left'));
    await tester.tap(_button('Mirror'));
    await tester.pumpAndSettle();
    tester
        .widget<MinimalRulerPicker>(find.byType(MinimalRulerPicker))
        .onChanged!(10);
    await tester.pumpAndSettle();
    expect(find.text('10°'), findsWidgets);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    final crop = given.single!;
    expect(crop.size.aspectRatio, closeTo(1, .01));
    expect(crop.quarterTurns.isOdd, isTrue);
    expect(crop.isMirrored, isTrue);
    expect(crop.angle.abs(), 10);

    final again = await open(tester, value: crop);
    expect(find.text('Square'), findsNothing, reason: 'nothing to choose from');
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(_textButton(tester, 'Reset').onPressed, isNull);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(
      again.single,
      const RawImageCrop(rect: Rect.fromLTWH(0, 0, 1200, 800)),
    );
  });

  testWidgets('the keyboard moves the image at once', (tester) async {
    _window(tester, _desk);
    final given = await open(
      tester,
      shapes: const [RawImageCropShape.square()],
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(given.single!.rect.left, isNot(200));
  });

  testWidgets('without the image there is nothing to take', (tester) async {
    photo = const _Photo(null);
    addTearDown(() => photo = _Photo(image));
    await open(tester);
    tester.takeException();
    expect(find.text('Try again'), findsOne);
    expect(_textButton(tester, 'Done').onPressed, isNull);
    expect(_textButton(tester, 'Reset').onPressed, isNull);
  });

  testWidgets('has room on small screens, in long words and large text', (
    tester,
  ) async {
    for (final (size, scale) in const [
      (Size(320, 568), 1.0),
      (Size(320, 568), 2.0),
      (Size(667, 375), 1.0),
      (Size(667, 375), 2.0),
      (Size(820, 1180), 2.0),
    ]) {
      _window(tester, size);
      for (final language in const ['en', 'de', 'ar']) {
        await tester.pumpWidget(
          KeyedSubtree(
            key: UniqueKey(),
            child: _app(
              locale: Locale(language),
              textScale: scale,
              Builder(
                builder: (context) => GestureDetector(
                  onTap: () => showMinimalImageCropper(
                    context,
                    image: photo,
                    shapes: const [
                      RawImageCropShape.ratio(16, 9),
                      RawImageCropShape.square(),
                      RawImageCropShape.circle(),
                      RawImageCropShape.free(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        final why = '$size, text times $scale, $language';
        expect(tester.takeException(), isNull, reason: why);
        final frame = tester.getSize(
          find
              .descendant(
                of: find.byType(RawImageCropper),
                matching: find.byType(CustomPaint),
              )
              .first,
        );
        expect(frame.shortestSide, greaterThan(100), reason: why);
      }
    }
  });

  testWidgets('in a page that scrolls it has three quarters of its width, and '
      'a turn to the left stays one in right-to-left text', (tester) async {
    _window(tester, _phone);
    RawImageCrop? crop;
    Widget page(TextDirection direction) => _app(
      direction: direction,
      MinimalScaffold(
        body: StatefulBuilder(
          builder: (context, setState) => MinimalImageCropper(
            image: photo,
            value: crop,
            onChanged: (value) => setState(() => crop = value),
            shapes: const [
              RawImageCropShape.circle(),
              RawImageCropShape.free(),
            ],
          ),
        ),
      ),
    );
    await expectMirrorsInRtl(
      tester,
      page,
      parts: [find.text('Circle'), find.text('Free')],
    );
    expect(
      tester.getCenter(_button('Rotate left')).dx,
      lessThan(tester.getCenter(_button('Mirror')).dx),
    );
    expect(crop, isNotNull);
    expect(find.text('Reset'), findsOne);
  });

  testWidgets('is found by what it says', (tester) async {
    final semantics = tester.ensureSemantics();
    _window(tester, _phone);
    await open(tester);
    expect(find.bySemanticsLabel('Crop image'), findsWidgets);
    expect(find.bySemanticsLabel('Straighten'), findsOne);
    expect(find.bySemanticsLabel('Left edge'), findsOne);
    semantics.dispose();
  });
}
