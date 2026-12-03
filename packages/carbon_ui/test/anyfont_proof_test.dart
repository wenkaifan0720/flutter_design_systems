// The any-font proof: Shelf's everyday screens with the app's own face in
// place of Instrument Sans (Georgia, a serif; Courier New, a mono; Noto Sans
// JP, a Japanese face's tall metrics), set by family alone, no cap height
// given. Saved as PNGs at a ratio of 2 when CARBON_ANYFONT names the folder
// (CARBON_ANYFONT_FACES the folder holding the font files).
@Tags(['review'])
library;

// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_parts.dart';

import '../example/lib/everyday_screens.dart';
import '../example/lib/kit_gallery/kit.dart';

final String? _out = Platform.environment['CARBON_ANYFONT'];
final String? _faces = Platform.environment['CARBON_ANYFONT_FACES'];

const _families = {
  'Georgia': ['Georgia.ttf', 'Georgia Bold.ttf'],
  'Courier New': ['Courier New.ttf', 'Courier New Bold.ttf'],
  'Noto Sans JP': ['NotoSansJP-Regular.otf', 'NotoSansJP-Bold.otf'],
};

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : carbonRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
  for (final MapEntry(key: family, value: files) in _families.entries) {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File('$_faces/$f').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

void main() {
  final out = _out;
  if (out == null || out.isEmpty || _faces == null) return;
  setUpAll(_loadFonts);
  tearDown(() => kitShownTheme = null);
  for (final family in [null, ..._families.keys]) {
    for (final id in ['overview', 'add-error', 'settings']) {
      testWidgets('${family ?? 'Instrument Sans'}: $id', (tester) async {
        tester.view.physicalSize = const Size(390, 844) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        if (family != null) {
          kitShownTheme = (b) => CarbonThemeData.from(
            brightness: b,
            typeface: RawTypeface(family: family),
          );
        }
        final key = GlobalKey();
        final app = everydayScreens.firstWhere((s) => s.id == id).app;
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: app(
              Brightness.light,
              TextDirection.ltr,
              locale: const Locale('en'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final box =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = (await tester.runAsync(
          () => box.toImage(pixelRatio: 2),
        ))!;
        final png = (await tester.runAsync(
          () => image.toByteData(format: ui.ImageByteFormat.png),
        ))!;
        image.dispose();
        final name = (family ?? 'Instrument Sans').replaceAll(' ', '_');
        File('$out/${name}__$id.png')
          ..parent.createSync(recursive: true)
          ..writeAsBytesSync(png.buffer.asUint8List());
        expect(tester.takeException(), isNull);
      });
    }
  }
  // The parts in a row, as the concept's any-font sheet shows them: each face
  // set by family alone, Japanese words in the Japanese face.
  for (final family in ['Instrument Sans', ..._families.keys]) {
    testWidgets('$family: parts', (tester) async {
      tester.view.physicalSize = const Size(1100, 96) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final jp = family == 'Noto Sans JP';
      final theme = family == 'Instrument Sans'
          ? CarbonThemeData.light()
          : CarbonThemeData.from(
              brightness: Brightness.light,
              typeface: RawTypeface(family: family),
            );
      final field = TextEditingController(
        text: jp ? 'フィールドガイド' : 'Field guide',
      );
      addTearDown(field.dispose);
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: CarbonHost(
            theme: theme,
            child: RepaintBoundary(
              key: key,
              child: ColoredBox(
                color: theme.colors.background,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      CarbonButton.primary(
                        onPressed: () {},
                        icon: const CarbonIcon(CarbonIcons.arrowRight),
                        child: Text(jp ? '保存' : 'Save'),
                      ),
                      const SizedBox(width: 16),
                      CarbonButton(
                        onPressed: () {},
                        icon: const CarbonIcon(CarbonIcons.filter),
                        child: Text(jp ? '絞り込み' : 'Filter'),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 220,
                        child: CarbonTextField(controller: field),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 200,
                        child: CarbonTabBar<String>(
                          tabs: [
                            CarbonSegment(
                              value: 'o',
                              label: jp ? '未完了' : 'Open',
                            ),
                            CarbonSegment(
                              value: 't',
                              label: jp ? '今日' : 'Today',
                            ),
                          ],
                          value: 'o',
                          onChanged: (_) {},
                        ),
                      ),
                      const SizedBox(width: 16),
                      CarbonCheckbox(
                        value: true,
                        onChanged: (_) {},
                        label: Text(jp ? '請求対象' : 'Billable'),
                      ),
                      const SizedBox(width: 16),
                      CarbonChip(
                        label: Text(jp ? '今日' : 'Today'),
                        selected: true,
                        onSelected: (_) {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final box =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = (await tester.runAsync(() => box.toImage(pixelRatio: 2)))!;
      final png = (await tester.runAsync(
        () => image.toByteData(format: ui.ImageByteFormat.png),
      ))!;
      image.dispose();
      File('$out/${family.replaceAll(' ', '_')}__parts.png')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(png.buffer.asUint8List());
      expect(tester.takeException(), isNull);
    });
  }
}
