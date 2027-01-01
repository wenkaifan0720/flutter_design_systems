import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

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

  on('what a part opens has its device', .macOS, (tester) async {
    await tester.pumpWidget(
      app(
        device: .mobile,
        child: GlassDeviceScope(
          device: .desktop,
          child: Builder(
            builder: (context) => GestureDetector(
              onTap: () => showGlassAlert(
                context,
                title: 'Delete this walk?',
                content: const _Seen(),
                actions: const [GlassAlertAction(label: 'OK', onPressed: null)],
              ),
              child: const Text('Ask'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.text('desktop'), findsOneWidget);
  });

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
}
