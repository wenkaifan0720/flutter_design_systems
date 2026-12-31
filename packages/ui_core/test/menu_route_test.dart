// RawMenuRoute: Tab leaves a menu that is a route of its own.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

class _Route extends PopupRoute<void> with RawMenuRoute<void> {
  _Route(this.child, {this.tabCloses = true});

  final Widget child;

  @override
  final bool tabCloses;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => 'Close';

  @override
  Duration get transitionDuration => const Duration(milliseconds: 100);

  @override
  Widget buildPage(BuildContext context, _, _) => Center(child: child);
}

Widget _button(
  String label, {
  VoidCallback? onPressed,
  bool autofocus = false,
}) => RawButton(
  autofocus: autofocus,
  onPressed: onPressed ?? () {},
  builder: (context, _, _) => Text(label),
);

Widget _menu(bool closes) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    _button('Copy', autofocus: true),
    Builder(
      builder: (context) => _button(
        'Share',
        onPressed: () => Navigator.of(context)
            .push(_Route(_button('Mail', autofocus: true), tabCloses: closes)),
      ),
    ),
  ],
);

Future<void> _show(WidgetTester tester, {bool closes = true}) async {
  await tester.pumpWidget(
    harness(
      Builder(
        builder: (context) => Column(
          children: [
            _button('Before'),
            _button(
              'More',
              onPressed: () =>
                  Navigator.of(context)
                      .push(_Route(_menu(closes), tabCloses: closes)),
            ),
            _button('After'),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

String? _focused() {
  final element = FocusManager.instance.primaryFocus?.context as Element?;
  final texts = <String?>[];
  void visit(Element e) {
    if (e.widget case Text(:final data)) texts.add(data);
    e.visitChildren(visit);
  }

  element?.visitChildren(visit);
  return texts.length == 1 ? texts.single : null;
}

Future<void> _tab(WidgetTester tester, {LogicalKeyboardKey? held}) async {
  if (held != null) await tester.sendKeyDownEvent(held);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  if (held != null) await tester.sendKeyUpEvent(held);
  await tester.pumpAndSettle();
}

void main() {
  for (final keys in [true, false]) {
    for (final deep in [true, false]) {
      testWidgets('Tab closes ${deep ? 'a menu in a menu' : 'a menu'} opened '
          'with ${keys ? 'the keyboard' : 'a finger'} and goes on', (
        tester,
      ) async {
        Future<void> open(String label) async {
          if (keys) {
            while (_focused() != label) {
              await tester.sendKeyEvent(LogicalKeyboardKey.tab);
              await tester.pumpAndSettle();
            }
            await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          } else {
            await tester.tap(find.text(label));
          }
          await tester.pumpAndSettle();
        }

        for (final back in [false, true]) {
          await tester.pumpWidget(const SizedBox());
          await _show(tester);
          await open('More');
          expect(find.text('Copy'), findsOneWidget);
          if (deep) {
            await tester.tap(find.text('Share'));
            await tester.pumpAndSettle();
            expect(find.text('Mail'), findsOneWidget);
          }
          await _tab(tester, held: back ? LogicalKeyboardKey.shiftLeft : null);
          expect(find.text('Copy'), findsNothing);
          expect(find.text('Mail'), findsNothing);
          expect(_focused(), back ? 'More' : 'After');
        }
      });
    }
  }

  testWidgets('with tabCloses false Tab moves on inside it', (tester) async {
    await _show(tester, closes: false);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(_focused(), 'Copy');
    await _tab(tester);
    expect(_focused(), 'Share');
  });

  testWidgets('Tab with Control is not its key', (tester) async {
    await _show(tester);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await _tab(tester, held: LogicalKeyboardKey.controlLeft);
    expect(find.text('Copy'), findsOneWidget);
  });
}
