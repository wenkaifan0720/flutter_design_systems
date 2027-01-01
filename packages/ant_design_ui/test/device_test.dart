// Which components an app shows: by the device that it names, by the one that it
// runs on, or by the width of the window, as before there was a choice.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

void main() {
  void window(WidgetTester tester, Size size) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  AntDevice shown(WidgetTester tester) =>
      AntTheme.of(tester.element(find.byType(AntButton))).device!;

  const phone = Size(390, 844);
  const tablet = Size(834, 1112);
  const computer = Size(1280, 800);

  for (final (platform, size, device) in const [
    (TargetPlatform.iOS, phone, AntDevice.mobile),
    (TargetPlatform.android, Size(844, 390), AntDevice.mobile),
    (TargetPlatform.iOS, tablet, AntDevice.tablet),
    (TargetPlatform.android, Size(1112, 834), AntDevice.tablet),
    (TargetPlatform.macOS, computer, AntDevice.desktop),
    (TargetPlatform.windows, Size(480, 800), AntDevice.desktop),
  ]) {
    testWidgets('${platform.name} at ${size.width}: ${device.name}', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      window(tester, size);
      await tester.pumpWidget(
        Builder(
          builder: (context) => MediaQuery.fromView(
            view: View.of(context),
            child: Builder(
              builder: (context) => AntApp(
                device: AntDevice.adaptive(context),
                home: const AntButton(onPressed: null, child: Text('Book')),
              ),
            ),
          ),
        ),
      );
      expect(shown(tester), device);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  for (final (size, device) in const [
    (phone, AntDevice.mobile),
    (Size(599, 800), AntDevice.mobile),
    (Size(600, 800), AntDevice.desktop),
    (computer, AntDevice.desktop),
  ]) {
    testWidgets('without a device, ${size.width} wide: ${device.name}', (
      tester,
    ) async {
      window(tester, size);
      await tester.pumpWidget(
        const AntApp(home: AntButton(onPressed: null, child: Text('Book'))),
      );
      expect(shown(tester), device);
    });
  }

  testWidgets(
    "the app's device wins over its theme's, and a part has its own",
    (tester) async {
      window(tester, computer);
      await tester.pumpWidget(
        AntApp(
          theme: AntThemeData.light(device: AntDevice.mobile),
          device: AntDevice.tablet,
          home: Builder(
            builder: (context) => Column(
              children: [
                const AntButton(onPressed: null, child: Text('Book')),
                AntTheme(
                  data: AntTheme.of(context)
                      .copyWith(device: AntDevice.desktop),
                  child: const AntInput(labelText: 'Film'),
                ),
              ],
            ),
          ),
        ),
      );
      expect(shown(tester), AntDevice.tablet);
      expect(
        AntTheme.of(tester.element(find.byType(EditableText))).device,
        AntDevice.desktop,
      );
    },
  );

  testWidgets('a part shown as on a phone asks for its own platform', (
    tester,
  ) async {
    window(tester, computer);
    await tester.pumpWidget(
      AntApp(
        home: MediaQuery(
          data: const MediaQueryData(size: phone),
          child: RawPlatformScope(
            platform: TargetPlatform.iOS,
            child: Builder(
              builder: (context) => AntTheme(
                data: AntThemeData.light(device: AntDevice.adaptive(context)),
                child: const AntButton(onPressed: null, child: Text('Book')),
              ),
            ),
          ),
        ),
      ),
    );
    expect(shown(tester), AntDevice.mobile);
  });

  // Ant Design's own: 24, 32 and 40, and with `componentSize="large"` 40 with
  // text of 16 and corners of 8.
  for (final (device, heights, words) in const [
    (AntDevice.desktop, [24.0, 32.0, 40.0], [14.0, 14.0, 16.0]),
    (AntDevice.tablet, [32.0, 40.0, 40.0], [14.0, 16.0, 16.0]),
  ]) {
    testWidgets('the sizes on a ${device.name}', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      window(tester, computer);
      await tester.pumpWidget(
        AntApp(
          device: device,
          home: Column(
            children: [
              for (final size in AntSize.values) ...[
                AntButton(size: size, onPressed: () {}, child: Text(size.name)),
                AntInput(key: ValueKey(size), hintText: 'Film', size: size),
              ],
            ],
          ),
        ),
      );
      for (final (i, size) in AntSize.values.indexed) {
        final button = find.widgetWithText(AntButton, size.name);
        // What is drawn: a finger has more room round a small one.
        final box = find.descendant(
          of: button,
          matching: find.byType(AntSurface),
        );
        expect(tester.getSize(box.first).height, heights[i], reason: size.name);
        expect(
          tester
              .renderObject<RenderParagraph>(find.text(size.name))
              .text
              .style!
              .fontSize,
          words[i],
          reason: size.name,
        );
        expect(
          tester.getSize(find.byKey(ValueKey(size))).height,
          heights[i],
          reason: 'a field, ${size.name}',
        );
      }
      debugDefaultTargetPlatformOverride = null;
    });
  }

  for (final (size, months) in const [(Size(744, 1133), 1), (tablet, 2)]) {
    testWidgets('a range on a tablet ${size.width} wide: $months', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      window(tester, size);
      await tester.pumpWidget(
        AntApp(
          device: AntDevice.tablet,
          home: Center(
            child: AntDateRangePicker(
              value: AntDateRange(
                start: DateTime(2026, 11, 2),
                end: DateTime(2026, 11, 5),
              ),
              firstDate: DateTime(2026),
              lastDate: DateTime(2028),
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.tapAt(
        tester.getCenter(
          find.byWidgetPredicate(
            (w) => w is AntIcon && w.icon == AntIcons.calendarOutlined,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('November 2026'), findsOneWidget);
      expect(
        find.textContaining('December 2026'),
        months == 2 ? findsOneWidget : findsNothing,
      );
      debugDefaultTargetPlatformOverride = null;
    });
  }

  for (final (name, size, bar, beside) in const [
    ('held sideways', Size(874, 402), false, true),
    ('held upright', Size(402, 874), false, false),
    ('with a bar of its own', Size(874, 402), true, false),
  ]) {
    testWidgets('the sider on a phone $name', (tester) async {
      window(tester, size);
      await tester.pumpWidget(
        AntApp(
          device: AntDevice.mobile,
          home: AntLayout(
            sider: const AntSider(child: Text('Places')),
            tabBar: bar
                ? AntTabBar(
                    selectedIndex: 0,
                    onChanged: (_) {},
                    items: const [
                      AntTabBarItem(
                        label: 'Today',
                        icon: AntIcon(AntIcons.homeOutlined),
                      ),
                      AntTabBarItem(
                        label: 'Files',
                        icon: AntIcon(AntIcons.folderOutlined),
                      ),
                    ],
                  )
                : null,
            child: const Text('Page'),
          ),
        ),
      );
      expect(find.text('Places'), beside ? findsOneWidget : findsNothing);
      expect(find.text('Today'), bar ? findsOneWidget : findsNothing);
    });
  }

  test('the old names say the same', () {
    // ignore: deprecated_member_use_from_same_package
    const phone = AntFormFactor.mobile, computer = AntFormFactor.desktop;
    // ignore: deprecated_member_use_from_same_package
    final old = AntThemeData.light(formFactor: phone);
    expect(old.device, AntDevice.mobile);
    // ignore: deprecated_member_use_from_same_package
    expect(old.formFactor, phone);
    // ignore: deprecated_member_use_from_same_package
    expect(old.at(computer).device, AntDevice.desktop);
    // ignore: deprecated_member_use_from_same_package
    expect(old.copyWith(formFactor: computer).device, AntDevice.desktop);
    expect(
      // ignore: deprecated_member_use_from_same_package
      AntThemeData.dark(device: AntDevice.tablet).formFactor,
      computer,
    );
    expect(AntThemeData.light().device, isNull);
  });
}
