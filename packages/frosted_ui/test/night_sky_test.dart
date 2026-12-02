import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

// Over the night sky, a fill of paint that lets the sky through (the chosen
// tab's plate on the page) blurs what is behind it as sheer glass does, so no
// star reads as a mark beside its words. On Frosted's own dawn nothing more is
// drawn.
const _bar = Key('bar');

Future<int> _blurs(WidgetTester t, FrostedBackdrop backdrop) async {
  t.view.physicalSize = const Size(390, 200);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      theme: FrostedThemeData.opal(Brightness.dark)
          .copyWith(backdrop: backdrop),
      home: FrostedScaffold(
        body: Center(
          child: FrostedTabBar(
            key: _bar,
            tabs: const [Text('Today'), Text('Week'), Text('Month')],
            selectedIndex: 1,
            onChanged: (_) {},
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
  return find
      .descendant(of: find.byKey(_bar), matching: find.byType(BackdropFilter))
      .evaluate()
      .length;
}

void main() {
  testWidgets('the night sky is softened under the chosen tab', (t) async {
    final dawn = await _blurs(t, const FrostedBackdrop.dawn());
    final night = await _blurs(t, const FrostedBackdrop.night());
    expect(night, dawn + 1);
  });
}
