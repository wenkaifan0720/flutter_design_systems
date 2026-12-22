// The lens follows the platform its field presents (RawPlatformScope), as
// the field's taps and drags do, not the device's: an iPhone drawn on a Mac
// shows it as a finger drags the caret, a Mac drawn on an iPhone shows none.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core/ui_core.dart';

/// What [Fluent2TextMagnifier.configuration] builds under a scope of [presented].
Future<Widget?> _lens(WidgetTester tester, TargetPlatform presented) async {
  final info = ValueNotifier(MagnifierInfo.empty);
  addTearDown(info.dispose);
  Widget? lens;
  await tester.pumpWidget(
    RawPlatformScope(
      platform: presented,
      child: Builder(
        builder: (context) {
          lens = Fluent2TextMagnifier.configuration.magnifierBuilder(
            context,
            MagnifierController(),
            info,
          );
          return const SizedBox();
        },
      ),
    ),
  );
  return lens;
}

void main() {
  testWidgets('an iPhone drawn on a Mac shows the lens', (tester) async {
    expect(await _lens(tester, TargetPlatform.iOS), isNotNull);
  }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));

  testWidgets('a Mac drawn on an iPhone shows none', (tester) async {
    expect(await _lens(tester, TargetPlatform.macOS), isNull);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
}
