import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

const button = SizedBox.square(key: Key('button'), dimension: 44);
void nothing() {}
final items = [GlassMenuItem(label: 'Rename', subtitle: 'second', onPressed: nothing), const GlassMenuItem.heading('heading'), GlassMenuItem(label: 'Move', onPressed: nothing)];
Widget holds() => SizedBox(width: 260, height: 340, child: Column(mainAxisSize: MainAxisSize.min, children: [
  const SizedBox(height: 20),
  const SizedBox(height: 36, child: DefaultGlassTextTone(tone: GlassTextTone.secondary, child: Text('toned', style: TextStyle(fontSize: 15)))),
  const SizedBox(height: 36, child: DefaultGlassTextTone(tone: GlassTextTone.tertiary, child: Text('third', style: TextStyle(fontSize: 15)))),
  const SizedBox(height: 36, child: DefaultGlassTextTone(tone: GlassTextTone.secondary, child: Row(mainAxisSize: MainAxisSize.min, children: [SizedBox(width: 8), Text('beside', style: TextStyle(fontSize: 15)), Icon(IconData(0x41), size: 15)]))),
  GlassListSection(header: const Text('header'), footer: const Text('footer'), children: [GlassListRow(title: const Text('Row'), subtitle: const Text('second'), additionalInfo: const Text('info'), onTap: nothing)]),
]));
class Host extends StatefulWidget { const Host(this.build, {super.key}); final Widget Function(bool open, ValueChanged<bool> to) build; @override State<Host> createState() => _Host(); }
class _Host extends State<Host> { bool open = false; @override Widget build(BuildContext context) => widget.build(open, (to) => setState(() => open = to)); }
const from = Key('from');
Widget top(Widget w) => Align(alignment: Alignment.topCenter, child: Padding(padding: const EdgeInsets.only(top: 60), child: w));
final kinds = <String, (Widget Function(), List<String>)>{
  'menu': (() => top(GlassMenu(semanticLabel: 'More', items: items, child: button)), ['second', 'heading']),
  'context': (() => top(GlassContextMenu(items: items, child: button)), ['second', 'heading']),
  'title': (() => Align(alignment: Alignment.topCenter, child: GlassNavigationBar(title: const Text('Title', key: Key('button')), titleMenu: items)), ['second', 'heading']),
  'popover': (() => Host((open, to) => top(GlassPopover(open: open, onOpenChanged: to, content: (_) => holds(), child: GlassButton(key: const Key('button'), onPressed: () => to(true), child: const Text('F'))))), ['toned', 'third', 'beside', 'header', 'footer', 'second', 'info']),
  'sheet': (() => Host((open, to) => GlassSheet(open: open, onOpenChanged: to, from: from, heights: const [.5, 1], content: (_) => holds(), child: Align(alignment: const Alignment(-.8, .5), child: GlassButton(key: from, onPressed: () => to(true), child: const Text('F', key: Key('button')))))), ['toned', 'third', 'beside', 'header', 'footer', 'second', 'info']),
};
void main() {
  SceneBinding.instance;
  const only = String.fromEnvironment('ONLY');
  for (final MapEntry(key: kind, value: (make, words)) in kinds.entries) {
    if (only.isNotEmpty && !only.split(',').contains(kind)) continue;
    for (final (mode, dark, strong, dense) in const String.fromEnvironment('FEW') != '' ? [('light', false, false, false), ('dark', true, false, false)] : [('light', false, false, false), ('dark', true, false, false), ('light strong', false, true, false), ('dark strong', true, true, false), ('light dense', false, false, true), ('dark dense', true, false, true)]) {
      testWidgets('$kind $mode', (t) async {
        const size = Size(402, 700); await ready(t, size: size);
        await t.pumpWidget(GlassApp(home: MediaQuery(data: MediaQueryData(size: size, highContrast: strong, platformBrightness: dark ? Brightness.dark : Brightness.light), child: GlassScope(reduceTransparency: dense, child: ColoredBox(color: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF), child: make())))));
        await t.pump(); await t.pump(const Duration(seconds: 1));
        final g = await t.startGesture(t.getCenter(find.byKey(const Key('button')))); final held = kind == 'context';
        for (var i = 0; !held && i < 4; i++) { await pass(t); } if (!held) await g.up();
        final ink = {for (final w in words) w: <int>[]}, ground = {for (final w in words) w: <int>[]};
        for (var i = 0; i < 76; i++) {
          final s = await see(t);
          for (final w in words) {
            final f = find.text(w); if (f.evaluate().isEmpty) { continue; }
            final r = t.getRect(f.first).inflate(2).intersect(Offset.zero & size); if (r.isEmpty) continue; var lo = 255.0, hi = 0.0;
            for (var y = r.top.ceil(); y < r.bottom.floor(); y++) { for (var x = r.left.ceil(); x < r.right.floor(); x++) { final l = s.at(Offset(x.toDouble(), y.toDouble())); lo = math.min(lo, l); hi = math.max(hi, l); } }
            ink[w]!.add((dark ? hi : lo).round()); ground[w]!.add((dark ? lo : hi).round());
          }
        }
        if (held) await g.up();
        for (final w in words) {
          final a = ink[w]!, b = ground[w]!; if (a.isEmpty) { debugPrintSynchronously('SAY $kind $mode | $w | never there'); continue; }
          final rest = a.last, step = (b.last - a.last).abs(); var jump = 0, at = -1; final from = a.length < 20 ? 0 : 16;
          for (var i = from + 1; i < a.length; i++) { final d = (a[i] - a[i - 1]).abs(); if (d > jump) { jump = d; at = i; } }
          debugPrintSynchronously('SAY $kind $mode | $w | rest $rest on ${b.last}, step $step | biggest jump after .27 s: $jump at $at | glass ${[for (var i = 6; i < b.length; i += 3) b[i]].take(16).join(' ')} | ink ${[for (var i = 6; i < a.length; i += 3) a[i]].take(18).join(' ')}');
        }
        await t.pumpWidget(const SizedBox()); await t.pump(const Duration(seconds: 2));
      });
    }
  }
}
