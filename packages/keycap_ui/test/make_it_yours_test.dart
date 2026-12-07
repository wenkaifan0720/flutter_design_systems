// Making Keycap yours with ui_core 2.0's ways in: motion tokens, a typeface,
// glyphs by role, an app's own tokens on the theme, and the 2.0 style slots
// on a key (its size, alignment, depth, corners, shadows, builders, cursor,
// tap target and motion).
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';

Widget _app(KeycapThemeData theme, Widget child) => KeycapApp(
  theme: theme,
  darkTheme: theme,
  home: Center(child: child),
);

@immutable
class _Brand extends RawThemeExtension<_Brand> {
  const _Brand(this.accent);
  final Color accent;

  @override
  _Brand copyWith({Color? accent}) => _Brand(accent ?? this.accent);

  @override
  _Brand lerp(_Brand? other, double t) =>
      other == null ? this : _Brand(Color.lerp(accent, other.accent, t)!);
}

KeycapCapDecoration _face(WidgetTester tester, Finder part) => tester
    .widget<KeycapCap>(
      find.descendant(of: part, matching: find.byType(KeycapCap)),
    )
    .decoration;

void main() {
  setUpAll(keycapLoadFonts);

  group('motion', () {
    test('the tokens are springs; off lands every one at once', () {
      const m = KeycapMotion.standard;
      expect(m.press, const RawMotion.spring(dampingRatio: 1, stiffness: 3000));
      expect(KeycapMotion.off.panel, RawMotion.none);
      expect(KeycapThemeData.light().motion, KeycapMotion.standard);
    });

    test('a timed token runs on ui_core\'s springs as one that settles in its time', () {
      final s = KeycapMotion.springOf(
        const RawMotion.timed(duration: Duration(milliseconds: 200)),
      );
      expect(s.dampingRatio, 1);
      expect(s.stiffness, closeTo(1102, 1));
      expect(KeycapMotion.springOf(RawMotion.none).stiffness, 1e6);
    });

    testWidgets("a key's style motion of none puts it down at once", (
      tester,
    ) async {
      Future<double> travelAfter(RawMotion? motion) async {
        await tester.pumpWidget(
          _app(
            KeycapThemeData.light(),
            KeycapButton(
              key: ValueKey(motion),
              onPressed: () {},
              style: KeycapStyle(motion: motion),
              child: const Text('Save'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final press = await tester.startGesture(
          tester.getCenter(find.byType(KeycapButton)),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        final travel = _face(tester, find.byType(KeycapButton)).travel;
        await press.up();
        await tester.pumpAndSettle();
        return travel;
      }

      final springing = await travelAfter(null);
      final atOnce = await travelAfter(RawMotion.none);
      expect(atOnce, greaterThan(springing));
      expect(atOnce, 1);
    });
  });

  group('typeface', () {
    test("Rubik is the look's own", () {
      expect(KeycapThemeData.light().textTheme.typeface, KeycapTextTheme.rubik);
      expect(KeycapTextTheme.rubik.capHeight, 0.7);
    });

    testWidgets("an app's face sets the parts' words", (tester) async {
      const inter = RawTypeface(family: 'Inter', capHeight: 0.728);
      final theme = KeycapThemeData.from(
        brightness: Brightness.light,
        typeface: inter,
      );
      expect(theme.textTheme.typeface, inter);
      await tester.pumpWidget(
        _app(theme, KeycapButton(onPressed: () {}, child: const Text('Go'))),
      );
      final words = tester.widget<RichText>(
        find.descendant(
          of: find.byType(KeycapButton),
          matching: find.byType(RichText),
        ),
      );
      expect(words.text.style?.fontFamily, contains('Inter'));
    });
  });

  group('glyphs', () {
    testWidgets("a row's chevron is the theme's", (tester) async {
      final theme = KeycapThemeData.light().copyWith(
        glyphs: KeycapThemeData.lucide.merge(
          RawGlyphs({RawGlyph.chevronEnd: (context) => const Text('>')}),
        ),
      );
      await tester.pumpWidget(
        _app(
          theme,
          SizedBox(
            width: 320,
            child: KeycapListTile(title: const Text('Inbox'), onTap: () {}),
          ),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(KeycapListTile),
          matching: find.text('>'),
        ),
        findsOneWidget,
      );
    });
  });

  group('extensions', () {
    const red = Color(0xFFE5484D), blue = Color(0xFF3E63DD);

    testWidgets("a theme carries an app's own tokens to its parts", (
      tester,
    ) async {
      Color? read;
      final theme = KeycapThemeData.light().copyWith(
        extensions: RawThemeExtensions(const [_Brand(red)]),
      );
      await tester.pumpWidget(
        _app(
          theme,
          Builder(
            builder: (context) {
              read = KeycapTheme.of(context).extension<_Brand>()?.accent;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(read, red);
    });

    test('they lerp with the theme', () {
      final a = KeycapThemeData.light().copyWith(
        extensions: RawThemeExtensions(const [_Brand(red)]),
      );
      final b = KeycapThemeData.light().copyWith(
        extensions: RawThemeExtensions(const [_Brand(blue)]),
      );
      expect(
        KeycapThemeData.lerp(a, b, 0.5).extension<_Brand>()?.accent,
        Color.lerp(red, blue, 0.5),
      );
      expect(KeycapThemeData.light().extension<_Brand>(), isNull);
    });
  });

  group('the 2.0 style slots', () {
    testWidgets('size, alignment, shadows, builders and cursor reach a key', (
      tester,
    ) async {
      const shadow = BoxShadow(color: Color(0xFFFF00FF), blurRadius: 6);
      await tester.pumpWidget(
        _app(
          KeycapThemeData.light(),
          KeycapButton(
            onPressed: () {},
            style: KeycapStyle(
              fixedSize: const WidgetStatePropertyAll(Size(220, 64)),
              alignment: AlignmentDirectional.centerStart,
              shadows: const WidgetStatePropertyAll([shadow]),
              mouseCursor: const WidgetStatePropertyAll(
                SystemMouseCursors.help,
              ),
              foregroundBuilder: (context, states, child) => Stack(
                children: [
                  child!,
                  const SizedBox.square(key: Key('front'), dimension: 4),
                ],
              ),
            ),
            child: const Text('Go'),
          ),
        ),
      );
      final cap = find.descendant(
        of: find.byType(KeycapButton),
        matching: find.byType(KeycapCap),
      );
      expect(tester.getSize(cap), const Size(220, 64));
      expect(_face(tester, find.byType(KeycapButton)).shadows, [shadow]);
      expect(find.byKey(const Key('front')), findsOneWidget);
      // The words stand at the start, not centred.
      final words = tester.getRect(
        find.descendant(of: cap, matching: find.byType(RichText)).first,
      );
      final box = tester.getRect(cap);
      expect(words.left - box.left, lessThan(box.right - words.right));

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(cap));
      addTearDown(mouse.removePointer);
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.help,
      );
    });

    testWidgets('depth, corners and glyph ink reach a key', (tester) async {
      await tester.pumpWidget(
        _app(
          KeycapThemeData.light(),
          KeycapIconButton(
            icon: const Icon(IconData(0xe145, fontFamily: 'MaterialIcons')),
            semanticLabel: 'Add',
            onPressed: () {},
            style: const KeycapStyle(
              depth: WidgetStatePropertyAll(0),
              borderRadius: WidgetStatePropertyAll(
                BorderRadius.all(Radius.circular(3)),
              ),
              iconColor: WidgetStatePropertyAll(Color(0xFF00C853)),
              tapTargetSize: Size(64, 64),
            ),
          ),
        ),
      );
      final face = _face(tester, find.byType(KeycapIconButton));
      expect(face.depth, 0);
      expect(
        face.shape,
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(3)),
        ),
      );
      // A flat key: its legend stands on the whole cap, no walls round it.
      final cap = find.descendant(
        of: find.byType(KeycapIconButton),
        matching: find.byType(KeycapCap),
      );
      final inset = tester.widget<Padding>(
        find.descendant(of: cap, matching: find.byType(Padding)).first,
      );
      expect(inset.padding, EdgeInsets.zero);
      final icon = tester.widget<RichText>(
        find.descendant(of: cap, matching: find.byType(RichText)).first,
      );
      expect(icon.text.style?.color, const Color(0xFF00C853));
      expect(
        tester.getSize(find.byType(KeycapIconButton)).width,
        greaterThanOrEqualTo(64),
      );
    });
  });

  group('styleFrom', () {
    const tones = KeycapStateTones();
    const teal = Color(0xFF2F6F4E);

    test('a press sinks the face a shade; hover and focus leave it', () {
      expect(tones.fill(teal, const {}), teal);
      expect(tones.fill(teal, const {WidgetState.hovered}), teal);
      expect(tones.fill(teal, const {WidgetState.focused}), teal);
      expect(
        tones.fill(teal, const {WidgetState.pressed}).computeLuminance(),
        lessThan(teal.computeLuminance()),
      );
      expect(tones.overlay(teal, const {WidgetState.pressed}), isNull);
    });

    test('disabled fades the face and the words', () {
      expect(
        tones.fill(teal, const {WidgetState.disabled}).a,
        closeTo(0.45, 0.01),
      );
      expect(
        tones.foreground(teal, const {WidgetState.disabled}).a,
        closeTo(0.38, 0.01),
      );
    });

    testWidgets("a styleFrom fill and ink reach the key's face", (
      tester,
    ) async {
      const white = Color(0xFFFFFFFF);
      await tester.pumpWidget(
        _app(
          KeycapThemeData.light(),
          KeycapButton(
            onPressed: () {},
            style: KeycapButton.styleFrom(fill: teal, foreground: white),
            child: const Text('Go'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final face = _face(tester, find.byType(KeycapButton));
      expect(face.top, teal);
      expect(face.legend, white);
    });
  });

  group('the case', () {
    test('untouched, the colourway is the classic', () {
      expect(
        KeycapColors.from(brightness: Brightness.light),
        KeycapColors.light,
      );
      expect(KeycapColors.from(brightness: Brightness.dark), KeycapColors.dark);
    });

    test('a ground is the case as given, its wells a step from it', () {
      const sand = Color(0xFFD5C4A1);
      final colors = KeycapColors.from(
        brightness: Brightness.light,
        background: sand,
      );
      expect(colors.background, sand);
      double tone(Color c) => RawHct.fromColor(c).tone;
      const classic = KeycapColors.light;
      expect(
        tone(colors.background) - tone(colors.well),
        closeTo(tone(classic.background) - tone(classic.well), 0.5),
      );
      expect(
        tone(colors.pageSelected) - tone(colors.page),
        closeTo(tone(classic.pageSelected) - tone(classic.page), 1),
      );
      expect(colors.alpha, classic.alpha);
      expect(
        KeycapThemeData.from(
          brightness: Brightness.light,
          background: sand,
        ).colors.background,
        sand,
      );
    });
  });

  group('entry words', () {
    testWidgets("a menu entry's labelWidget is drawn in its place", (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          KeycapThemeData.light(),
          KeycapMenu(
            entries: [
              RawMenuEntry(
                label: 'Rename',
                labelWidget: const Text.rich(
                  TextSpan(
                    text: 'Re',
                    children: [TextSpan(text: 'name')],
                  ),
                  key: Key('rich'),
                ),
                onPressed: () {},
              ),
            ],
            builder: (context, anchor) => KeycapButton(
              onPressed: anchor.toggle,
              child: const Text('More'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('rich')), findsOneWidget);
    });
  });
}
