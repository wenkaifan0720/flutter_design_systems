// What a part's style reaches that its doc names: an app bar's `fill` tints
// its housing; a round key takes an app's bevelled shape (12-01: round-only
// parts default round but honour an app's shape).
import 'dart:typed_data';

import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ByteData> _bytes(WidgetTester tester, Key key) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final image = await boundary.toImage();
  final bytes = (await image.toByteData())!;
  image.dispose();
  return bytes;
}

Widget _radios(ApplianceStyle? style, Key key) => ApplianceApp(
  theme: ApplianceThemeData.light().copyWith(
    texture: ApplianceTexture.none,
    toggleStyle: style,
  ),
  home: Center(
    child: RepaintBoundary(
      key: key,
      child: ApplianceRadioGroup<int>(
        options: const [0, 1],
        value: 1,
        labelOf: (i) => 'Option $i',
        onChanged: (_) {},
      ),
    ),
  ),
);

void main() {
  testWidgets("an app bar's style fill tints its housing", (tester) async {
    const tint = Color(0xFF3366AA);
    const key = Key('bar');
    await tester.pumpWidget(
      ApplianceApp(
        theme: ApplianceThemeData.light().copyWith(
          texture: ApplianceTexture.none,
        ),
        home: const ApplianceScreen(
          topBar: RepaintBoundary(
            key: key,
            child: ApplianceAppBar(
              title: Text('Kitchen'),
              style: ApplianceStyle(
                backgroundColor: WidgetStatePropertyAll(tint),
              ),
            ),
          ),
          body: SizedBox(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bytes = (await tester.runAsync(() => _bytes(tester, key)))!;
    expect(
      Color.fromARGB(
        bytes.getUint8(3),
        bytes.getUint8(0),
        bytes.getUint8(1),
        bytes.getUint8(2),
      ),
      tint,
    );
  });

  testWidgets("a round key takes an app's bevelled shape", (tester) async {
    const key = Key('radios');
    await tester.pumpWidget(_radios(null, key));
    await tester.pumpAndSettle();
    final own = (await tester.runAsync(() => _bytes(tester, key)))!;
    await tester.pumpWidget(
      _radios(
        const ApplianceStyle(
          shape: WidgetStatePropertyAll(BeveledRectangleBorder()),
        ),
        key,
      ),
    );
    await tester.pumpAndSettle();
    final styled = (await tester.runAsync(() => _bytes(tester, key)))!;
    expect(
      styled.buffer.asUint8List(),
      isNot(equals(own.buffer.asUint8List())),
    );
  });
}
