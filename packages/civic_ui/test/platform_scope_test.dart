// CivicHost(platform:) and CivicApp(platform:) put ui_core's RawPlatformScope
// round the app: Civic's parts behave as that platform's do, whatever device
// the app runs on (a preview drawing an iPhone on a Mac, a test). Without
// one, they follow the device.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _field = ValueKey('field');

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  final _controller = TextEditingController(text: 'Zone A');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      CivicTextField(
        key: _field,
        labelText: 'Permit zone',
        controller: _controller,
      ),
      CivicButton(
        onPressed: () => Navigator.of(context).push(
          CivicPageRoute<void>(
            builder: (_) => const Center(child: Text('Second')),
          ),
        ),
        child: const Text('Open'),
      ),
    ],
  );
}

// Whether the field's magnifier builder gives a lens at the field.
bool _lens(WidgetTester tester) {
  final context = tester.element(find.byType(EditableText));
  final controller = MagnifierController();
  final info = ValueNotifier(MagnifierInfo.empty);
  addTearDown(info.dispose);
  return CivicTextMagnifier.configuration.magnifierBuilder(
        context,
        controller,
        info,
      ) !=
      null;
}

void main() {
  testWidgets('given iOS on an Android device, the parts behave as on iOS', (
    tester,
  ) async {
    await tester.pumpWidget(
      const CivicApp(platform: TargetPlatform.iOS, home: _Home()),
    );
    final list = tester.element(find.byType(Scrollable).first);
    expect(RawPlatformScope.of(list), TargetPlatform.iOS);
    expect(
      ScrollConfiguration.of(list).getScrollPhysics(list),
      isA<BouncingScrollPhysics>(),
    );
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).selectionControls,
      same(CivicTextSelectionControls.forPlatform(TargetPlatform.iOS)),
    );
    expect(_lens(tester), isTrue);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
    // iOS's swipe back from the screen's leading edge.
    await tester.dragFrom(const Offset(4, 300), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('given macOS on a phone, a field has no touch handles and the '
      'list shows its bar', (tester) async {
    await tester.pumpWidget(
      const CivicApp(platform: TargetPlatform.macOS, home: _Home()),
    );
    final list = tester.element(find.byType(Scrollable).first);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).selectionControls,
      isNot(same(CivicTextSelectionControls.touch)),
    );
    expect(RawPlatformScope.of(list), TargetPlatform.macOS);
    expect(_lens(tester), isFalse);
    expect(find.byType(RawScrollbar), findsWidgets);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('given none, they follow the device', (tester) async {
    await tester.pumpWidget(const CivicApp(home: _Home()));
    final list = tester.element(find.byType(Scrollable).first);
    expect(RawPlatformScope.maybeOf(list), isNull);
    expect(
      ScrollConfiguration.of(list).getScrollPhysics(list),
      isNot(isA<BouncingScrollPhysics>()),
    );
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).selectionControls,
      same(CivicTextSelectionControls.touch),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(4, 300), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
