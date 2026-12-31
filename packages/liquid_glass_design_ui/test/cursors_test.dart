import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/choice.dart' show GlassChoice;
import 'package:ui_core/ui_core.dart'
    show RawPlatformScope, RawRangeValues, RawValueHandle;

bool get desk => defaultTargetPlatform != TargetPlatform.iOS;

// The cursor a mouse shows on the parts with more than one place in them, at rest, held and off, on a desktop and on an iPad.
void main() {
  const arrow = SystemMouseCursors.basic,
      hand = SystemMouseCursors.click,
      open = SystemMouseCursors.grab,
      closed = SystemMouseCursors.grabbing,
      cross = SystemMouseCursors.precise,
      beam = SystemMouseCursors.text;
  final platforms = const TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.iOS,
  });

  Future<void> show(WidgetTester t, Widget part, {double width = 320}) async {
    t.view
      ..physicalSize = const Size(1200, 900)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      RawPlatformScope(
        platform: defaultTargetPlatform,
        child: WidgetsApp(
          color: const Color(0xFF0088FF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          builder: (context, child) => GlassScope(child: child!),
          home: Center(
            child: SizedBox(width: width, child: part),
          ),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
  }

  late TestGesture mouse;
  Future<void> pointer(WidgetTester t) async {
    mouse = await t.createGesture(kind: PointerDeviceKind.mouse, pointer: 1);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
  }

  MouseCursor? shown() =>
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
  Future<MouseCursor?> at(WidgetTester t, Offset spot) async {
    await mouse.moveTo(spot);
    await t.pump();
    return shown();
  }

  // Dragged [by] in ten moves: what it shows after each and after the frame that follows.
  Future<Set<MouseCursor?>> dragged(
    WidgetTester t,
    Offset from,
    Offset by,
  ) async {
    await mouse.moveTo(from);
    await mouse.down(from);
    await t.pump();
    final seen = <MouseCursor?>{shown()};
    for (var i = 0; i < 10; i++) {
      await mouse.moveBy(by / 10);
      seen.add(shown());
      await t.pump(const Duration(milliseconds: 16));
      seen.add(shown());
    }
    await mouse.up();
    await t.pump(const Duration(seconds: 1));
    return seen;
  }

  testWidgets('a slider', (t) async {
    await pointer(t);
    var value = .5;
    Widget slider({bool on = true}) => StatefulBuilder(
      builder: (context, set) => GlassSlider(
        value: value,
        onChanged: on ? (v) => set(() => value = v) : null,
      ),
    );
    await show(t, slider());
    final box = t.getRect(find.byType(GlassSlider)),
        line = box.centerLeft + const Offset(30, 0);
    expect(await at(t, box.center), open);
    // On an iPad a click on the line moves nothing.
    expect(await at(t, line), desk ? hand : arrow);
    expect(await dragged(t, box.center, const Offset(100, 0)), {closed});
    expect(value, greaterThan(.6));
    // The knob is still under the pointer.
    expect(shown(), open);
    expect(await dragged(t, line, const Offset(100, 0)), {
      desk ? closed : arrow,
    });
    await show(t, slider(on: false));
    expect(await at(t, box.center), arrow);
    expect(await at(t, line), arrow);
  }, variant: platforms);

  testWidgets('a slider without its knob', (t) async {
    await pointer(t);
    var value = .5;
    Widget slider({bool on = true}) => StatefulBuilder(
      builder: (context, set) => GlassSlider(
        value: value,
        showThumb: false,
        onChanged: on ? (v) => set(() => value = v) : null,
      ),
    );
    await show(t, slider());
    final box = t.getRect(find.byType(GlassSlider));
    // A click anywhere on it fetches the line; on an iPad it is pulled from anywhere.
    expect(await at(t, box.center), desk ? hand : open);
    expect(await dragged(t, box.center, const Offset(100, 0)), {closed});
    expect(value, greaterThan(.6));
    await show(t, slider(on: false));
    expect(await at(t, box.center), arrow);
  }, variant: platforms);

  testWidgets('a slider for a stretch', (t) async {
    await pointer(t);
    var values = const RawRangeValues(.25, .75);
    Widget slider({bool on = true}) => StatefulBuilder(
      builder: (context, set) => GlassRangeSlider(
        values: values,
        onChanged: on ? (v) => set(() => values = v) : null,
      ),
    );
    await show(t, slider());
    final box = t.getRect(find.byType(GlassRangeSlider));
    Offset spot(double x) =>
        Offset(box.left + 18.5 + (box.width - 37) * x, box.center.dy);
    expect(await at(t, spot(.25)), open);
    expect(await at(t, spot(.75)), open);
    expect(await at(t, spot(.5)), desk ? hand : arrow);
    expect(await dragged(t, spot(.75), const Offset(-60, 0)), {closed});
    expect(await dragged(t, spot(.25), const Offset(30, 0)), {closed});
    await show(t, slider(on: false));
    expect(await at(t, spot(.5)), arrow);
    expect(await at(t, spot(.25)), arrow);
  }, variant: platforms);

  testWidgets('a stepper', (t) async {
    await pointer(t);
    Widget stepper(double value, {bool on = true}) => Center(
      child: GlassStepper(value: value, max: 10, onChanged: on ? (_) {} : null),
    );
    await show(t, stepper(5));
    final middle = t.getCenter(find.byType(GlassStepper));
    // A Mac's halves lie one over the other, as AppKit's.
    final mac = defaultTargetPlatform == TargetPlatform.macOS;
    final less = middle + (mac ? const Offset(0, 6) : const Offset(-24, 0)),
        more = middle + (mac ? const Offset(0, -6) : const Offset(24, 0));
    expect((await at(t, less), await at(t, more)), (hand, hand));
    // The half that can go no further is off.
    await show(t, stepper(10));
    expect((await at(t, less), await at(t, more)), (hand, arrow));
    await show(t, stepper(5, on: false));
    expect((await at(t, less), await at(t, more)), (arrow, arrow));
  }, variant: platforms);

  testWidgets('a tab bar, up to its rim', (t) async {
    await pointer(t);
    await show(
      t,
      GlassTabBar(
        tabs: const [
          GlassTab(label: 'Today'),
          GlassTab(label: 'Places'),
        ],
        index: 0,
        onChanged: (_) {},
      ),
    );
    final box = t.getRect(find.byType(GlassChoice));
    for (var x = box.left + 1; x < box.right; x += 4) {
      expect(await at(t, Offset(x, box.center.dy)), hand);
    }
    for (var y = box.top + 1; y < box.bottom; y += 4) {
      expect(await at(t, Offset(box.center.dx, y)), hand);
    }
  }, variant: platforms);

  testWidgets('a search field and its clear key', (t) async {
    await pointer(t);
    await show(
      t,
      GlassSearchField(
        controller: TextEditingController(text: 'coast'),
        clearLabel: 'Clear',
      ),
    );
    final box = t.getRect(find.byType(GlassSearchField));
    expect(await at(t, box.center), beam);
    final clear = find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.label == 'Clear',
    );
    expect(await at(t, t.getCenter(clear)), hand);
  }, variant: platforms);

  testWidgets('a menu, its rows on and off', (t) async {
    await pointer(t);
    await show(
      t,
      Center(
        child: GlassMenu(
          items: [
            GlassMenuItem(label: 'Rename', onPressed: () {}),
            const GlassMenuItem(label: 'Delete', onPressed: null),
          ],
          child: const Text('Options'),
        ),
      ),
    );
    final button = t.getCenter(find.text('Options'));
    expect(await at(t, button), hand);
    await mouse.down(button);
    await mouse.up();
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(seconds: 2));
    expect(await at(t, t.getCenter(find.text('Rename'))), hand);
    expect(await at(t, t.getCenter(find.text('Delete'))), arrow);
  }, variant: platforms);

  testWidgets('a menu under a right-click', (t) async {
    await pointer(t);
    await show(
      t,
      GlassContextMenu(
        items: [
          GlassMenuItem(label: 'Rename', onPressed: () {}),
          const GlassMenuItem(label: 'Delete', onPressed: null),
        ],
        child: const SizedBox(
          key: Key('photo'),
          height: 100,
          child: ColoredBox(color: Color(0xFF335577)),
        ),
      ),
    );
    final photo = t.getCenter(find.byKey(const Key('photo')));
    // A plain click does nothing on it.
    expect(await at(t, photo), arrow);
    final right = await t.startGesture(
      photo,
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
      pointer: 2,
    );
    await right.up();
    await right.removePointer();
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(seconds: 2));
    expect(await at(t, t.getCenter(find.text('Rename').last)), hand);
    expect(await at(t, t.getCenter(find.text('Delete').last)), arrow);
  }, variant: platforms);

  testWidgets('the menu bar', (t) async {
    await pointer(t);
    await show(
      t,
      GlassMenuBar(
        appName: 'Photos',
        menus: [
          GlassMenuItem.submenu(
            label: 'File',
            items: [GlassMenuItem(label: 'Open', onPressed: () {})],
          ),
        ],
        child: const SizedBox.expand(),
      ),
      width: 900,
    );
    final title = find.text('File');
    expect(title, findsWidgets);
    expect(await at(t, t.getCenter(title.first)), hand);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('a colour picker', (t) async {
    await pointer(t);
    var colour = const Color(0x80FF9500);
    Widget picker(GlassColorPickerMode mode, {bool on = true}) =>
        StatefulBuilder(
          builder: (context, set) => GlassColorPicker(
            value: colour,
            mode: mode,
            onChanged: on ? (c) => set(() => colour = c) : null,
          ),
        );
    await show(t, picker(GlassColorPickerMode.grid), width: 340);
    final box = t.getRect(find.byType(GlassColorPicker));
    final plane = box.topCenter + const Offset(0, 160);
    expect(await at(t, plane), hand);
    await show(t, picker(GlassColorPickerMode.spectrum), width: 340);
    expect(await at(t, plane), cross);
    expect(await dragged(t, plane, const Offset(60, 20)), {cross});
    final knob = find.byType(RawValueHandle);
    final line = t.getCenter(knob) - const Offset(100, 0);
    expect(await at(t, line), hand);
    expect(await at(t, t.getCenter(knob)), open);
    expect(await dragged(t, t.getCenter(knob), const Offset(-90, 0)), {closed});
    expect(shown(), open);
    await show(t, picker(GlassColorPickerMode.grid, on: false), width: 340);
    expect(await at(t, plane), arrow);
    expect(await at(t, t.getCenter(knob)), arrow);
  }, variant: platforms);

  testWidgets('the eyedropper', (t) async {
    await pointer(t);
    await show(
      t,
      GlassEyedropper(
        active: true,
        onPicked: (_) {},
        onCancelled: () {},
        child: const SizedBox.expand(),
      ),
    );
    expect(await at(t, const Offset(300, 300)), cross);
  }, variant: platforms);
}
