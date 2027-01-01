// Our parts, with a Mac's sizes, given the same clicks and keys as AppKit's in probe_pointer/macbehind. It writes down what each does; it checks nothing.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';


import 'scene.dart';

const _keys = <String, LogicalKeyboardKey>{
  'space': LogicalKeyboardKey.space, 'return': LogicalKeyboardKey.enter, 'esc': LogicalKeyboardKey.escape, 's': LogicalKeyboardKey.keyS, 'tab': LogicalKeyboardKey.tab,
  'del': LogicalKeyboardKey.backspace, 'left': LogicalKeyboardKey.arrowLeft, 'right': LogicalKeyboardKey.arrowRight, 'up': LogicalKeyboardKey.arrowUp,
  'down': LogicalKeyboardKey.arrowDown, 'home': LogicalKeyboardKey.home, 'end': LogicalKeyboardKey.end, 'pgup': LogicalKeyboardKey.pageUp,
  'pgdn': LogicalKeyboardKey.pageDown, 'a': LogicalKeyboardKey.keyA, 'e': LogicalKeyboardKey.keyE, 'k': LogicalKeyboardKey.keyK, 'y': LogicalKeyboardKey.keyY, 't': LogicalKeyboardKey.keyT, 'z': LogicalKeyboardKey.keyZ,
  'c': LogicalKeyboardKey.keyC, 'x': LogicalKeyboardKey.keyX, 'v': LogicalKeyboardKey.keyV, 'd': LogicalKeyboardKey.keyD, 'b': LogicalKeyboardKey.keyB, 'f': LogicalKeyboardKey.keyF, 'fndel': LogicalKeyboardKey.delete,
  '[': LogicalKeyboardKey.bracketLeft, '1': LogicalKeyboardKey.digit1, '4': LogicalKeyboardKey.digit4, '.': LogicalKeyboardKey.period,
};
void say(String s) => debugPrintSynchronously(s);
Hand? h0;

class Hand {
  Hand(this.t);
  final WidgetTester t;
  Future<void> after(int ms) async { for (var i = 0; i < ms; i += 16) { await t.pump(const Duration(milliseconds: 16)); } }
  void put(VoidCallback f) => (t.state(find.byType(StatefulBuilder).first) as dynamic).setState(f);
  Future<void> click(Offset p, {int n = 1, LogicalKeyboardKey? mod}) async {
    if (mod != null) await t.sendKeyDownEvent(mod);
    for (var i = 0; i < n; i++) { final g = await t.startGesture(p, kind: PointerDeviceKind.mouse); await after(50); await g.up(); await after(60); }
    if (mod != null) await t.sendKeyUpEvent(mod);
    await after(400);
  }
  Future<void> drag(List<Offset> ps, {int hold = 50}) async {
    final g = await t.startGesture(ps.first, kind: PointerDeviceKind.mouse); await after(hold);
    for (var i = 1; i < ps.length; i++) { for (var k = 1; k <= 6; k++) { await g.moveTo(Offset.lerp(ps[i - 1], ps[i], k / 6)!); await after(16); } }
    await after(60); await g.up(); await after(400);
  }
  Future<void> key(String k, {List<LogicalKeyboardKey> mods = const [], int repeats = 0, int hold = 30}) async {
    for (final m in mods) { await t.sendKeyDownEvent(m); }
    await t.sendKeyDownEvent(_keys[k]!); await after(hold); for (var i = 0; i < repeats; i++) { await t.sendKeyRepeatEvent(_keys[k]!); await after(80); }
    await t.sendKeyUpEvent(_keys[k]!); for (final m in mods.reversed) { await t.sendKeyUpEvent(m); }
    await after(400);
  }
  String who() {
    final n = FocusManager.instance.primaryFocus, c = n?.context; if (c == null) return 'nobody'; String? k;
    c.visitAncestorElements((e) { final x = e.widget.key; if (x is ValueKey<String>) { k = x.value; return false; } return true; });
    final e = c.findAncestorStateOfType<EditableTextState>(), s = e?.textEditingValue;
    return '${k ?? n!.debugLabel ?? n.runtimeType}${s == null ? '' : ' field chosen ${s.selection.end - s.selection.start}/${s.text.length}'}';
  }
  Offset at(String key, [double fx = .5, double fy = .5]) { final r = t.getRect(find.byKey(ValueKey(key))); return Offset(r.left + r.width * fx, r.top + r.height * fy); }
}

const alt = LogicalKeyboardKey.altLeft, cmd = LogicalKeyboardKey.metaLeft, shift = LogicalKeyboardKey.shiftLeft;

void main() {
  void scene(String name, Widget Function(BuildContext, StateSetter) page, Future<void> Function(Hand h) f, {bool pad = false}) {
    testWidgets(name, (t) async {
      await ready(t, size: pad ? const Size(1180, 820) : const Size(900, 700));
      say('== $name');
      final body = StatefulBuilder(builder: page);
      await t.pumpWidget(GlassApp(debugShowCheckedModeBanner: false, home: pad ? body : GlassSizes.desktop(child: body)));
      await t.pump(const Duration(milliseconds: 600));
      try { await f(Hand(t)); } catch (e) { say('STOPPED: ${'$e'.split('\n').first}'); }
      final e = t.takeException(); if (e != null) say('EXCEPTION: ${'$e'.split('\n').first}');
      await t.pumpWidget(const SizedBox()); await t.pump(const Duration(seconds: 2));
    }, variant: TargetPlatformVariant.only(pad ? TargetPlatform.iOS : TargetPlatform.macOS));
  }

  for (final (name, pad, size) in [('a phone', true, Size(402, 874)), ('an iPad', true, Size(1180, 820)), ('a Mac', false, Size(900, 700))]) {
    testWidgets('search field, ${name}', (t) async {
      await ready(t, size: size); final c = TextEditingController(); final h = Hand(t);
      final page = Center(child: SizedBox(width: 300, child: Column(mainAxisSize: MainAxisSize.min, children: [GlassSearchField(key: const ValueKey('s'), controller: c), const SizedBox(height: 60), GlassTextField(key: const ValueKey('t')), const SizedBox(height: 60)])));
      await t.pumpWidget(GlassApp(debugShowCheckedModeBanner: false, home: pad ? page : GlassSizes.desktop(child: page))); await h.after(600);
      for (final k in ['s', 't']) { final r = t.getRect(find.byKey(ValueKey(k))); final l = <String>[]; for (final (w, p) in [('left end', Offset(r.left + 3, r.center.dy)), ('10 in', Offset(r.left + 10, r.center.dy)), ('20 in', Offset(r.left + 20, r.center.dy)), ('middle', r.center), ('right end', Offset(r.right - 3, r.center.dy)), ('10 from it', Offset(r.right - 10, r.center.dy)), ('top', Offset(r.center.dx, r.top + 1)), ('foot', Offset(r.center.dx, r.bottom - 1)), ('4 above', Offset(r.center.dx, r.top - 4))]) {
        FocusManager.instance.primaryFocus?.unfocus(); await h.after(200); await t.tapAt(p, kind: pad ? PointerDeviceKind.touch : PointerDeviceKind.mouse); await h.after(400); l.add('$w: ${t.stateList<EditableTextState>(find.byType(EditableText)).any((e) => e.widget.focusNode.hasFocus)}'); } say('$name $k $r  ${l.join(' | ')}'); }
      await t.pumpWidget(const SizedBox()); await t.pump(const Duration(seconds: 2));
    }, variant: TargetPlatformVariant.only(pad ? TargetPlatform.iOS : TargetPlatform.macOS));
  }
}
