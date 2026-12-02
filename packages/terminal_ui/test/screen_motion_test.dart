// A screen's change runs the theme's motion.screen: Terminal's own fade, a
// longer one an app asks for, or a cut at zero.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

final _nav = GlobalKey<NavigatorState>();

Future<void> _push(WidgetTester tester, Duration screen) async {
  final theme = TermThemeData.dark().copyWith(
    motion: TermMotion.standard.copyWith(screen: screen),
  );
  await tester.pumpWidget(
    TermApp(
      navigatorKey: _nav,
      theme: theme,
      darkTheme: theme,
      home: const TermScreen(title: Text('runs'), body: Text('list')),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
  _nav.currentState!.push(
    TermPageRoute<void>(
      builder: (_) => const TermScreen(title: Text('run'), body: Text('log')),
    ),
  );
  await tester.pump();
}

// The new screen's opacity.
double _shown(WidgetTester tester) => tester
    .widget<Opacity>(
      find.ancestor(of: find.text('log'), matching: find.byType(Opacity)).first,
    )
    .opacity;

void main() {
  testWidgets('at zero a screen cuts in', (tester) async {
    await _push(tester, Duration.zero);
    await tester.pump();
    expect(_shown(tester), 1.0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("a longer change than Terminal's runs its length", (
    tester,
  ) async {
    await _push(tester, const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_shown(tester), lessThan(1.0));
    await tester.pump(const Duration(milliseconds: 250));
    expect(_shown(tester), 1.0);
    await tester.pumpWidget(const SizedBox());
  });
}
