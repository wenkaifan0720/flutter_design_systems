// A screen reader hears a breadcrumb's link once, whatever its target.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

void main() {
  testWidgets('a breadcrumb\'s link says its name once', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      GlossApp(
        home: Center(
          child: GlossBreadcrumb(
            crumbs: [
              GlossCrumb(const Text('Files'), onPressed: () {}),
              const GlossCrumb(Text('Drafts')),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Files')),
      isSemantics(label: 'Files', isLink: true, hasTapAction: true),
    );
    handle.dispose();
  }, variant: TargetPlatformVariant.all());
}
