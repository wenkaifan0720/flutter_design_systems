import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

const out = String.fromEnvironment('OUT');
class Sign extends CustomPainter { Sign(this.c); final Color c; @override void paint(Canvas k, Size s) { final p = Paint()..color = c..style = PaintingStyle.stroke..strokeWidth = s.width / 13; k.drawRRect(RRect.fromRectAndRadius((Offset.zero & s).deflate(s.width * .14), Radius.circular(s.width * .18)), p); k.drawLine(Offset(s.width * .3, s.height * .5), Offset(s.width * .7, s.height * .5), p); } @override bool shouldRepaint(Sign o) => o.c != c; }
class I extends StatelessWidget { const I({super.key}); @override Widget build(BuildContext context) { final t = IconTheme.of(context); return SizedBox.square(dimension: t.size ?? 20, child: CustomPaint(painter: Sign(t.color ?? const Color(0xFF000000)))); } }
GlassMenuItem it(String l, {bool icon = true, bool? checked, bool closes = true, bool red = false, bool on = true}) => GlassMenuItem(label: l, icon: icon ? const I() : null, checked: checked, closeOnActivate: closes, isDestructiveAction: red, onPressed: on ? () {} : null);
const head = GlassMenuItem.heading, line = GlassMenuItem.divider;
final all = <GlassMenuItem>[GlassMenuItem.icons([it('Copy'), it('Share'), it('Print')]), it('Rename'), it('Move'), head('Show'), it('Hidden files', icon: false, checked: true, closes: false), it('Endings', icon: false, checked: false, closes: false), line(), it('Delete', red: true)];
final state = <GlassMenuItem>[GlassMenuItem.icons([it('Pinned', checked: true), it('Print', on: false), it('Delete', red: true)]), it('Rename')];
final cases = <String, (List<GlassMenuItem>, String)>{
  'phone_all': (all, 'phone'), 'phone_four': ([GlassMenuItem.icons([it('Cut'), it('Copy'), it('Paste'), it('Share')]), it('Rename'), it('Move')], 'phone'), 'phone_two': ([GlassMenuItem.icons([it('Copy'), it('Add to Favorites'), it('Share')]), it('Rename')], 'phone'),
  'phone_state': (state, 'phone'), 'phone_state_dark': (state, 'phone'), 'phone_up': (all, 'phone'), 'phone_big': (all, 'phone'),
  'pad_all': (all, 'pad'), 'pad_heads': ([head('Sort by'), it('Name', icon: false), it('Date', icon: false), it('Size', icon: false), head('View as'), it('Icons', icon: false), it('List', icon: false)], 'pad'), 'pad_state': (state, 'pad'), 'pad_long': ([it('Rename'), it('Move'), head('View as'), it('Icons'), it('List'), head('A heading of a group that is far too long for one line'), it('Info')], 'pad'),
  'mac_all': (all, 'mac'), 'mac_icon': (all, 'mac'), 'mac_state': (state, 'mac'), 'mac_all_dark': (all, 'mac'), 'mac_long': ([it('Rename'), head('A heading of a group that is far too long for one line'), it('Info')], 'mac'), 'mac_sub': ([it('Rename'), GlassMenuItem.submenu(label: 'View', items: all), it('Move')], 'mac'),
};
void main() {
  SceneBinding.instance;
  for (final MapEntry(key: name, value: (items, kind)) in cases.entries) {
    testWidgets(name, (t) async {
      await t.runAsync(() async { final l = FontLoader('Trial'); for (final w in ['Regular', 'Medium', 'Bold']) { l.addFont(File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/Roboto-$w.ttf').readAsBytes().then(ByteData.sublistView)); } await l.load(); });
      final size = switch (kind) { 'phone' => const Size(402, 620), 'pad' => const Size(834, 620), _ => const Size(640, 460) }; await ready(t, size: size); t.view..devicePixelRatio = 2..physicalSize = size * 2;
      final dark = name.endsWith('dark'), up = name.endsWith('up'), mac = kind == 'mac';
      Widget app = GlassApp(textStyle: const TextStyle(fontFamily: 'Trial'), home: MediaQuery(data: MediaQueryData(size: size, devicePixelRatio: 2, platformBrightness: dark ? Brightness.dark : Brightness.light, textScaler: TextScaler.linear(name.endsWith('big') ? 28 / 17 : 1)), child: ColoredBox(color: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF), child: Stack(children: [for (var i = 0; i < 12; i++) Positioned(left: 20, top: 16 + i * 50, child: Text('Line $i of a quiet page', style: const TextStyle(color: Color(0xFF8E8E93), fontSize: 17))), Align(alignment: up ? Alignment.bottomCenter : Alignment.topCenter, child: Padding(padding: const EdgeInsets.all(12), child: GlassMenu(semanticLabel: 'More', items: items, child: SizedBox.square(key: const Key('button'), dimension: mac ? 28 : 44, child: const Center(child: I()))))) ]))));
      if (mac) app = RawPlatformScope(platform: TargetPlatform.macOS, child: app); else app = RawPlatformScope(platform: TargetPlatform.iOS, child: app);
      await t.pumpWidget(app); await t.pump();
      final b = t.getCenter(find.byKey(const Key('button'))); final g = await t.createGesture(kind: mac ? PointerDeviceKind.mouse : PointerDeviceKind.touch); if (mac) await g.addPointer(location: b); await g.down(b); await t.pump(const Duration(milliseconds: 60)); await g.up(); for (var i = 0; i < 60; i++) { await t.pump(const Duration(milliseconds: 16)); }
      if (name == 'mac_icon') { final r = t.getRect(find.byType(I).at(2)); await g.moveTo(r.center); for (var i = 0; i < 100; i++) { await t.pump(const Duration(milliseconds: 16)); } }
      if (name == 'mac_sub') { await g.moveTo(t.getCenter(find.text('View'))); for (var i = 0; i < 60; i++) { await t.pump(const Duration(milliseconds: 16)); } }
      final s = await see(t); await t.runAsync(() async { final c = await ui.ImmutableBuffer.fromUint8List(s.rgba); final d = ui.ImageDescriptor.raw(c, width: s.width, height: s.height, pixelFormat: ui.PixelFormat.rgba8888); final im = (await (await d.instantiateCodec()).getNextFrame()).image; final png = await im.toByteData(format: ui.ImageByteFormat.png); File('$out/$name.png').writeAsBytesSync(png!.buffer.asUint8List()); });
      await t.pumpWidget(const SizedBox()); await t.pump(const Duration(seconds: 2));
    });
  }
}
