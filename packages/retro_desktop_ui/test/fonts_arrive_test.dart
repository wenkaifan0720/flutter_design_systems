// On the web, the font for a script the look doesn't bundle arrives after the
// first frame. A description list and tabs measure their words as they build; what reads
// RetroDesktopTheme builds again when the platform says its fonts changed, so the
// words take their width in the font that came, as a fresh layout gives them.
// RetroDesktopTheme alone does it, with no RetroDesktopApp above.
@Tags(['alone'])
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

Widget _page() => WidgetsApp(
  key: UniqueKey(),
  color: const Color(0xFF000000),
  builder: (context, _) => RetroDesktopTheme(
    data: RetroDesktopThemeData.classic(),
    child: SingleChildScrollView(child: Column(children: _parts)),
  ),
);

List<Widget> get _parts => [
  const RetroDesktopDescriptionList([
    RetroDesktopFact('Wind', 'SW 24 km/h'),
    RetroDesktopFact('Humidity', '81%'),
  ]),
  const RetroDesktopDescriptionList([
    RetroDesktopFact('Nights', '3'),
    RetroDesktopFact('Guests', '2'),
  ], leaders: true),
  RetroDesktopTabBar(
    tabs: const [Text('Today'), Text('Soon'), Text('Later')],
    counts: const ['3', '4', '5'],
    selectedIndex: 0,
    onChanged: (_) {},
    child: const SizedBox(height: 40),
  ),
];

List<Size> _sizes(WidgetTester tester) => [
  for (final box in tester.allRenderObjects.whereType<RenderBox>()) box.size,
];

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

void main() {
  // One test: a font loads once in a test's process, and here it loads after
  // the parts are laid out.
  testWidgets('a description list and tabs: a font that arrives late', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_page());
    await _settle(tester);
    final early = _sizes(tester);

    await tester.runAsync(retroDesktopLoadFonts);
    // The platform's word that its fonts changed, as the web engine sends it
    // when a fetched font is ready.
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.system.name,
      SystemChannels.system.codec.encodeMessage(<String, Object?>{
        'type': 'fontsChange',
      }),
      (_) {},
    );
    await _settle(tester);
    final late = _sizes(tester);
    expect(late, isNot(early), reason: 'the new font has other widths');

    await tester.pumpWidget(_page());
    await _settle(tester);
    expect(late, _sizes(tester), reason: 'as a fresh layout');
  });
}
