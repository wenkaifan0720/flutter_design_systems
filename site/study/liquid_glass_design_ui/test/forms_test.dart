// Stint's forms in this look: a new task on its sheet, an open task's bar, the filters and the place for files.
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart' show FilterFields;

import '../../stint_core/test/support/screen.dart';
import 'support/stint.dart';

const _pad = Size(834, 1112), _mac = Size(1440, 900);

void main() {
  const w = StintWords();
  final studio = StudioTester(stintPlain, loadFonts: loadFaces);

  for (final size in [_pad, _mac, const Size(834, 600)]) {
    testWidgets('a new task has one way to be made, the tick, and stands whole on its sheet where the window has room, at ${size.width.round()} by ${size.height.round()}', (tester) async {
      final kept = await studio.open(tester, 'page=tasks', width: size.width, height: size.height);
      final before = kept.snapshot.tasks.length;
      await press(tester, w.newTask);
      expect(asleep(tester, w.createTask), isTrue);
      final sheet = find.descendant(of: find.byType(GlassSheet), matching: find.byType(Scrollable));
      for (final scroll in tester.stateList<ScrollableState>(sheet)) {
        if (scroll.position.axis == Axis.vertical && size.height > 600) expect(scroll.position.maxScrollExtent, 0);
      }
      final card = tester.getRect(sheet.first);
      expect(card.bottom, lessThanOrEqualTo(size.height));
      expect(card.top, greaterThan(40));
      await write(tester, w.title, 'Sort the plates');
      expect(control(w.createTask).evaluate(), hasLength(1));
      await press(tester, w.createTask);
      expect(kept.snapshot.tasks, hasLength(before + 1));
      expect(words(tester), isNot(contains(w.createTask)));
    }, variant: deviceAt(size.width));
  }

  for (final language in [StintLanguage.en, StintLanguage.ar]) {
    testWidgets('on a Mac every sheet has its ways out at its foot by their names, the main one last, in ${language.name}', (tester) async {
      final w = StintWords(language), rtl = language == StintLanguage.ar;
      for (final (page, key, main) in [
        ('tasks', w.newTask, w.createTask),
        ('projects', w.newProject, w.createProject),
        ('time', w.addEntry, w.addEntry),
        ('project&id=guide', w.editProject, w.save),
      ]) {
        await studio.open(tester, 'page=$page&lang=${language.name}', width: _mac.width, height: _mac.height);
        await press(tester, starting(key));
        Finder on(String words) => find.descendant(of: find.byType(GlassSheet), matching: find.text(words));
        final inSheet = find.descendant(of: find.byType(GlassSheet), matching: find.byType(GlassList)).first;
        final body = tester.getRect(inSheet), cancel = tester.getRect(on(w.cancel)), keep = tester.getRect(on(main).last);
        expect(find.descendant(of: find.byType(GlassSheet), matching: find.byIcon(CupertinoIcons.xmark)), findsNothing, reason: page);
        expect(cancel.top, greaterThan(body.bottom), reason: page);
        expect(keep.center.dy, closeTo(cancel.center.dy, .5), reason: page);
        expect(rtl ? keep.right < cancel.left : keep.left > cancel.right, isTrue, reason: page);
        await press(tester, w.cancel);
        expect(on(main), findsNothing, reason: page);
      }
    }, variant: deviceAt(_mac.width));
  }

  testWidgets('the search has its commands under headings', (tester) async {
    for (final size in [const Size(402, 874), _mac]) {
      await studio.open(tester, 'page=today', width: size.width, height: size.height);
      await press(tester, w.searchOrAsk);
      final names = [w.askAnAgent, w.startNew, w.goTo, w.projects];
      final heads = [
        for (final name in names) tester.getRect(find.descendant(of: find.byType(GlassCommandPalette), matching: find.text(name)).first).top,
      ];
      expect(heads, [...heads]..sort());
    }
  });

  testWidgets('an open task is left at the start of its bar and ticked off at its end, on an iPad as on a phone; on a Mac it has a cross', (tester) async {
    for (final size in [const Size(402, 874), _pad]) {
      await studio.open(tester, 'page=tasks&layout=list', width: size.width, height: size.height);
      await press(tester, starting('Send the materials list'));
      final title = tester.getRect(find.text(w.taskDetail).last);
      final back = placeOf(control(w.back).evaluate().last), tick = placeOf(control(w.complete).evaluate().last);
      expect(control(w.close).evaluate(), isEmpty);
      expect(back.left, lessThan(24));
      expect(back.right, lessThan(title.left));
      expect(tick.left, greaterThan(title.right));
      expect(tick.right, greaterThan(size.width - 24));
      await press(tester, w.back);
      expect(words(tester), isNot(contains(w.taskDetail)));
      expect(words(tester), contains(w.thisWeek));
    }
    await studio.open(tester, 'page=tasks&layout=list', width: _mac.width, height: _mac.height);
    await press(tester, starting('Send the materials list'));
    expect(control(w.close).evaluate(), hasLength(1));
    expect(control(w.back).evaluate(), isEmpty);
  });

  testWidgets('the filters have a line under every choice but the last on a card', (tester) async {
    await studio.open(tester, 'page=tasks', width: _mac.width, height: _mac.height);
    await press(tester, starting(w.filters));
    final picture = (await tester.runAsync(() async {
      final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
      final image = await layer.toImage(Offset.zero & _mac, pixelRatio: 2);
      final bytes = await image.toByteData();
      image.dispose();
      return bytes!;
    }))!;
    // Whether a line runs at the foot of the row that says [name].
    bool ruled(String name) {
      final row = tester.getRect(find.ancestor(
          of: find.descendant(of: find.byType(FilterFields), matching: find.text(name)),
          matching: find.byType(GlassListRow),
        ));
      Uint8List at(double y) {
        final from = ((y * 2).round() * _mac.width.round() * 2 + (row.center.dx * 2).round()) * 4;
        return picture.buffer.asUint8List(from, 3);
      }

      final card = at(row.bottom - 6);
      return [
        for (var y = row.bottom - 1.5; y <= row.bottom + 1; y += .5) at(y),
      ].any((spot) => [for (var i = 0; i < 3; i++) (spot[i] - card[i]).abs()].any((off) => off > 5));
    }

    final projects = ['Open studio', 'Field guide', 'Workshop series'];
    final labels = [for (final label in Label.values) w.labelName(label)];
    final people = [
      for (final name in ['Maya Reed', 'Sam Okafor', 'Noor Haddad', 'Inez Park', 'Leo Silva', 'Quill', 'Tally', 'Pin']) name,
    ];
    expect({for (final name in [...projects, ...labels, ...people]) name: ruled(name)}, {
      // Projects and labels stand beside each other, and the people under both in pairs.
      for (final name in [...projects, ...labels, ...people]) name: ![projects.last, labels.last, ...people.skip(people.length - 2)].contains(name),
    });
  });

  for (final size in [_pad, _mac]) {
    testWidgets('the place for files begins where the words over it do and ends where the lines do, at ${size.width.round()}', (tester) async {
      debugTakesDroppedFiles = true;
      addTearDown(() => debugTakesDroppedFiles = null);
      await studio.open(tester, 'page=tasks&layout=list', width: size.width, height: 1500);
      await press(tester, starting('Send the materials list'));
      final drop = tester.getRect(find.byType(GlassFileDrop)), name = tester.getRect(find.text(w.stage).last);
      final card = tester.getRect(find.ancestor(of: find.byType(GlassFileDrop), matching: find.byType(GlassListSection)).first);
      expect(drop.left, closeTo(name.left, .1));
      expect(card.right - drop.right, closeTo(name.left - card.left, .1));
    }, variant: deviceAt(size.width));
  }
}
