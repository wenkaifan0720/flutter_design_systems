// Every live specimen of the gallery builds and lays out on a phone, by day
// and by night, in both reading directions, without a throw; and at 200%
// text, no words are cut short.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

// The gallery's specimens: the example's own.
// ignore: avoid_relative_lib_imports
import '../example/lib/kit_gallery/specimens.dart';
import 'support/plain_page.dart';

Widget _app(
  Brightness brightness,
  TextDirection direction,
  Widget child, {
  double text = 1,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: keycapPages,
  debugShowCheckedModeBanner: false,
  builder: (context, app) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text)),
    child: Directionality(
      textDirection: direction,
      child: KeycapHost(brightness: brightness, child: app!),
    ),
  ),
  home: KeycapScreen(body: child),
);

/// Every run of words laid out shorter than its lines need: words a fixed
/// height cuts off as text grows.
List<String> _cut(WidgetTester tester) => [
  for (final p in tester.allRenderObjects.whereType<RenderParagraph>())
    if (p.attached && p.hasSize && p.firstChild == null)
      if (p.getDryLayout(BoxConstraints(maxWidth: p.size.width))
          case final natural when p.size.height + 0.5 < natural.height)
        '"${p.text.toPlainText()}": ${p.size.height} of ${natural.height}',
];

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      for (final MapEntry(key: row, value: part) in kitParts.entries) {
        testWidgets('$row builds (${brightness.name}, ${direction.name})', (
          tester,
        ) async {
          tester.view.physicalSize = const Size(390, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final height = kitSpecimenHeights[row];
          await tester.pumpWidget(
            _app(
              brightness,
              direction,
              Align(
                alignment: AlignmentDirectional.topStart,
                child: SizedBox(
                  height: height,
                  child: Builder(builder: part.build),
                ),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull);
          // Let springs and loops come to rest before the tree goes.
          await tester.pumpWidget(const SizedBox());
        });
      }
    }
  }

  for (final MapEntry(key: row, value: part) in kitParts.entries) {
    testWidgets('$row keeps its words whole at 200%', (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          Brightness.light,
          TextDirection.ltr,
          Align(
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(
              height: kitSpecimenHeights[row],
              child: Builder(builder: part.build),
            ),
          ),
          text: 2,
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(_cut(tester), isEmpty);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
