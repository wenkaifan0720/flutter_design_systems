@Tags(['alone'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/programs.dart';

// Flutter's web build without WebAssembly is too slow for glass: there it is as with Reduce Transparency, unless an app asks for it.
void main() {
  setUp(() => GlassPrograms.withoutWasm = true);
  tearDown(() => GlassPrograms.withoutWasm = false);

  late bool dense;
  Widget app({bool glass = false}) => GlassApp(
    glassWithoutWasm: glass,
    home: Center(
      child: Glass(
        child: Builder(
          builder: (context) {
            dense = GlassScope.reduceTransparencyOf(context);
            return const SizedBox(width: 200, height: 60);
          },
        ),
      ),
    ),
  );

  // In this order: shaders that are loaded stay so.
  testWidgets('glass is plain, captures nothing, and says why once', (t) async {
    final said = <String?>[], print = debugPrint;
    debugPrint = (message, {wrapWidth}) => said.add(message);
    final captures = PageLayer.captures;
    await t.pumpWidget(app());
    debugPrint = print;
    expect(t.binding.sendFramesToEngine, isTrue, reason: 'nothing to wait for');
    await t.pumpAndSettle();
    expect(dense, isTrue);
    expect(GlassPrograms.ready, isFalse);
    expect(PageLayer.captures, captures);
    expect(said.where((s) => s!.contains('--wasm')), hasLength(1));
  });

  testWidgets('an app can ask for glass all the same', (t) async {
    final captures = PageLayer.captures;
    await t.pumpWidget(app(glass: true));
    await t.pumpAndSettle();
    expect(dense, isFalse);
    expect(GlassPrograms.ready, isTrue);
    expect(PageLayer.captures, greaterThan(captures));
  });
}
