import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/desk_menu.dart' show DeskMenu;

// Counts how often it was made anew, and shows the device at its place.
class _Seen extends StatefulWidget {
  const _Seen();

  @override
  State<_Seen> createState() => _SeenState();
}

class _SeenState extends State<_Seen> {
  static int made = 0;

  @override
  void initState() {
    super.initState();
    made++;
  }

  @override
  Widget build(BuildContext context) {
    final device = GlassDevice.of(context);
    // The old question has the same answer everywhere.
    expect(GlassSizes.isDesktopOf(context), device == GlassDevice.desktop);
    return Text(device.name);
  }
}

class _Popover extends StatefulWidget {
  const _Popover({required this.content});

  final Widget content;

  @override
  State<_Popover> createState() => _PopoverState();
}

class _PopoverState extends State<_Popover> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => GlassPopover(
    open: _open,
    onOpenChanged: (open) => setState(() => _open = open),
    content: (_) => widget.content,
    child: GestureDetector(
      onTap: () => setState(() => _open = true),
      child: const Text('Open'),
    ),
  );
}

void main() {
  void on(
    String what,
    TargetPlatform platform,
    Future<void> Function(WidgetTester tester) body,
  ) => testWidgets(what, body, variant: TargetPlatformVariant.only(platform));

  Widget app({GlassDevice? device, Widget child = const _Seen()}) => GlassApp(
    device: device,
    home: Center(child: child),
  );

  on('an app has the device it is given, and without one its own', .macOS, (
    tester,
  ) async {
    _SeenState.made = 0;
    await tester.pumpWidget(app());
    expect(find.text('desktop'), findsOneWidget);
    await tester.pumpWidget(app(device: .mobile));
    expect(find.text('mobile'), findsOneWidget);
    await tester.pumpWidget(app());
    expect(find.text('desktop'), findsOneWidget);
    expect(_SeenState.made, 1, reason: 'the page is kept');
  });

  on('a phone can have a Mac\'s', .iOS, (tester) async {
    await tester.pumpWidget(app(device: .desktop));
    expect(find.text('desktop'), findsOneWidget);
  });

  on('a part has its own, and without one the app\'s', .macOS, (tester) async {
    Widget part(GlassDevice? device) => app(
      device: .mobile,
      child: GlassDeviceScope(device: device, child: const _Seen()),
    );
    await tester.pumpWidget(part(.desktop));
    expect(find.text('desktop'), findsOneWidget);
    await tester.pumpWidget(part(null));
    expect(find.text('mobile'), findsOneWidget);
  });

  on('the old names choose as before, in either order', .macOS, (tester) async {
    await tester.pumpWidget(
      app(
        device: .desktop,
        child: const GlassSizes.touch(child: _Seen()),
      ),
    );
    expect(find.text('mobile'), findsOneWidget);
    await tester.pumpWidget(
      const GlassSizes.touch(child: GlassApp(home: _Seen())),
    );
    expect(find.text('mobile'), findsOneWidget);
    await tester.pumpWidget(
      const GlassSizes.touch(
        child: GlassApp(device: .desktop, home: _Seen()),
      ),
    );
    expect(find.text('desktop'), findsOneWidget);
  });

  const icon = SizedBox.square(key: ValueKey('inside'), dimension: 16);
  Widget opens(void Function(BuildContext context) open) => Builder(
    builder: (context) =>
        GestureDetector(onTap: () => open(context), child: const Text('Open')),
  );
  Widget drawn(BuildContext context) => const SizedBox.expand();
  for (final MapEntry(key: what, value: part) in {
    'an alert': opens(
      (context) => showGlassAlert(
        context,
        title: 'Delete this walk?',
        content: icon,
        actions: const [GlassAlertAction(label: 'OK', onPressed: null)],
      ),
    ),
    'a sheet': opens(
      (context) => showGlassSheet<void>(context, builder: (_) => icon),
    ),
    'a menu a function shows': opens(
      (context) => showGlassMenu(
        context,
        items: [GlassMenuItem(label: 'Copy', icon: icon, onPressed: () {})],
      ),
    ),
    'the command palette': opens(
      (context) => showGlassCommandPalette(
        context,
        commands: [GlassCommand(label: 'Copy', icon: icon, onPressed: () {})],
      ),
    ),
    'an image on the whole page': opens(
      (context) => showGlassImageViewer(
        context,
        images: [RawViewerImage.builder(drawn, size: const Size(40, 30))],
        actionsBuilder: (_, _) => const [icon],
      ),
    ),
    'a menu': GlassMenu(
      items: [GlassMenuItem(label: 'Copy', icon: icon, onPressed: () {})],
      child: const Text('Open'),
    ),
    'a popover': const _Popover(content: icon),
  }.entries) {
    for (final (device, other) in const <(GlassDevice, GlassDevice)>[
      (.desktop, .mobile),
      (.mobile, .desktop),
    ]) {
      on('$what from a ${device.name} part has its device', .macOS, (
        tester,
      ) async {
        await tester.pumpWidget(
          app(
            device: other,
            child: GlassDeviceScope(device: device, child: part),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        final inside = find.byKey(const ValueKey('inside'));
        expect(GlassDevice.of(tester.element(inside.first)), device);
      });
    }
  }

  on('what opens from a part without a device follows the app', .macOS, (
    tester,
  ) async {
    Widget page(GlassDevice device) => app(
      device: device,
      child: opens(
        (context) => showGlassSheet<void>(context, builder: (_) => icon),
      ),
    );
    await tester.pumpWidget(page(.mobile));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    GlassDevice seen() =>
        GlassDevice.of(tester.element(find.byKey(const ValueKey('inside'))));
    expect(seen(), GlassDevice.mobile);
    await tester.pumpWidget(page(.desktop));
    expect(seen(), GlassDevice.desktop);
  });

  on('what is dragged out of a part keeps its device', .macOS, (tester) async {
    await tester.pumpWidget(
      app(
        device: .mobile,
        child: const GlassDeviceScope(
          device: .desktop,
          child: GlassDraggable(data: 1, child: icon),
        ),
      ),
    );
    final inside = find.byKey(const ValueKey('inside')),
        drag = await tester.startGesture(
          tester.getCenter(inside),
          kind: PointerDeviceKind.mouse,
        );
    await drag.moveBy(const Offset(0, 60));
    await tester.pump();
    await drag.moveBy(const Offset(0, 60));
    await tester.pumpAndSettle();
    final carried = find.descendant(of: find.byType(Overlay), matching: inside);
    expect(carried, findsWidgets);
    for (final one in carried.evaluate()) {
      expect(GlassDevice.of(one), GlassDevice.desktop);
    }
    await drag.up();
    await tester.pumpAndSettle();
  });

  for (final (device, other) in const <(GlassDevice, GlassDevice)>[
    (.desktop, .mobile),
    (.mobile, .desktop),
  ]) {
    on(
      'a right click in a field of a ${device.name} part shows its device\'s '
      'menu',
      .macOS,
      (tester) async {
        final words = TextEditingController(text: 'Hello');
        addTearDown(words.dispose);
        await tester.pumpWidget(
          app(
            device: other,
            child: GlassDeviceScope(
              device: device,
              child: GlassTextField(controller: words),
            ),
          ),
        );
        await tester.tap(
          find.byType(EditableText),
          buttons: kSecondaryMouseButton,
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(find.byType(GlassEditMenu), findsOneWidget);
        expect(
          find.byType(DeskMenu),
          device == .desktop ? findsOneWidget : findsNothing,
        );
      },
    );
  }

  on('a preview of a phone follows the platform round it', .macOS, (
    tester,
  ) async {
    Widget preview({GlassDevice? device}) => app(
      device: device,
      child: const RawPlatformScope(
        platform: TargetPlatform.iOS,
        child: _Seen(),
      ),
    );
    await tester.pumpWidget(preview());
    expect(find.text('mobile'), findsOneWidget);
    // A device the app is given goes before it.
    await tester.pumpWidget(preview(device: .desktop));
    expect(find.text('desktop'), findsOneWidget);
  });

  // As the documentation shows it.
  on(
    "a preview of an iPhone: its words have an iPhone's size, and what opens stays in it",
    TargetPlatform.macOS,
    (t) async {
      t.view
        ..physicalSize = const Size(1200, 1000)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        GlassApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 402,
              height: 874,
              child: RawPlatformScope(
                platform: TargetPlatform.iOS,
                child: Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(size: const Size(402, 874)),
                    child: GlassHost(
                      device: GlassDevice.mobile,
                      child: Navigator(
                        onGenerateRoute: (_) => GlassPageRoute<void>(
                          builder: (context) => GlassButton(
                            onPressed: () => showGlassSheet<void>(
                              context,
                              builder: (_) => const SizedBox(
                                height: 200,
                                child: Text('The order'),
                              ),
                            ),
                            child: const Text('Order'),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(
        DefaultTextStyle.of(t.element(find.byType(GlassButton))).style.fontSize,
        17,
      );
      await t.tap(find.text('Order'));
      await t.pumpAndSettle();
      // 8 points from its sides, as on an iPhone; over the whole app it would be a card 580 wide.
      final words = t.getRect(find.text('The order'));
      expect((words.left, words.right), (8, 402 - 8));
      expect(words.bottom, lessThan(874));
    },
  );
}
