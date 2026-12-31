import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/staged.dart';

void main() {
  final before = Staged.everywhere;
  setUp(() => Staged.everywhere = true);
  tearDown(() => Staged.everywhere = before);

  Widget words(String text) =>
      Text(text, textDirection: TextDirection.ltr, key: const ValueKey('it'));

  testWidgets('it builds its child as it is laid out, in the same frame', (
    t,
  ) async {
    await t.pumpWidget(Staged.of(words('a')), phase: EnginePhase.build);
    expect(find.text('a'), findsNothing);
    await t.pumpWidget(Staged.of(words('b')));
    expect(find.text('b'), findsOneWidget);
  });

  testWidgets('afterwards its child is rebuilt like all else', (t) async {
    await t.pumpWidget(Staged.of(words('a')));
    final element = t.element(find.byKey(const ValueKey('it')));
    await t.pumpWidget(Staged.of(words('b')), phase: EnginePhase.build);
    expect(find.text('b'), findsOneWidget);
    expect(t.element(find.byKey(const ValueKey('it'))), same(element));
  });

  testWidgets('a state in it stays as it moves, and it may go unseen', (
    t,
  ) async {
    final key = GlobalKey<EditableTextState>(), field = FocusNode();
    final words = TextEditingController(text: 'a');
    addTearDown(field.dispose);
    addTearDown(words.dispose);
    Widget page({required bool deep}) {
      final it = EditableText(
        key: key,
        controller: words,
        focusNode: field,
        style: const TextStyle(),
        cursorColor: const Color(0xFF000000),
        backgroundCursorColor: const Color(0xFF000000),
      );
      return Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: deep ? SizedBox.expand(child: Staged.of(it)) : it,
        ),
      );
    }

    await t.pumpWidget(page(deep: false));
    final state = key.currentState;
    await t.pumpWidget(page(deep: true));
    expect(key.currentState, same(state));
    await t.pumpWidget(page(deep: false));
    expect(key.currentState, same(state));
    await t.pumpWidget(Staged.of(page(deep: true)), phase: EnginePhase.build);
    await t.pumpWidget(const SizedBox());
    expect(t.takeException(), isNull);
  });

  testWidgets('a page of a route is a stage of its own', (t) async {
    // How many widgets lie between two of them, or between one and the top: what is built in one go.
    var longest = 0;
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(800, 600)),
          child: GlassHost(
            child: Navigator(
              onGenerateRoute: (_) =>
                  GlassPageRoute<void>(builder: (_) => words('page')),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    t.element(find.text('page')).visitAncestorElements((element) {
      longest++;
      return element.widget is! Staged;
    });
    expect(longest, lessThan(5));
  });

  test('only a browser has them', () {
    Staged.everywhere = before;
    expect(Staged.of(const SizedBox()), isA<SizedBox>());
  }, testOn: 'vm');
}
