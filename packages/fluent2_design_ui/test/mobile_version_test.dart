// The phone's version: every measure is the one in Fluent UI Apple (b2be72ba)
// and Fluent UI Android (4ecb8bd4), and the platform picks between them.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderBox, RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_parts.dart';

const _ios = TargetPlatform.iOS;
const _android = TargetPlatform.android;
const _phones = TargetPlatformVariant({_ios, _android});

T _pick<T>(T ios, T android) => defaultTargetPlatform == _ios ? ios : android;

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Fluent2Device device = Fluent2Device.mobile,
  Brightness brightness = Brightness.light,
  TargetPlatform? platform,
  Size window = const Size(402, 874),
  bool loose = true,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = window;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Fluent2App(
      device: device,
      brightness: brightness,
      platform: platform,
      home: loose
          ? Align(
              alignment: Alignment.topLeft,
              child: Padding(padding: const EdgeInsets.all(16), child: child),
            )
          : child,
    ),
  );
  await tester.pumpAndSettle();
}

Fluent2ThemeData _theme(WidgetTester tester) =>
    tester.element(find.byType(Navigator).last).fluent2Theme;

TextStyle _styleOf(WidgetTester tester, String words) =>
    tester.renderObject<RenderParagraph>(find.text(words)).text.style!;

(double, double, int) _type(TextStyle s) => (
  s.fontSize!,
  (s.fontSize! * s.height!).roundToDouble(),
  s.fontWeight!.value,
);

/// The first box with a colour or a border round [inside].
BoxDecoration _boxOf(WidgetTester tester, Finder inside) => tester
    .widgetList<Container>(
      find.ancestor(of: inside, matching: find.byType(Container)),
    )
    .map((c) => c.decoration)
    .whereType<BoxDecoration>()
    .first;

