import 'dart:io';
import 'dart:ui' as ui;

import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final GlobalKey _shot = GlobalKey();

/// Sets the text in Roboto, from the Flutter SDK, under the name each platform's
/// own typeface has: words are as wide as they are in an app. Without it a letter
/// is as wide as it is high.
Future<void> loadFonts() async {
  final sdk = Platform.environment['FLUTTER_ROOT'];
  if (sdk == null) return;
  final files = [
    for (final weight in ['Regular', 'Medium', 'Bold'])
      File('$sdk/bin/cache/artifacts/material_fonts/Roboto-$weight.ttf'),
  ];
  for (final family in [
    'Roboto',
    '.AppleSystemUIFont',
    'CupertinoSystemText',
  ]) {
    final loader = FontLoader(family);
    for (final file in files.where((file) => file.existsSync())) {
      loader.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
    await loader.load();
  }
}

/// Shows [child] alone on a page.
Future<void> show(
  WidgetTester tester,
  Widget child, {
  AntThemeData? theme,
  double scale = 1,
  double width = 360,
  TextDirection direction = TextDirection.ltr,
  bool settle = true,
}) async {
  await tester.pumpWidget(
    AntApp(
      debugShowCheckedModeBanner: false,
      theme: theme ?? AntThemeData.light(),
      builder: (context, page) => MediaQuery.withClampedTextScaling(
        minScaleFactor: scale,
        maxScaleFactor: scale,
        child: Directionality(textDirection: direction, child: page!),
      ),
      home: SingleChildScrollView(
        child: Center(
          child: RepaintBoundary(
            key: _shot,
            child: SizedBox(
              width: width,
              child: Center(heightFactor: 1, child: child),
            ),
          ),
        ),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

/// The colour of what [show] shows at [place], in the window's coordinates.
Future<Color> pixel(WidgetTester tester, Offset place) async {
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final at = box.globalToLocal(place);
  return (await tester.runAsync(() async {
    final image = await box.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final i = (at.dy.floor() * image.width + at.dx.floor()) * 4;
    image.dispose();
    return Color.fromARGB(
      bytes!.getUint8(i + 3),
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
  }))!;
}

/// Builds [parts] in both sets of sizes, light and dark, from both sides, at
/// the usual and at twice the text size, on a wide and a narrow place: none
/// overflows and none throws.
void buildsEverywhere(Map<String, Widget Function()> parts) {
  for (final MapEntry(key: name, value: build) in parts.entries) {
    for (final form in AntDevice.values) {
      testWidgets('$name builds everywhere, ${form.name}', (tester) async {
        for (final theme in [
          AntThemeData.light(device: form),
          AntThemeData.dark(device: form),
          AntThemeData.light(device: form, density: AntDensity.compact),
        ]) {
          await show(tester, build(), theme: theme, settle: false);
          await tester.pump(const Duration(milliseconds: 400));
          expect(tester.takeException(), isNull, reason: '$name at rest');
        }
        for (final direction in TextDirection.values) {
          for (final (scale, width) in const [(2.0, 360.0), (2.0, 280.0)]) {
            await show(
              tester,
              build(),
              theme: AntThemeData.light(device: form),
              scale: scale,
              width: width,
              direction: direction,
              settle: false,
            );
            await tester.pump(const Duration(milliseconds: 400));
            expect(
              tester.takeException(),
              isNull,
              reason: '$name, $direction, $scale in $width',
            );
          }
        }
      });
    }
  }
}
