// Every font that a preset's code names is on the site: in a package, whose
// pubspec lists it, or loaded with the preset. One that is in neither is no error
// for Flutter, which draws the words in its own face. And a preset sets words in
// no typeface of another one's, which wouldn't be loaded with it.
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:design_system_examples/generated/typed.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

/// The font families that the recipes of the study [package] name, each with
/// the files it is named in.
Map<String, Set<String>> named(String package) {
  final name = RegExp(
    r"""\b(?:family|fontFamily):\s*'([^'$]+)'(?:,\s*package:\s*'(\w+)')?""",
  );
  final families = <String, Set<String>>{};
  for (final file in Directory(
    '../study/$package/lib/design',
  ).listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.dart')) continue;
    for (final match in name.allMatches(file.readAsStringSync())) {
      final family = match[2] == null
          ? match[1]!
          : 'packages/${match[2]}/${match[1]}';
      (families[family] ??= {}).add(file.uri.pathSegments.last);
    }
  }
  return families;
}

/// The font families that words on the screen are set in.
Set<String> families() {
  final found = <String>{};
  void visit(RenderObject object) {
    final text = switch (object) {
      RenderParagraph(:final text) => text,
      RenderEditable(:final text?) => text,
      _ => null,
    };
    text?.visitChildren((span) {
      if (span.style?.fontFamily case final family?) found.add(family);
      return true;
    });
    object.visitChildren(visit);
  }

  for (final view in RendererBinding.instance.renderViews) {
    visit(view);
  }
  return found;
}

/// Whether text in [family] is drawn in a font of its own.
bool isDrawn(String family) {
  double width(String family) {
    final painter = TextPainter(
      text: TextSpan(
        text: 'Hamburg 0128',
        style: TextStyle(fontFamily: family, fontSize: 40),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  return width(family) != width('a family that no one has');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final json = {
    for (final MapEntry(:key, :value) in (jsonDecode(
      File('../looks.json').readAsStringSync(),
    ) as Map).entries)
      if (value['reference'] == null) key as String: value as Map,
  };
  final looks = {
    for (final MapEntry(key: id, value: look) in json.entries)
      if (named(look['package'] as String) case final families
          when families.isNotEmpty)
        id: families,
  };

  test('presets name fonts', () => expect(looks, isNotEmpty));

  for (final MapEntry(key: id, value: families) in looks.entries) {
    test('$id: the site has every font its presets name', () async {
      final listed = {
        for (final font in jsonDecode(
          await rootBundle.loadString('FontManifest.json'),
        ) as List)
          font['family'],
      };
      await fontLoaders[id]!();
      await styleFonts[id]?.loadAll();
      expect(
        {
          for (final MapEntry(key: family, value: files) in families.entries)
            if (!listed.contains(family) && !isDrawn(family)) family: files,
        },
        isEmpty,
        reason: 'not on the site, with the files that name them',
      );
    });
  }

  for (final MapEntry(key: id, value: look) in json.entries) {
    final listed = (look['styleFonts'] as Map?)?.cast<String, List>();
    if (listed == null) {
      test('$id: no fonts of its presets are left out of looks.json', () {
        expect(styleFonts[id], isNull);
      });
      continue;
    }
    test("$id: looks.json has the fonts of its presets", () {
      expect(styleFonts[id]!.files, {
        for (final MapEntry(key: style, value: fonts) in listed.entries)
          style: {for (final font in fonts) font['family']: font['file']},
      });
    });

    for (final style in (look['styles'] as Map).keys.cast<String>()) {
      testWidgets('$id: $style sets words in no typeface of another preset', (
        tester,
      ) async {
        final fonts = styleFonts[id]!.files;
        final ofPresets = {for (final files in fonts.values) ...files.keys};
        for (final place in [Place.today, Place.settings]) {
          final app = await tester.runAsync(
            () =>
                studies.openStudy(id, StintLaunch(place: place, preset: style)),
          );
          await tester.pumpWidget(app!);
          await tester.pump(const Duration(seconds: 1));
          expect(
            families().intersection(ofPresets),
            fonts[style]?.keys.toSet() ?? isEmpty,
          );
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        }
      });
    }
  }
}