void main() {
  group('Fluent2Device.adaptive', () {
    Future<Fluent2Device> at(
      WidgetTester tester,
      TargetPlatform platform,
      Size size,
    ) async {
      late Fluent2Device found;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: size),
          child: RawPlatformScope(
            platform: platform,
            child: Builder(
              builder: (context) {
                found = Fluent2Device.adaptive(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      return found;
    }

    testWidgets('is mobile on phones and tablets', (tester) async {
      for (final platform in [_ios, _android]) {
        for (final size in const [
          Size(402, 874),
          Size(874, 402),
          Size(1024, 1366),
        ]) {
          expect(await at(tester, platform, size), Fluent2Device.mobile);
        }
      }
    });

    testWidgets('is windows in an app on Windows and web in its browser', (
      tester,
    ) async {
      for (final size in const [Size(1440, 900), Size(400, 700)]) {
        expect(
          await at(tester, TargetPlatform.windows, size),
          kIsWeb ? Fluent2Device.web : Fluent2Device.windows,
        );
      }
    });

    testWidgets('is web on other computers', (tester) async {
      for (final platform in [TargetPlatform.macOS, TargetPlatform.linux]) {
        expect(
          await at(tester, platform, const Size(400, 700)),
          Fluent2Device.web,
        );
      }
    });
  });

  group('the theme', () {
    testWidgets("has the phone's text", (tester) async {
      await _pump(tester, const SizedBox());
      final t = _theme(tester);
      expect(_type(t.caption2), _pick((12, 16, 400), (12, 16, 400)));
      expect(_type(t.caption1), _pick((13, 18, 400), (13, 16, 400)));
      expect(_type(t.body1), _pick((17, 22, 400), (16, 24, 400)));
      expect(_type(t.body2), _type(t.body1));
      expect(_type(t.body1Strong), _pick((17, 22, 600), (16, 24, 600)));
      expect(_type(t.subtitle1), _pick((20, 25, 600), (20, 24, 500)));
      expect(_type(t.title2), _pick((28, 34, 700), (24, 32, 700)));
      expect(_type(t.largeTitle), _pick((34, 41, 700), (34, 44, 400)));
      expect(t.body1.fontFamily, _pick('CupertinoSystemText', 'Roboto'));
    }, variant: _phones);

    testWidgets('follows the platform given to the host', (tester) async {
      await _pump(tester, const SizedBox(), platform: _ios);
      expect(_theme(tester).body1.fontSize, 17);
      await _pump(tester, const SizedBox(), platform: _android);
      expect(_theme(tester).body1.fontSize, 16);
    });

    testWidgets("has the same sizes in the dark and in high contrast", (
      tester,
    ) async {
      await _pump(tester, const SizedBox(), brightness: Brightness.dark);
      final t = _theme(tester);
      expect(t.isDark, isTrue);
      expect(t.body1.fontSize, _pick(17, 16));
      expect(t.highContrast.body1.fontSize, _pick(17, 16));
    }, variant: _phones);

    test('goes back to the web as it was', () {
      final web = Fluent2ThemeData.lapis();
      final phone = web.copyWith(device: Fluent2Device.mobile);
      expect(phone, isNot(web));
      expect(phone.copyWith(device: Fluent2Device.web), web);
      expect(
        Fluent2ThemeData.lapis(Brightness.light, Fluent2Device.mobile).device,
        Fluent2Device.mobile,
      );
    });
  });

  group('a button', () {
    testWidgets('has its height, room, corners and text', (tester) async {
      await _pump(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final size in Fluent2ButtonSize.values)
              Fluent2Button(
                key: ValueKey(size),
                size: size,
                onPressed: () {},
                child: Text(size.name),
              ),
          ],
        ),
      );
      double height(Fluent2ButtonSize size) =>
          tester.getSize(find.byKey(ValueKey(size))).height;
      expect(height(Fluent2ButtonSize.small), 28);
      expect(height(Fluent2ButtonSize.medium), _pick(40, 36));
      expect(height(Fluent2ButtonSize.large), _pick(52, 48));
      expect(
        _type(_styleOf(tester, 'medium')),
        _pick((13, 18, 600), (14, 20, 500)),
      );
      expect(
        _type(_styleOf(tester, 'large')),
        _pick((17, 22, 600), (16, 24, 600)),
      );
      // Its own width: no least one.
      final medium = tester.getSize(
        find.byKey(const ValueKey(Fluent2ButtonSize.medium)),
      );
      expect(
        medium.width,
        closeTo(tester.getSize(find.text('medium')).width + 24, 2),
      );
      final t = _theme(tester);
      double corner(Fluent2ButtonSize size) => Fluent2ButtonMetrics.radiusOf(
        Fluent2ButtonShape.rounded,
        40,
        t,
        size,
      );
      expect(corner(Fluent2ButtonSize.small), 8);
      expect(corner(Fluent2ButtonSize.medium), _pick(8, 4));
      expect(corner(Fluent2ButtonSize.large), _pick(12, 4));
    }, variant: _phones);

    testWidgets('with an outline is in the brand colour', (tester) async {
      await _pump(
        tester,
        Fluent2Button(
          appearance: Fluent2ButtonAppearance.outline,
          onPressed: () {},
          child: const Text('Reply'),
        ),
      );
      final t = _theme(tester);
      expect(
        _styleOf(tester, 'Reply').color,
        t.colors.compoundBrandForeground1,
      );
    }, variant: _phones);
  });

  group('a text field', () {
    testWidgets('is a line under its text', (tester) async {
      await _pump(
        tester,
        const Fluent2TextField(hintText: 'Name', value: '', onChanged: _none),
      );
      final frame = find.byType(Fluent2FieldFrame);
      // 12 over and under the text, the line in it.
      expect(tester.getSize(frame).height, _pick(46, 48));
      expect(
        tester.getTopLeft(find.text('Name')).dx,
        tester.getTopLeft(frame).dx,
      );
      expect(
        _type(_styleOf(tester, 'Name')),
        _pick((17, 22, 400), (16, 24, 400)),
      );
      final t = _theme(tester);
      final line = _pick(t.colors.neutralStroke1, t.colors.neutralStroke2);
      // No sides and no fill: the line alone.
      expect(
        frame,
        paints..rect(
          rect: Rect.fromLTWH(0, _pick(45.5, 47.5), 370, .5),
          color: line,
        ),
      );
      expect(frame, isNot(paints..rrect(color: line)));
    }, variant: _phones);

    testWidgets('has the brand line while in use', (tester) async {
      await _pump(
        tester,
        const Fluent2TextField(
          hintText: 'Name',
          value: '',
          onChanged: _none,
          autofocus: true,
        ),
      );
      final thick = _pick(1.0, .5);
      final brand = _theme(tester).colors.compoundBrandStroke;
      expect(
        find.byType(Fluent2FieldFrame),
        paints..something(
          (method, arguments) =>
              method == #drawRect &&
              (arguments[1] as Paint).color.toARGB32() == brand.toARGB32() &&
              arguments[0] ==
                  Rect.fromLTWH(0, _pick(46, 48) - thick, 370, thick),
        ),
      );
    }, variant: _phones);

    testWidgets('has a small label, in the brand colour while in use', (
      tester,
    ) async {
      await _pump(
        tester,
        const Fluent2FormField(
          labelText: 'Email',
          helperText: 'We send the invite here',
          child: Fluent2TextField(value: '', onChanged: _none),
        ),
      );
      final t = _theme(tester);
      Color? label() => tester
          .renderObject<RenderParagraph>(find.text('Email', findRichText: true))
          .text
          .style
          ?.color;
      expect(
        _type(
          tester
              .renderObject<RenderParagraph>(
                find.text('Email', findRichText: true),
              )
              .text
              .style!,
        ),
        (12, 16, 400),
      );
      expect(_type(_styleOf(tester, 'We send the invite here')), (12, 16, 400));
      expect(label(), t.colors.neutralForeground2);
      // The label stands on the field's own room.
      expect(
        tester.getBottomLeft(find.text('Email', findRichText: true)).dy,
        tester.getTopLeft(find.byType(Fluent2FieldFrame)).dy,
      );
      await tester.tap(find.byType(Fluent2TextField));
      await tester.pumpAndSettle();
      expect(label(), t.colors.compoundBrandForeground1);
    }, variant: _phones);

    testWidgets('names an error in red', (tester) async {
      await _pump(
        tester,
        const Fluent2FormField(
          labelText: 'Email',
          validationMessage: 'Not an address',
          child: Fluent2TextField(value: 'x', onChanged: _none),
        ),
      );
      final t = _theme(tester);
      expect(
        tester
            .renderObject<RenderParagraph>(
              find.text('Email', findRichText: true),
            )
            .text
            .style
            ?.color,
        t.sharedColors.paletteRedForeground1,
      );
    }, variant: _phones);

    testWidgets('of several lines starts with two', (tester) async {
      await _pump(tester, const Fluent2TextArea(value: '', onChanged: _none));
      expect(
        tester.getSize(find.byType(Fluent2FieldFrame)).height,
        greaterThanOrEqualTo(_pick(2 * 22 + 24, 2 * 24 + 24)),
      );
    }, variant: _phones);

    testWidgets('lines up with a select, a date and a time', (tester) async {
      await _pump(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Fluent2TextField(value: 'Text', onChanged: _none),
            Fluent2Select<int>(
              value: 1,
              options: const [Fluent2Option(1, 'One')],
              onChanged: (_) {},
            ),
            Fluent2DatePicker(value: DateTime(2026, 11, 4), onChanged: (_) {}),
            Fluent2SpinButton(
              value: 3,
              width: double.infinity,
              onChanged: (_) {},
            ),
          ],
        ),
      );
      final frames = find.byType(Fluent2FieldFrame);
      expect(frames, findsNWidgets(4));
      for (var i = 0; i < 4; i++) {
        expect(
          tester.getSize(frames.at(i)).height,
          _pick(46, 48),
          reason: 'field $i',
        );
      }
      for (final words in ['One', 'Nov 4, 2026']) {
        expect(
          tester.getTopLeft(find.text(words)).dx,
          tester.getTopLeft(frames.first).dx,
          reason: words,
        );
      }
    }, variant: _phones);
  });

  testWidgets('a search field is a grey box', (tester) async {
    await _pump(
      tester,
      const Fluent2SearchBox(hintText: 'Search', value: '', onChanged: _none),
    );
    final frame = find.byType(Fluent2FieldFrame);
    expect(tester.getSize(frame).height, _pick(36, 40));
    final icon = tester.getRect(find.byIcon(Fluent2Icons.search));
    expect(icon.size, const Size.square(20));
    expect(icon.left - tester.getTopLeft(frame).dx, closeTo(_pick(10, 8), 1));
    final t = _theme(tester);
    expect(
      frame,
      paints..rrect(
        rrect: RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, 370, _pick(36, 40)),
          Radius.circular(_pick(10, 8)),
        ),
        color: t.colors.neutralBackground4,
      ),
    );
  }, variant: _phones);

  testWidgets('a search field out of use keeps its grey and no edge', (
    tester,
  ) async {
    await _pump(
      tester,
      const Fluent2SearchBox(hintText: 'Search', value: '', onChanged: null),
    );
    final c = _theme(tester).colors;
    final frame = find.byType(Fluent2FieldFrame);
    expect(frame, paints..rrect(color: c.neutralBackground4));
    expect(frame, isNot(paints..rrect(color: c.neutralStrokeDisabled)));
  }, variant: _phones);

  testWidgets('segments are pills', (tester) async {
    await _pump(
      tester,
      Fluent2SegmentedButton<int>(
        semanticLabel: 'View',
        segments: const [
          Fluent2ButtonSegment(0, 'Day'),
          Fluent2ButtonSegment(1, 'Week'),
        ],
        value: 0,
        onChanged: (_) {},
      ),
    );
    expect(tester.getSize(find.byType(Fluent2SegmentedButton<int>)).height, 32);
    final t = _theme(tester);
    final type = _pick((15, 20, 400), (14, 20, 400));
    expect(_type(_styleOf(tester, 'Day')), type);
    expect(_type(_styleOf(tester, 'Week')), type);
    final track = _boxOf(tester, find.byType(AnimatedAlign));
    expect(track.color, t.colors.neutralBackground4);
    expect(track.borderRadius, BorderRadius.circular(16));
  }, variant: _phones);

  testWidgets('rows have their heights', (tester) async {
    await _pump(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2ListItem(
            key: const ValueKey('one'),
            icon: const Fluent2Icon(Fluent2Icons.document),
            title: const Text('Plan'),
            onTap: () {},
          ),
          Fluent2ListItem(
            key: const ValueKey('two'),
            title: const Text('Notes'),
            subtitle: const Text('Yesterday'),
            onTap: () {},
          ),
        ],
      ),
    );
    expect(tester.getSize(find.byKey(const ValueKey('one'))).height, 48);
    expect(
      tester.getSize(find.byKey(const ValueKey('two'))).height,
      _pick(64, 68),
    );
    final icon = tester.getRect(find.byIcon(Fluent2Icons.document));
    expect(icon.left, 32);
    expect(icon.width, 24);
    expect(tester.getTopLeft(find.text('Plan')).dx - icon.right, _pick(16, 12));
    expect(
      _type(_styleOf(tester, 'Yesterday')),
      _pick((13, 18, 400), (13, 16, 400)),
    );
  }, variant: _phones);

  testWidgets('a thin line parts the rows of a group', (tester) async {
    await _pump(
      tester,
      const Fluent2ListGroup(
        children: [
          Fluent2ListItem(key: ValueKey('one'), title: Text('Plan')),
          Fluent2ListItem(key: ValueKey('two'), title: Text('Notes')),
        ],
      ),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('two'))).dy -
          tester.getBottomLeft(find.byKey(const ValueKey('one'))).dy,
      _pick(.5, 1),
    );
  }, variant: _phones);

  testWidgets('the bar at the bottom has no mark and one weight', (
    tester,
  ) async {
    await _pump(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: Fluent2NavigationBar(
          items: const [
            Fluent2NavItem(Fluent2Icon(Fluent2Icons.home), 'Home'),
            Fluent2NavItem(Fluent2Icon(Fluent2Icons.folder), 'Calendar'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
      ),
      loose: false,
    );
    expect(
      tester.getSize(find.byType(Fluent2NavigationBar)).height,
      _pick(48, 54),
    );
    expect(_type(_styleOf(tester, 'Home')), (12, 16, 400));
    expect(_type(_styleOf(tester, 'Calendar')), (12, 16, 400));
    final t = _theme(tester);
    expect(_styleOf(tester, 'Home').color, t.colors.compoundBrandForeground1);
    expect(
      tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(Fluent2NavigationBar),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .map((box) => box.border?.top.width),
      contains(.5),
    );
    expect(Fluent2NavigationBar.heightIn(20, t), _pick(68, 74));
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Container &&
            (w.decoration as BoxDecoration?)?.color ==
                t.colors.compoundBrandForeground1,
      ),
      findsNothing,
    );
  }, variant: _phones);

  testWidgets('the first page has a large, bold name', (tester) async {
    await _pump(
      tester,
      const Fluent2Scaffold(
        topBar: Fluent2AppBar(title: Text('Inbox')),
        body: SizedBox(),
      ),
      loose: false,
    );
    expect(
      _type(_styleOf(tester, 'Inbox')),
      _pick((28, 34, 700), (24, 32, 700)),
    );
    expect(tester.getSize(find.byType(Fluent2AppBar)).height, _pick(48, 56));
  }, variant: _phones);

  testWidgets('a page further in has a small one', (tester) async {
    await _pump(tester, const SizedBox(), loose: false);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).last);
    navigator.push<void>(
      Fluent2PageRoute(
        builder: (context) => const Fluent2Scaffold(
          topBar: Fluent2AppBar(title: Text('Message')),
          body: SizedBox(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      _type(_styleOf(tester, 'Message')),
      _pick((17, 22, 600), (20, 24, 500)),
    );
    expect(tester.getSize(find.byType(Fluent2AppBar)).height, _pick(44, 56));
  }, variant: _phones);

  testWidgets('a sheet and a card have corners of 12', (tester) async {
    await _pump(
      tester,
      const Fluent2SheetCard.bottom(child: SizedBox(width: 300, height: 90)),
    );
    final clip = tester.widget<ClipRRect>(
      find.descendant(
        of: find.byType(Fluent2SheetCard),
        matching: find.byType(ClipRRect),
      ),
    );
    expect(
      clip.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(12)),
    );
    // With one corner of its own the other stays.
    await _pump(
      tester,
      const Fluent2SheetCard.bottom(
        style: Fluent2Style(
          corners: WidgetStatePropertyAll(RawCorners(topEnd: RawCorner.none)),
        ),
        child: SizedBox(width: 300, height: 90),
      ),
    );
    expect(
      tester
          .widget<ClipRRect>(
            find.descendant(
              of: find.byType(Fluent2SheetCard),
              matching: find.byType(ClipRRect),
            ),
          )
          .borderRadius
          .resolve(TextDirection.ltr),
      const BorderRadius.only(topLeft: Radius.circular(12)),
    );
    final t = _theme(tester);
    expect(Fluent2Card.radiusOf(Fluent2CardSize.medium, t), 12);
    expect(Fluent2Card.radiusOf(Fluent2CardSize.small, t), 8);
  }, variant: _phones);

  testWidgets('a menu has rows from side to side', (tester) async {
    await _pump(
      tester,
      Builder(
        builder: (context) => Fluent2Button(
          onPressed: () => Fluent2Menu.show<int>(
            context,
            items: const [
              Fluent2MenuItem(0, 'Reply', icon: Fluent2Icon(Fluent2Icons.edit)),
              Fluent2MenuItem(1, 'Delete'),
            ],
          ),
          child: const Text('More'),
        ),
      ),
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    final rows = find.byType(Fluent2MenuRowSurface);
    expect(tester.getSize(rows.first).height, _pick(52, 48));
    expect(
      tester.getTopLeft(find.byIcon(Fluent2Icons.edit)).dx -
          tester.getTopLeft(rows.first).dx,
      16,
    );
    if (defaultTargetPlatform == _ios) {
      expect(tester.getSize(rows.first).width, greaterThanOrEqualTo(248));
    }
    expect(
      _type(_styleOf(tester, 'Reply')),
      _pick((17, 22, 400), (16, 24, 400)),
    );
  }, variant: _phones);

  testWidgets('a tooltip is the dark one', (tester) async {
    await _pump(tester, const Fluent2TooltipBubble(message: 'Share'));
    final t = _theme(tester);
    final bubble = tester.getSize(find.byType(Fluent2TooltipBubble));
    final words = tester.getSize(find.text('Share'));
    expect(
      _type(_styleOf(tester, 'Share')),
      _pick((15, 20, 400), (14, 20, 400)),
    );
    expect(bubble.width - words.width, closeTo(_pick(24, 16), 2));
    expect(bubble.height - words.height, closeTo(_pick(16, 24), 2));
    expect(
      _styleOf(tester, 'Share').color,
      t.colors.neutralForegroundStaticInverted,
    );
  }, variant: _phones);

  testWidgets('the chosen day is a disc in the brand colour', (tester) async {
    await _pump(
      tester,
      SizedBox(
        width: 370,
        child: Fluent2Calendar(
          value: DateTime(2026, 11, 4),
          today: DateTime(2026, 11, 12),
          onChanged: (_) {},
        ),
      ),
    );
    final t = _theme(tester);
    final chosen = _boxOf(tester, find.text('4').first);
    expect(chosen.color, t.colors.brandBackground);
    expect(
      tester.getSize(
        find
            .ancestor(
              of: find.text('4').first,
              matching: find.byType(Container),
            )
            .first,
      ),
      Size.square(_pick(38, 36)),
    );
    expect(_styleOf(tester, '12').color, t.colors.compoundBrandForeground1);
    if (defaultTargetPlatform == _ios) {
      // A row of 48.
      expect(
        tester.getCenter(find.text('12')).dy -
            tester.getCenter(find.text('5').first).dy,
        48,
      );
    }
  }, variant: _phones);

  testWidgets('a switch and a check box have their sizes', (tester) async {
    await _pump(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Fluent2Switch(value: true, semanticLabel: 'Push', onChanged: (_) {}),
          Fluent2Checkbox(value: true, semanticLabel: 'All', onChanged: (_) {}),
        ],
      ),
    );
    Finder box(Type of, Size size) => find.descendant(
      of: find.byType(of),
      matching: find.byElementPredicate(
        (e) => switch (e.renderObject) {
          final RenderBox box => box.size == size,
          _ => false,
        },
      ),
    );
    expect(
      box(Fluent2Switch, _pick(const Size(51, 31), const Size(52, 32))),
      findsWidgets,
    );
    expect(box(Fluent2Checkbox, const Size.square(20)), findsWidgets);
  }, variant: _phones);

  testWidgets("on a phone the web's design stays the web's", (tester) async {
    await _pump(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2Button(onPressed: () {}, child: const Text('Save')),
          const Fluent2TextField(value: '', onChanged: _none),
        ],
      ),
      device: Fluent2Device.web,
    );
    expect(tester.getSize(find.byType(Fluent2Button)).height, 32);
    expect(tester.getSize(find.byType(Fluent2FieldFrame)).height, 32);
    expect(_theme(tester).body1.fontSize, 14);
  }, variant: _phones);
}

void _none(String value) {}
