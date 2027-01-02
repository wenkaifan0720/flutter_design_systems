import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/large_sign.dart';

const _phone = Size(402, 874);

void main() {
  final did = <String>[];
  setUp(did.clear);

  // A page with a bar at the top and tabs at the foot, its text [large] times as large.
  Future<void> show(
    WidgetTester t, {
    double large = 33 / 17,
    Size size = _phone,
    bool solid = false,
    List<String> tabs = const ['Home', 'Places', 'Notes'],
    List<GlassBarItem>? trailing,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    var index = 0;
    await t.pumpWidget(
      GlassApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(large)),
          child: GlassScope(reduceTransparency: solid, child: child!),
        ),
        home: StatefulBuilder(
          builder: (context, set) => Stack(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: GlassNavigationBar(
                  title: const Text('Page'),
                  trailing: [
                    GlassButtonGroup(
                      items:
                          trailing ??
                          [
                            GlassBarItem(
                              label: const Text('Select'),
                              onPressed: () => did.add('select'),
                            ),
                          ],
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: GlassTabBar(
                  tabs: [
                    for (final name in tabs)
                      GlassTab(
                        label: name,
                        icon: const Icon(CupertinoIcons.photo),
                      ),
                  ],
                  index: index,
                  onChanged: (i) => set(() {
                    index = i;
                    did.add(tabs[i]);
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // What stands large: the words of the plate, whose middle is the screen's.
  List<String> large(WidgetTester t, [Size size = _phone]) => [
    for (final it in find.byType(RichText).evaluate())
      if (it.findAncestorWidgetOfExactType<LargeSigns>() == null &&
          it.findAncestorWidgetOfExactType<DisplayFeatureSubScreen>() != null &&
          it.findAncestorWidgetOfExactType<Icon>() == null)
        (it.widget as RichText).text.toPlainText(),
  ];

  Rect plate(WidgetTester t) => t.getRect(
    find
        .descendant(
          of: find.byType(DisplayFeatureSubScreen),
          matching: find.byType(ColoredBox),
        )
        .first,
  );

  Offset on(WidgetTester t, String name) => t.getCenter(
    find
        .descendant(of: find.byType(LargeSigns), matching: find.text(name))
        .first,
  );

  const in_ = Duration(milliseconds: 120);
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS),
      every = TargetPlatformVariant.all();

  testWidgets(
    'a finger on a tab shows it large, goes along to the next, and chooses as it lifts',
    (t) async {
      await show(t);
      final finger = await t.startGesture(on(t, 'Places'));
      await t.pump();
      await t.pump(in_);
      expect(large(t), ['Places']);
      expect(plate(t).center, const Offset(201, 437));
      expect(plate(t).width, greaterThanOrEqualTo(220));
      expect(plate(t).height, greaterThanOrEqualTo(plate(t).width));

      await finger.moveTo(on(t, 'Notes'));
      await t.pump();
      expect(large(t), ['Notes']);

      await finger.up();
      await t.pumpAndSettle();
      expect(large(t), isEmpty);
      expect(did, ['Notes']);
    },
    variant: every,
  );

  testWidgets('away from the bar it goes, and comes back', (t) async {
    await show(t);
    final at = on(t, 'Places'), finger = await t.startGesture(at);
    await t.pump();
    await t.pump(in_);
    await finger.moveTo(at - const Offset(0, 70));
    await t.pump();
    await t.pump(in_);
    await t.pump();
    expect(large(t), isEmpty);
    await finger.moveTo(at);
    await t.pump();
    await t.pump(in_);
    expect(large(t), ['Places']);
    await finger.cancel();
    await t.pumpAndSettle();
    expect(large(t), isEmpty);
  }, variant: ios);

  testWidgets('a few points off the tabs it is gone already, as on an iPhone', (
    t,
  ) async {
    await show(t);
    final row = t.getRect(
          find
              .ancestor(
                of: find.text('Places').first,
                matching: find.byType(LargeSigns),
              )
              .first,
        ),
        at = Offset(on(t, 'Places').dx, row.top + 3),
        finger = await t.startGesture(at);
    await t.pump();
    await t.pump(in_);
    expect(large(t), ['Places']);
    await finger.moveTo(at - const Offset(0, 6));
    await t.pump();
    await t.pump(in_);
    await t.pump();
    expect(large(t), isEmpty);
    await finger.up();
    await t.pumpAndSettle();
  }, variant: ios);

  testWidgets('only at the largest sizes of text, and not for a mouse', (
    t,
  ) async {
    for (final (size, kind, shows) in const [
      (23 / 17, PointerDeviceKind.touch, false),
      (28 / 17, PointerDeviceKind.touch, true),
      (53 / 17, PointerDeviceKind.stylus, true),
      (53 / 17, PointerDeviceKind.mouse, false),
    ]) {
      await show(t, large: size);
      final it = await t.startGesture(on(t, 'Places'), kind: kind);
      await t.pump();
      await t.pump(in_);
      expect(large(t), shows ? ['Places'] : isEmpty, reason: '$size $kind');
      await it.up();
      await t.pumpAndSettle();
      await t.pumpWidget(const SizedBox());
    }
  }, variant: ios);

  testWidgets(
    'a long name makes the plate wider up to 48 from the sides, then higher',
    (t) async {
      const long = 'Photographs of the moor in the morning';
      await show(t, large: 53 / 17, tabs: const ['Home', long]);
      final finger = await t.startGesture(on(t, long));
      await t.pump();
      await t.pump(in_);
      final it = plate(t);
      expect(it.width, lessThanOrEqualTo(_phone.width - 96));
      expect(it.width, greaterThan(220));
      expect(it.height, greaterThan(it.width));
      expect(it.top, greaterThan(0));
      await finger.up();
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
    variant: ios,
  );

  testWidgets('a picture fills the room, however much air its box has', (
    t,
  ) async {
    for (final drawn in const [Size(20, 10), Size(6, 12), Size(24, 24)]) {
      await show(
        t,
        trailing: [
          GlassBarItem(
            icon: SizedBox.square(
              dimension: 24,
              child: Align(
                alignment: Alignment.topLeft,
                child: ColoredBox(
                  color: const Color(0xFF000000),
                  child: SizedBox.fromSize(key: const Key('ink'), size: drawn),
                ),
              ),
            ),
            semanticLabel: 'Sign',
            onPressed: () {},
          ),
        ],
      );
      final finger = await t.startGesture(
        t.getCenter(find.byKey(const Key('ink')).first),
      );
      await t.pump();
      await t.pump(in_);
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await t.pump();
      final it = t.getRect(
        find.descendant(
          of: find.byType(DisplayFeatureSubScreen),
          matching: find.byKey(const Key('ink')),
        ),
      );
      expect(it.width, lessThan(64.5));
      expect(it.height, lessThan(60.5));
      expect(
        it.width > 63.5 || it.height > 59.5,
        isTrue,
        reason: '$drawn is $it',
      );
      expect(it.center.dx, moreOrLessEquals(201, epsilon: .5));
      await finger.up();
      await t.pumpAndSettle();
      await t.pumpWidget(const SizedBox());
    }
  }, variant: ios);

  testWidgets('a button of a bar shows its words alone in the middle', (
    t,
  ) async {
    await show(t);
    final finger = await t.startGesture(on(t, 'Select'));
    await t.pump();
    await t.pump(in_);
    expect(large(t), ['Select']);
    expect(
      find.descendant(
        of: find.byType(DisplayFeatureSubScreen),
        matching: find.byType(RepaintBoundary),
      ),
      findsNothing,
    );
    await finger.up();
    await t.pumpAndSettle();
    expect(did, ['select']);
  }, variant: ios);

  testWidgets('a button with a menu opens it as the finger lifts', (t) async {
    await show(
      t,
      trailing: [
        GlassBarItem.menu(
          icon: const Icon(CupertinoIcons.ellipsis),
          semanticLabel: 'More',
          menu: [
            GlassMenuItem(label: 'Copy', onPressed: () => did.add('copy')),
          ],
        ),
      ],
    );
    final finger = await t.startGesture(
      t.getCenter(find.byIcon(CupertinoIcons.ellipsis)),
    );
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(large(t), ['More']);
    expect(find.text('Copy'), findsNothing);
    await finger.up();
    await t.pumpAndSettle();
    expect(large(t), isEmpty);
    expect(find.text('Copy'), findsOneWidget);
  }, variant: ios);

  testWidgets(
    'at other sizes of text a finger that rests opens that menu, as before',
    (t) async {
      await show(
        t,
        large: 1,
        trailing: [
          GlassBarItem.menu(
            icon: const Icon(CupertinoIcons.ellipsis),
            semanticLabel: 'More',
            menu: [GlassMenuItem(label: 'Copy', onPressed: () {})],
          ),
        ],
      );
      final finger = await t.startGesture(
        t.getCenter(find.byIcon(CupertinoIcons.ellipsis)),
      );
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
      await finger.up();
      await t.pumpAndSettle();
    },
    variant: ios,
  );

  testWidgets(
    'a screen reader hears nothing of it, and a bar may go meanwhile',
    (t) async {
      final handle = t.ensureSemantics();
      await show(t);
      final finger = await t.startGesture(on(t, 'Places'));
      await t.pump();
      await t.pump(in_);
      expect(large(t), ['Places']);
      expect(find.semantics.byLabel(RegExp('Places')), findsOne);
      await t.pumpWidget(const GlassApp(home: SizedBox()));
      await t.pumpAndSettle();
      expect(large(t), isEmpty);
      await finger.up();
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      handle.dispose();
    },
    variant: ios,
  );

  testWidgets('with Reduce Transparency nothing behind it shows', (t) async {
    for (final solid in [false, true]) {
      await show(t, solid: solid);
      final finger = await t.startGesture(on(t, 'Places'));
      await t.pump();
      await t.pump(in_);
      expect(
        find.descendant(
          of: find.byType(DisplayFeatureSubScreen),
          matching: find.byType(BackdropFilter),
        ),
        solid ? findsNothing : findsOneWidget,
      );
      await finger.up();
      await t.pumpAndSettle();
      await t.pumpWidget(const SizedBox());
    }
  }, variant: ios);

  testWidgets("the names of an iPad's strip grow, and have none", (t) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(834, 1210);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(33 / 17)),
          child: child!,
        ),
        home: Align(
          alignment: Alignment.topCenter,
          child: GlassTabBar.strip(
            tabs: [
              for (final name in ['Home', 'Places'])
                GlassTab(label: name, icon: const Icon(CupertinoIcons.photo)),
            ],
            index: 0,
            onChanged: (_) => did.add('tab'),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final finger = await t.startGesture(
      t.getCenter(find.text('Places').hitTestable().first),
    );
    await t.pump();
    await t.pump(in_);
    expect(large(t), isEmpty);
    await finger.up();
    await t.pumpAndSettle();
    expect(did, ['tab']);
  }, variant: ios);
}
