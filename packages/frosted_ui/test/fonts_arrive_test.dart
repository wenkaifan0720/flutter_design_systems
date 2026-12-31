// On the web, the font for a script the look doesn't bundle arrives after the
// first frame. A week strip and a badge measure their words as they build; what reads
// FrostedTheme builds again when the platform says its fonts changed, so the
// words take their width in the font that came, as a fresh layout gives them.
// FrostedTheme alone does it, with no FrostedApp above.
@Tags(['alone'])
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

Widget _page() => WidgetsApp(
  key: UniqueKey(),
  color: const Color(0xFF000000),
  builder: (context, _) => FrostedTheme(
    data: FrostedThemeData.opal(),
    child: SingleChildScrollView(child: Column(children: _parts)),
  ),
);

List<Widget> get _parts => [
  FrostedWeekStrip(
    start: DateTime(2026, 10, 26),
    days: const [
      FrostedDayStatus.complete,
      FrostedDayStatus.complete,
      FrostedDayStatus.missed,
      FrostedDayStatus.current,
      FrostedDayStatus.upcoming,
      FrostedDayStatus.upcoming,
      FrostedDayStatus.upcoming,
    ],
    onChanged: (_) {},
  ),
  const FrostedBadge(128, child: SizedBox.square(dimension: 24)),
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
  testWidgets('a week strip and a badge: a font that arrives late', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_page());
    await _settle(tester);
    final early = _sizes(tester);

    await tester.runAsync(frostedLoadFonts);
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
