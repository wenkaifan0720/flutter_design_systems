// A value of a style that a component says it uses is seen.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'support/plain_page.dart';

const _window = Size(390, 600);
const _ink = Color(0xFF2C5C8C), _other = Color(0xFFB0306A);

Future<ByteData> _picture(WidgetTester tester) async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  return (await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & _window);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!;
  }))!;
}

/// How many points of the window are [colour].
Future<int> _count(WidgetTester tester, [Color colour = _ink]) async {
  final picture = await _picture(tester);
  var count = 0;
  for (var i = 0; i < picture.lengthInBytes; i += 4) {
    if (_colour(picture, i) == colour) count++;
  }
  return count;
}

Color _colour(ByteData picture, int i) => Color.fromARGB(
  picture.getUint8(i + 3),
  picture.getUint8(i),
  picture.getUint8(i + 1),
  picture.getUint8(i + 2),
);

/// The style of the text [words] as it is painted.
TextStyle _styleOf(WidgetTester tester, String words) =>
    tester.renderObject<RenderParagraph>(find.text(words)).text.style!;

Future<void> _show(
  WidgetTester tester,
  Widget child, [
  LacquerThemeData Function(LacquerThemeData theme)? change,
]) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = _window;
  addTearDown(tester.view.reset);
  final theme = LacquerThemeData.light();
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: lacquerPages,
      debugShowCheckedModeBanner: false,
      home: LacquerHost(
        brightness: Brightness.light,
        theme: change?.call(theme) ?? theme,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const _filled = LacquerStyle(
  backgroundColor: WidgetStatePropertyAll(_ink),
  foregroundColor: WidgetStatePropertyAll(_other),
);

void main() {
  const row = LacquerStyle(
    foregroundColor: WidgetStatePropertyAll(_ink),
    textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: 3)),
    padding: WidgetStatePropertyAll(EdgeInsets.all(30)),
  );
  final switchTile = LacquerSwitchListTile(
    title: const Text('Remind me'),
    value: true,
    onChanged: (_) {},
  );
  final checkboxTile = LacquerCheckboxListTile(
    title: const Text('Remind me'),
    value: true,
    onChanged: (_) {},
  );
  for (final (name, tile, change)
      in <(String, Widget, LacquerThemeData Function(LacquerThemeData))>[
        ('switches', switchTile, (t) => t.copyWith(switchStyle: row)),
        ('checkboxes', checkboxTile, (t) => t.copyWith(checkboxStyle: row)),
        ('both, on a switch', switchTile, (t) => t.copyWith(toggleStyle: row)),
        (
          'both, on a checkbox',
          checkboxTile,
          (t) => t.copyWith(toggleStyle: row),
        ),
      ]) {
    testWidgets('the theme\'s style of $name reaches the row of a list', (
      tester,
    ) async {
      await _show(tester, tile);
      final box = find.byWidget(tile), title = find.text('Remind me');
      Offset inset() => tester.getTopLeft(title) - tester.getTopLeft(box);
      expect(inset().dx, 14);
      await _show(tester, tile, change);
      expect(inset().dx, 30);
      final seen = _styleOf(tester, 'Remind me');
      expect((seen.color, seen.letterSpacing), (_ink, 3));
    });
  }

  testWidgets('a file drop has the border of its style, or of the theme\'s '
      'text fields', (tester) async {
    LacquerFileDrop drop([LacquerStyle? style]) => LacquerFileDrop(
      chooseLabel: const Text('Choose a file'),
      onChoose: () {},
      style: style,
    );
    const side = LacquerStyle(
      side: WidgetStatePropertyAll(BorderSide(color: _ink, width: 4)),
    );
    LacquerThemeData themed(LacquerThemeData theme) =>
        theme.copyWith(textFieldStyle: side);
    await _show(tester, drop());
    expect(await _count(tester), 0);
    await _show(tester, drop(side));
    expect(await _count(tester), greaterThan(500));
    await _show(tester, drop(), themed);
    expect(await _count(tester), greaterThan(500));
    // Its own sideColor goes before the theme's side.
    await _show(
      tester,
      drop(const LacquerStyle(sideColor: WidgetStatePropertyAll(_other))),
      themed,
    );
    expect(await _count(tester), 0);
    expect(await _count(tester, _other), greaterThan(500));
  });

  testWidgets('a select has the background and the text colour of its style', (
    tester,
  ) async {
    LacquerSelect<int> select(LacquerStyle? style) => LacquerSelect<int>(
      items: const [LacquerSelectItem(value: 0, label: Text('Fiction'))],
      value: 0,
      onChanged: (_) {},
      semanticLabel: 'Shelf',
      style: style,
    );
    await _show(tester, select(null));
    expect(await _count(tester), 0);
    await _show(tester, select(_filled));
    expect(await _count(tester), greaterThan(5000));
    expect(_styleOf(tester, 'Fiction').color, _other);
    await _show(
      tester,
      select(null),
      (theme) => theme.copyWith(selectStyle: _filled),
    );
    expect(await _count(tester), greaterThan(5000));
  });

  for (final onTap in [null, () {}]) {
    testWidgets('a row of a list has the background and the title colour of '
        'its style, ${onTap == null ? 'still' : 'to press'}', (tester) async {
      LacquerListTile tile(LacquerStyle? style) => LacquerListTile(
        title: const Text('The Great Gatsby'),
        onTap: onTap,
        style: style,
      );
      await _show(tester, tile(null));
      expect(await _count(tester), 0);
      await _show(tester, tile(_filled));
      expect(await _count(tester), greaterThan(5000));
      expect(_styleOf(tester, 'The Great Gatsby').color, _other);
      await _show(
        tester,
        tile(null),
        (theme) => theme.copyWith(listTileStyle: _filled),
      );
      expect(await _count(tester), greaterThan(5000));
    });
  }
}
