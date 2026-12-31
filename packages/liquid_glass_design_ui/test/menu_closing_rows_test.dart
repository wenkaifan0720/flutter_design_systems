import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A choice that changes the app's own rows, as Dark becomes Light once it is chosen: the menu keeps the words it had until it is gone, and has the
// new ones the next time. Looked at in every frame of its way.
void main() {
  const key = Key('button');

  for (final (name, menu) in <(String, Widget Function(_Rows rows))>[
    (
      'a GlassMenu',
      (rows) => GlassMenu(
        items: rows(),
        child: const _Button(key: key),
      ),
    ),
    (
      'a GlassContextMenu',
      (rows) => GlassContextMenu(
        items: rows(),
        child: const _Button(key: key),
      ),
    ),
    (
      'showGlassMenu',
      (rows) => Builder(
        builder: (context) => GestureDetector(
          onTap: () => showGlassMenu(context, itemBuilder: (_) => rows()),
          child: const _Button(key: key),
        ),
      ),
    ),
  ]) {
    for (final (size, mac) in const [
      (Size(402, 874), false),
      (Size(834, 1210), false),
      (Size(1200, 800), true),
    ]) {
      testWidgets(
        "$name keeps its rows as it closes, ${size.width.round()} wide${mac ? ", with a Mac's sizes" : ''}",
        (t) async {
          t.view
            ..devicePixelRatio = 1
            ..physicalSize = size;
          addTearDown(t.view.reset);
          final kind = mac ? PointerDeviceKind.mouse : PointerDeviceKind.touch;
          await t.pumpWidget(
            GlassApp(
              home: (mac ? GlassSizes.desktop : GlassSizes.touch)(
                child: Center(child: _App(menu: menu)),
              ),
            ),
          );
          Future<void> open() async {
            final at = t.getCenter(find.byKey(key));
            if (name != 'a GlassContextMenu') {
              await t.tapAt(at, kind: kind);
            } else if (mac) {
              await t.tapAt(at, kind: kind, buttons: kSecondaryButton);
            } else {
              await t.longPressAt(at);
            }
            await t.pumpAndSettle();
          }

          await open();
          await t.tap(find.text('Dark'), kind: kind);
          final seen = <(int, int)>[];
          for (var i = 0; i < 200; i++) {
            await t.pump(const Duration(milliseconds: 16));
            seen.add((
              find.text('Dark').evaluate().length,
              find.text('Light').evaluate().length,
            ));
            if (seen.last.$1 == 0 && i > 3) break;
          }
          // It is on its way for a while, with one and the same row, and then without any.
          expect(seen.length, greaterThan(10));
          expect(seen.take(seen.length - 1), everyElement((1, 0)));
          expect(seen.last, (0, 0));

          await t.pumpAndSettle();
          await open();
          expect(find.text('Light'), findsOne);
          expect(find.text('Dark'), findsNothing);
          await t.pumpWidget(const SizedBox());
          await t.pumpAndSettle();
        },
      );
    }
  }
}

typedef _Rows = List<GlassMenuItem> Function();

class _Button extends StatelessWidget {
  const _Button({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 48,
    child: ColoredBox(color: Color(0xFF606060)),
  );
}

class _App extends StatefulWidget {
  const _App({required this.menu});

  final Widget Function(_Rows rows) menu;

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  bool _dark = true;

  @override
  Widget build(BuildContext context) => widget.menu(
    () => [
      GlassMenuItem(
        label: _dark ? 'Dark' : 'Light',
        onPressed: () => setState(() => _dark = !_dark),
      ),
      GlassMenuItem(label: 'Clear', onPressed: () {}),
    ],
  );
}
