// Draws every screen as a phone, 360 wide, and as a computer, 1440 wide, in light
// and dark, left to right and right to left, with text at 100 % and 200 %. The
// pictures are saved in build/screens/, one of the window and one of the whole
// page: look at them. A screen that overflows or throws fails. Words that are
// cut short or broken in two, and the controls in the order that Tab reaches
// them, are printed.
//
// Copy this file to test/screens_test.dart, list the app's screens, and run
// flutter test test/screens_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every screen by name, with sample data: long names, large figures, and each
/// state, such as loading, empty and failed, as a screen of its own. A sheet or a
/// dialog is a small widget that opens it after its first frame.
final screens = <String, Widget Function()>{
  'replace_me': () => const Center(child: Text('List your screens here')),
};

/// A phone, and a computer with a mouse and a keyboard.
const _devices = [
  (size: Size(360, 780), platform: TargetPlatform.android),
  (size: Size(1440, 900), platform: TargetPlatform.macOS),
];

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // From package:liquid_glass_design_ui.
    await loadGlass();
    await _loadFonts();
  });

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    for (final (:size, :platform) in _devices) {
      final device = TargetPlatformVariant.only(platform);
      for (final brightness in Brightness.values) {
        for (final direction in TextDirection.values) {
          for (final scale in [1.0, 2.0]) {
            final picture =
                '${name}_${size.width.round()}_${brightness.name}_'
                '${direction.name}_${scale.round()}x';
            testWidgets(picture, variant: device, (tester) async {
              tester.platformDispatcher.textScaleFactorTestValue = scale;
              addTearDown(tester.platformDispatcher.clearAllTestValues);
              _window(tester, size);
              // Otherwise a test draws a hard block for each shadow.
              debugDisableShadows = false;
              try {
                await tester.pumpWidget(_app(screen(), brightness, direction));
                await rest(tester);
                await _save(tester, picture);
                final below = _below(tester);
                if (below > 0) {
                  _window(tester, Size(size.width, size.height + below));
                  await rest(tester);
                  await _save(tester, '${picture}_whole');
                }
              } finally {
                debugDisableShadows = true;
              }
              _printCutWords(tester, picture);
            });
          }
        }
      }

      testWidgets('$name with the keyboard', variant: device, (tester) async {
        _window(tester, size);
        await tester.pumpWidget(
          _app(screen(), Brightness.light, TextDirection.ltr),
        );
        await rest(tester);
        final stops = <FocusNode>[];
        final names = <String>[];
        for (var i = 0; i < 60; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await rest(tester);
          var focus = FocusManager.instance.primaryFocus;
          if (stops.length > 1 && focus == stops.last) {
            // As a Mac, flutter_test loses Tab where one field follows another of
            // a different kind. A real Mac doesn't: go on from here.
            focus!.nextFocus();
            await rest(tester);
            focus = FocusManager.instance.primaryFocus;
          }
          if (focus == null || focus is FocusScopeNode) continue;
          if (stops.isNotEmpty && focus == stops.first) break;
          stops.add(focus);
          names.add(_nameOf(tester, focus));
        }
        debugPrint(
          '$name, ${size.width.round()} wide, Tab: ${names.join(' > ')}'
          '${names.length > 50 ? ' > …' : ''}',
        );
      });
    }
  }
}

/// The fonts of the app and of its packages, icons too. Without this a test draws
/// a box for each letter and icon.
Future<void> _loadFonts() async {
  final manifest = await rootBundle.loadString('FontManifest.json');
  final fonts = jsonDecode(manifest) as List<dynamic>;
  for (final Map<String, dynamic> font in fonts.cast()) {
    final loader = FontLoader(font['family'] as String);
    final files = font['fonts'] as List<dynamic>;
    for (final Map<String, dynamic> file in files.cast()) {
      loader.addFont(rootBundle.load(file['asset'] as String));
    }
    await loader.load();
  }

  // The words are in the device's typeface. A test has none: Flutter's Roboto
  // stands in for it, by the names of a phone's and of a Mac's.
  final flutter = Platform.resolvedExecutable
      .split(RegExp(r'bin[/\\]cache'))
      .first;
  for (final family in ['Roboto', '.AppleSystemUIFont']) {
    final font = FontLoader(family);
    for (final weight in ['Regular', 'Medium', 'Bold']) {
      font.addFont(
        File('${flutter}bin/cache/artifacts/material_fonts/Roboto-$weight.ttf')
            .readAsBytes()
            .then(ByteData.sublistView),
      );
    }
    await font.load();
  }
}

void _window(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

/// How far the longest list or page still scrolls.
double _below(WidgetTester tester) => tester
    .stateList<ScrollableState>(find.byType(Scrollable))
    .where((s) => s.axisDirection == AxisDirection.down)
    .map((s) => s.position.maxScrollExtent)
    .fold(0.0, max)
    .clamp(0, 6000)
    .ceilToDouble();

void _printCutWords(WidgetTester tester, String picture) {
  final word = RegExp(
    r'[\p{Script=Latin}\p{Script=Cyrillic}\p{Script=Greek}]{3,}',
    unicode: true,
  );
  final texts = tester.allRenderObjects.whereType<RenderParagraph>().toSet();
  for (final text in texts) {
    if (!text.hasSize) continue;
    final words = text.text.toPlainText();
    if (text.didExceedMaxLines) debugPrint('$picture: cut short: "$words"');
    double top(int at) =>
        text.getOffsetForCaret(TextPosition(offset: at), Rect.zero).dy;
    for (final m in word.allMatches(words)) {
      if ((top(m.start) - top(m.end - 1)).abs() > 1) {
        debugPrint('$picture: broken in two: "${m[0]}" in "$words"');
      }
    }
  }
}

/// What a screen reader calls the control that has the focus.
String _nameOf(WidgetTester tester, FocusNode focus) {
  final control = find.byElementPredicate((e) => e == focus.context);
  final data = tester.getSemantics(control).getSemanticsData();
  return [data.label, data.hint, data.value, data.tooltip]
      .firstWhere((words) => words.isNotEmpty, orElse: () => '(no name)')
      .split('\n')
      .first;
}

final _frame = GlobalKey();

/// The app as `main.dart` sets it up: give it the same `theme:` and `darkTheme:`.
Widget _app(Widget screen, Brightness brightness, TextDirection direction) =>
    RepaintBoundary(
      key: _frame,
      child: GlassApp(
        debugShowCheckedModeBanner: false,
        brightness: brightness,
        // Stands in for Apple's font, which a test can't load.
        textStyle: const TextStyle(fontFamily: 'Roboto'),
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: screen,
      ),
    );

// In tests of your own: what reads or writes a file, pictures and fonts too, goes
// inside tester.runAsync, or the test hangs. A list builds only what is near the
// window: scroll with tester.scrollUntilVisible before you look for a row below.

/// Lets animations end; call it after each press in tests of your own. A loading
/// sign never ends, so this stops after 3 s.
Future<void> rest(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 30 && tester.binding.hasScheduledFrame; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Reads the pictures on the screen, which a test doesn't wait for by itself.
Future<void> _loadPictures(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final image in find.byType(Image).evaluate().toList()) {
      final picture = (image.widget as Image).image;
      await precacheImage(picture, image, onError: (_, _) {});
    }
  });
  await tester.pump();
}

Future<void> _save(WidgetTester tester, String name) async {
  await _loadPictures(tester);
  await tester.runAsync(() async {
    final frame = _frame.currentContext!.findRenderObject()!;
    final image = await (frame as RenderRepaintBoundary).toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File('build/screens/$name.png')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
