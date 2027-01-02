// On a phone the bar leaves as a new task opens and comes back after it. What
// stands at the foot of the page under it, a floating button or a row of
// buttons, rides on the bar in every frame: it never goes behind it.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'looks.dart';

/// Flutter's own two and Liquid Glass have a bar of their own, and so have Ant
/// Design, Fluent, Hologram, Material 3 Expressive, Neumorphism,
/// Northern Lights, Mac OS 9, Spectrum, WeUI and Windows 95, whose bar stands under the page, and
/// Nothing and Polariscope: there it floats with the button beside it, and the two
/// leave together.
const ownBar = {
  'ant',
  'cupertino',
  'fluent2',
  'hologram',
  'liquid_glass',
  'material',
  'material_expressive',
  'neumorphism',
  'northern_lights',
  'nothing',
  'mac_os_9',
  'polariscope',
  'spectrum',
  'weui',
  'windows_95',
};

Iterable<Element> _named(RegExp name) =>
    find.byWidgetPredicate((w) => name.hasMatch('${w.runtimeType}')).evaluate();

/// What is drawn of [foot]: what its RawToasterKeepClear holds, which that
/// lifts from where it is laid out.
Element _drawn(Element foot) {
  Element? kept, child;
  void read(Element e) {
    if (kept == null && '${e.widget.runtimeType}' == 'RawToasterKeepClear') {
      kept = e;
    }
    if (kept == null) e.visitChildren(read);
  }

  read(foot);
  kept?.visitChildren((e) => child ??= e);
  return child ?? foot;
}

/// The shell's own bar.
final _keptBar = RegExp(r'^KeptNavigationBar$');

Rect? _rectOf(Element e) {
  final box = e.mounted ? e.findRenderObject() : null;
  if (box is! RenderBox || !box.attached || !box.hasSize) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

bool _in(Element e, bool Function(Element) test) {
  var inside = false;
  e.visitAncestorElements((above) => !(inside = test(above)));
  return inside;
}

void main() {
  const words = StintWords();
  for (final look in looks) {
    if (ownBar.contains(look)) continue;
    testWidgets('$look: nothing at the page\'s foot goes behind the bar', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      final app = await tester.runAsync(
        () => studies.openStudy(look, const StintLaunch(place: Place.tasks)),
      );
      await tester.pumpWidget(app!);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }

      final bar = _named(_keptBar).firstOrNull;
      expect(bar, isNotNull, reason: 'the shell\'s bar');
      final rest = _rectOf(bar!)!;
      final feet = [
        for (final e in _named(
          RegExp(r'(Floating\w*Button|Fab)$|^RawToasterKeepClear$'),
        ))
          if (!_in(e, (above) => above == bar) &&
              !_named(_keptBar).any((kept) => _in(kept, (above) => above == e)))
            if (_rectOf(e) case final r? when r.top > 422 && r.height > 0) e,
      ];
      void rides(String at) {
        // Studio's new task covers the bar, which stays.
        final top = _rectOf(bar)?.top;
        if (top == null) return;
        for (final e in feet) {
          final drawn = _drawn(e);
          final r = _rectOf(drawn);
          if (r == null) continue;
          expect(
            r.bottom,
            lessThanOrEqualTo(top + 1),
            reason: '${e.widget.runtimeType} $at, the bar at $top',
          );
        }
      }

      rides('at rest');
      final add = find.bySemanticsLabel(words.newTask);
      if (add.evaluate().isEmpty) {
        // Its new task opens elsewhere.
        semantics.dispose();
        return;
      }
      await tester.tapAt(tester.getCenter(add.first));
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        rides('going, frame $i');
      }
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      await tester.binding.handlePopRoute();
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        rides('back, frame $i');
      }
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      rides('back');
      expect(_rectOf(_named(_keptBar).first), rest);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    });
  }
}
