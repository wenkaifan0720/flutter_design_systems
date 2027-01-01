// The small parts for conversations and assistants: what every design system's must do, and what is the glass look's own.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/faint.dart' show Strength;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;
import 'package:ui_core_test/small_parts.dart';

import 'scene.dart';

const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

Widget _mac(Widget child) => RawPlatformScope(
  platform: TargetPlatform.macOS,
  child: GlassSizes.desktop(child: child),
);

void main() {
  SceneBinding.instance;

  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => GlassApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) =>
          GlassSwap<String>(value: value, builder: builder),
      animatedRows: (items, builder) =>
          GlassAnimatedRows<String>(items: items, itemBuilder: builder),
      counter: (value) => GlassCounter(value: value),
      arrivingText: (text, done) => GlassArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => GlassFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => GlassFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => GlassFollowEnd(
        controller: controller,
        alignment: alignment,
        margin: inset,
        child: child,
      ),
      workMark: (state, size) => GlassWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          GlassCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => GlassSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: (level) => GlassSoundBars.recording(level: level),
    ),
  );

  group('swap', () {
    Widget at(bool on, {bool still = false}) => stage(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: GlassSwap<bool>.symbol(
            value: on,
            builder: (context, on) => SizedBox.square(
              key: ValueKey(on),
              dimension: 40,
              child: ColoredBox(
                color: on ? const Color(0xFFFF0000) : const Color(0xFF0000FF),
              ),
            ),
          ),
        ),
      ),
      color: _white,
    );

    testWidgets('a symbol shrinks to half, and the new one grows from there', (
      t,
    ) async {
      await ready(t);
      await t.pumpWidget(at(false));
      await t.pumpAndSettle();
      await t.pumpWidget(at(true));
      double? before, after;
      var least = 40.0;
      for (var i = 0; i < 40; i++) {
        final seen = await see(t), c = seen.colour(const Offset(220, 240));
        // Never both, and never a paler one.
        expect(
          c,
          anyOf(
            equals([255, 0, 0]),
            equals([0, 0, 255]),
            equals([255, 255, 255]),
          ),
          reason: 'frame $i',
        );
        final wide = [
          for (var x = 190; x < 250; x++)
            if (seen.colour(Offset(x + .5, 240)).first !=
                seen.colour(Offset(x + .5, 240))[1])
              x,
          for (var x = 190; x < 250; x++)
            if (seen.colour(Offset(x + .5, 240)) case [0, 0, 255]) x,
        ].toSet().length.toDouble();
        if (wide < least) least = wide;
        if (c[2] == 255 && c[0] == 0) before = i.toDouble();
        if (c[0] == 255 && c[2] == 0) after ??= i.toDouble();
      }
      expect(least, inInclusiveRange(19, 23));
      // Handed over in the middle of .43 s.
      expect(before!, inInclusiveRange(11, 15));
      expect(after!, before + 1);
    });

    testWidgets('what two words share stays as dark as it is', (t) async {
      await ready(t);
      Widget word(bool on) => stage(
        GlassSwap<bool>(
          value: on,
          builder: (context, on) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ColoredBox(
                color: _black,
                child: SizedBox.square(dimension: 30),
              ),
              SizedBox.square(
                dimension: 30,
                child: ColoredBox(color: on ? _black : _white),
              ),
            ],
          ),
        ),
        color: _white,
      );
      await t.pumpWidget(word(false));
      await t.pumpAndSettle();
      final at = t.getRect(find.byType(GlassSwap<bool>));
      await t.pumpWidget(word(true));
      final other = <double>[];
      for (var i = 0; i < 30; i++) {
        final seen = await see(t);
        expect(
          seen.at(at.centerLeft + const Offset(15, 0)),
          lessThan(3),
          reason: 'frame $i',
        );
        other.add(seen.at(at.centerRight - const Offset(15, 0)));
        await t.pump(const Duration(milliseconds: 16));
      }
      // While the rest goes over by and by.
      expect(other.first, greaterThan(200));
      expect(other.where((v) => v > 60 && v < 200).length, greaterThan(3));
      expect(other.last, lessThan(3));
    });

    testWidgets('an icon grows with the text, as every icon in a button', (
      t,
    ) async {
      await ready(t);
      Widget at(double text, bool on) => stage(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(text)),
            child: GlassButton.round(
              onPressed: () {},
              semanticLabel: 'Play',
              icon: GlassSwap<bool>.symbol(
                value: on,
                builder: (context, on) =>
                    Icon(on ? const IconData(0x41) : const IconData(0x42)),
              ),
            ),
          ),
        ),
      );
      final wide = <double>[];
      for (final text in [1.0, 2.0]) {
        await t.pumpWidget(at(text, false));
        await t.pumpWidget(at(text, true));
        await t.pumpAndSettle();
        wide.add(t.getSize(find.byType(Icon)).width);
      }
      expect(wide.last, 2 * wide.first);
    });

    testWidgets('with Reduce Motion a symbol only fades', (t) async {
      await ready(t);
      await t.pumpWidget(at(false, still: true));
      await t.pumpAndSettle();
      await t.pumpWidget(at(true, still: true));
      for (var i = 0; i < 12; i++) {
        final seen = await see(t);
        expect(
          seen.colour(const Offset(202, 240)),
          isNot([255, 255, 255]),
          reason: 'frame $i: its full width all the time',
        );
      }
      expect(t.hasRunningAnimations, isFalse);
    });
  });

  group('counter', () {
    Widget at(num value) => stage(
      GlassCounter(
        value: value,
        format: (value) => '$value',
        style: const TextStyle(fontSize: 40, color: _black),
      ),
      color: _white,
    );

    testWidgets('only the digits that change move, the first of them first', (
      t,
    ) async {
      await ready(t);
      await t.pumpWidget(at(2398));
      await t.pumpAndSettle();
      final still = await see(t);
      await t.pumpWidget(at(2401));
      // The test's letters are as wide as they are high: four places of 40 from 140 on.
      final first = <int, int>{};
      for (var i = 0; i < 60; i++) {
        final box = (await see(t)).changed(still);
        if (box.isEmpty) continue;
        // The digit beside it is blurred, so a little of it lies over the edge.
        expect(box.left, greaterThan(170), reason: 'the 2 stands');
        for (var place = 1; place < 4; place++) {
          if (box.right > 140 + 40 * place + 8) first[place] ??= i;
        }
      }
      expect(first[1]!, lessThan(first[2]!));
      expect(first[2]!, lessThan(first[3]!));
      expect(t.hasRunningAnimations, isFalse);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('without a stagger they set out together', (t) async {
      await ready(t);
      double there(String digit) => t
          .widget<Strength>(
            find
                .ancestor(of: find.text(digit), matching: find.byType(Strength))
                .first,
          )
          .strength;
      for (final stagger in [null, Duration.zero]) {
        Widget at(int value) => stage(
          stagger == null
              ? GlassCounter(value: value)
              : GlassCounter(value: value, stagger: stagger),
        );
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(at(12));
        await t.pumpAndSettle();
        await t.pumpWidget(at(34));
        await t.pump();
        await t.pump(const Duration(milliseconds: 120));
        expect(there('3'), greaterThan(.3));
        expect(
          there('3') - there('4'),
          stagger == null ? greaterThan(.2) : closeTo(0, .001),
        );
        await t.pumpAndSettle();
      }
    });

    for (final (name, from, to, sign) in [
      ('up as it grows', 4, 5, 1),
      ('down as it falls', 5, 4, -1),
    ]) {
      testWidgets('a digit rolls $name', (t) async {
        await ready(t);
        await t.pumpWidget(at(from));
        await t.pumpAndSettle();
        final rest = t.getCenter(find.text('$from')).dy;
        await t.pumpWidget(at(to));
        await t.pump();
        await t.pump(const Duration(milliseconds: 90));
        final old = t.getCenter(find.text('$from')).dy,
            fresh = t.getCenter(find.text('$to')).dy;
        expect((rest - old) * sign, greaterThan(1));
        expect((fresh - rest) * sign, greaterThan(1));
        await t.pumpAndSettle();
        expect(t.getCenter(find.text('$to')).dy, rest);
      });
    }

    testWidgets('wider than its place it is drawn smaller', (t) async {
      await ready(t);
      Widget at(double width) => stage(
        SizedBox(
          width: width,
          child: const GlassCounter(
            value: 129800,
            style: TextStyle(fontSize: 40),
          ),
        ),
      );
      await t.pumpWidget(at(400));
      await t.pumpAndSettle();
      final whole = t.getRect(find.text('8', findRichText: true).first);
      expect(whole.height, greaterThan(38));
      await t.pumpWidget(at(80));
      await t.pumpAndSettle();
      final digit = t.getRect(find.text('8', findRichText: true).first),
          place = t.getRect(find.byType(GlassCounter));
      expect(digit.height, lessThan(whole.height / 2));
      expect(digit.right, lessThan(place.right + .5));
    });

    testWidgets('changed again on the way it ends at the last value', (
      t,
    ) async {
      await ready(t);
      await t.pumpWidget(at(98));
      for (final value in [99, 100, 1001, 7, 12]) {
        await t.pumpWidget(at(value));
        await t.pump(const Duration(milliseconds: 70));
        expect(t.takeException(), isNull);
      }
      await t.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('0'), findsNothing);
    });

    testWidgets('a digit on its way keeps its pace when others set out', (
      t,
    ) async {
      await ready(t);
      double there() => t
          .widget<Strength>(
            find
                .ancestor(of: find.text('9'), matching: find.byType(Strength))
                .first,
          )
          .strength;
      await t.pumpWidget(at(1118));
      await t.pumpAndSettle();
      await t.pumpWidget(at(1119));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      final before = there();
      expect(before, inExclusiveRange(.2, .9));
      await t.pumpWidget(at(2229));
      expect(there(), closeTo(before, .02));
      await t.pumpAndSettle();
    });

    testWidgets('a unit changes as one and stands as in a sentence', (t) async {
      await ready(t);
      for (final direction in TextDirection.values) {
        Widget at(int days) => stage(
          Directionality(
            textDirection: direction,
            child: GlassCounter(
              value: days,
              format: (days) => days == 1 ? '1 day' : '$days days',
              style: const TextStyle(fontSize: 30),
            ),
          ),
        );
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(at(1));
        await t.pumpAndSettle();
        await t.pumpWidget(at(4));
        await t.pumpAndSettle();
        final unit = t.getCenter(find.text('days')).dx,
            number = t.getCenter(find.text('4')).dx;
        expect(unit > number, direction == TextDirection.ltr);
      }
    });
  });

  group('followed list', () {
    final scroll = ScrollController();
    Widget at({
      int fresh = 0,
      bool mac = false,
      EdgeInsets pad = EdgeInsets.zero,
      double text = 1,
      Brightness brightness = Brightness.light,
    }) {
      final list = Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(padding: pad, textScaler: TextScaler.linear(text)),
          child: GlassFollowEnd(
            controller: scroll,
            newCount: fresh,
            child: ListView(
              controller: scroll,
              children: [
                for (var i = 0; i < 40; i++)
                  SizedBox(height: 40, child: Text('$i')),
              ],
            ),
          ),
        ),
      );
      return stage(
        mac ? _mac(list) : list,
        color: brightness == Brightness.light ? _white : _black,
        brightness: brightness,
      );
    }

    FinderBase<SemanticsNode> key() => find.semantics.byLabel(
      RegExp('go to the newest', caseSensitive: false),
    );

    testWidgets('its key is round glass over what covers the foot', (t) async {
      final handle = t.ensureSemantics();
      await ready(t);
      for (final (mac, across, pad) in [
        (false, 36.0, EdgeInsets.zero),
        (false, 36.0, const EdgeInsets.only(bottom: 90)),
        (true, 28.0, EdgeInsets.zero),
      ]) {
        await t.pumpWidget(at(mac: mac, pad: pad));
        await t.pumpAndSettle();
        expect(key(), findsNothing);
        await t.drag(find.byType(ListView), const Offset(0, 200));
        await t.pumpAndSettle();
        expect(key(), findsOne);
        final glass = t.getRect(find.byType(Glass).first);
        expect(glass.width, across);
        expect(glass.height, across);
        expect(glass.center.dx, 220);
        // Its glass; the room a finger has round it reaches 2 further.
        expect(glass.bottom, closeTo(480 - 12 - pad.bottom, 2));
        await t.tapAt(glass.center);
        await t.pumpAndSettle();
        expect(scroll.position.extentAfter, 0);
        expect(key(), findsNothing);
        await t.pumpWidget(const SizedBox());
      }
      handle.dispose();
    });

    testWidgets('its arrow grows with the text, as every icon in a button', (
      t,
    ) async {
      await ready(t);
      Future<double> arrow(double text) async {
        await t.pumpWidget(at(text: text));
        await t.pumpAndSettle();
        await t.drag(find.byType(ListView), const Offset(0, 200));
        await t.pumpAndSettle();
        final icon = t
            .widget<GlassButton>(find.byType(GlassButton).first)
            .icon!;
        return t.getSize(find.byWidget(icon)).width;
      }

      final once = await arrow(1);
      expect(once, 18);
      expect(await arrow(2), 2 * once);
    });

    testWidgets('it is seen over the list, light and dark', (t) async {
      await ready(t);
      for (final brightness in Brightness.values) {
        await t.pumpWidget(at(brightness: brightness));
        await t.pumpAndSettle();
        final before = await see(t);
        await t.drag(find.byType(ListView), const Offset(0, 200));
        await t.pumpAndSettle();
        scroll.jumpTo(scroll.offset);
        final seen = await see(t);
        // The arrow's stem, against the page.
        final stem = seen.at(const Offset(220, 450)),
            page = before.at(const Offset(300, 450));
        expect((stem - page).abs(), greaterThan(90), reason: brightness.name);
        await t.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a row it keeps in view stays at the top', (t) async {
      final handle = t.ensureSemantics();
      await ready(t);
      final question = GlobalKey();
      await t.pumpWidget(
        stage(
          GlassFollowEnd(
            controller: scroll,
            keepInView: question,
            child: ListView(
              controller: scroll,
              children: [
                const SizedBox(height: 700),
                SizedBox(key: question, height: 40),
                const SizedBox(height: 900),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(
        t.getTopLeft(find.byKey(question)).dy,
        closeTo(t.getTopLeft(find.byType(ListView)).dy, .5),
      );
      expect(key(), findsOne);
      await t.tapAt(t.getCenter(find.byType(Glass).first));
      await t.pumpAndSettle();
      expect(scroll.position.extentAfter, 0);
      expect(key(), findsNothing);
      handle.dispose();
    });

    testWidgets('its capsule keeps its count while it goes', (t) async {
      await ready(t);
      await t.pumpWidget(at(fresh: 3));
      await t.pumpAndSettle();
      await t.drag(find.byType(ListView), const Offset(0, 200));
      await t.pumpAndSettle();
      // Its app counts from nothing again as soon as the list follows.
      await t.pumpWidget(at());
      await t.pump(const Duration(milliseconds: 60));
      expect(find.text('3 new'), findsOne);
      expect(find.text('0 new'), findsNothing);
      await t.pumpAndSettle();
      await t.pumpWidget(at(fresh: 5));
      await t.pumpAndSettle();
      expect(find.text('5 new'), findsOne);
    });

    testWidgets('Enter on it goes back', (t) async {
      await ready(t);
      await t.pumpWidget(at(fresh: 3));
      await t.pumpAndSettle();
      await t.drag(find.byType(ListView), const Offset(0, 200));
      await t.pumpAndSettle();
      expect(find.text('3 new'), findsOne);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(scroll.position.extentAfter, 0);
    });
  });

  group('rows', () {
    // Rows of 40 with a mark of their own each, a beside b beside c.
    const marks = {
      'a': (Color(0xFFFF0000), 0.0),
      'b': (Color(0xFF00FF00), 40.0),
      'c': (Color(0xFF0000FF), 80.0),
    };
    Widget at(List<String> items, {Color? background}) => stage(
      SizedBox(
        width: 120,
        child: GlassAnimatedRows<String>(
          items: items,
          background: background,
          itemBuilder: (context, name) => SizedBox(
            key: ValueKey(name),
            height: 40,
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.only(left: marks[name]!.$2),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: ColoredBox(color: marks[name]!.$1),
                ),
              ),
            ),
          ),
        ),
      ),
      color: _white,
    );
    // Whether the mark of [name] is seen at the height [y].
    bool there(Seen seen, Rect all, String name, double y) => seen
        .colour(Offset(all.left + marks[name]!.$2 + 20, y))
        .any((c) => c < 240);

    testWidgets('one that comes or goes ends where the others have got to', (
      t,
    ) async {
      await ready(t);
      for (final (before, after) in [
        (['a', 'c'], ['a', 'b', 'c']),
        (['a', 'b', 'c'], ['a', 'c']),
      ]) {
        await t.pumpWidget(at(before));
        await t.pumpAndSettle();
        await t.pumpWidget(at(after));
        await t.pump(const Duration(milliseconds: 60));
        await t.pump(const Duration(milliseconds: 16));
        final seen = await see(t),
            all = t.getRect(find.byType(GlassAnimatedRows<String>)),
            edge = t.getRect(find.byKey(const ValueKey('c'))).top;
        expect(edge, inExclusiveRange(all.top + 45, all.top + 75));
        expect(there(seen, all, 'b', all.top + 42), isTrue);
        expect(there(seen, all, 'b', edge - 3), isTrue);
        expect(there(seen, all, 'b', edge + 3), isFalse);
        await t.pumpAndSettle();
        await t.pumpWidget(const SizedBox());
      }
    });

    testWidgets('with a ground one that moves covers those it passes', (
      t,
    ) async {
      await ready(t);
      for (final (ground, both) in [(null, true), (_white, false)]) {
        await t.pumpWidget(at(['a', 'b', 'c'], background: ground));
        await t.pumpAndSettle();
        final all = t.getRect(find.byType(GlassAnimatedRows<String>));
        await t.pumpWidget(at(['c', 'a', 'b'], background: ground));
        await t.pump(const Duration(milliseconds: 60));
        await t.pump(const Duration(milliseconds: 16));
        final seen = await see(t),
            shared = t
                .getRect(find.byKey(const ValueKey('b')))
                .intersect(t.getRect(find.byKey(const ValueKey('c'))));
        expect(shared.height, greaterThan(6));
        expect(
          there(seen, all, 'b', shared.center.dy) &&
              there(seen, all, 'c', shared.center.dy),
          both,
        );
        await t.pumpAndSettle();
        await t.pumpWidget(const SizedBox());
      }
    });
  });

  group('work mark', () {
    testWidgets('its discs are the accent, the green and the red', (t) async {
      await ready(t);
      for (final (state, light, dark) in [
        (RawWorkState.done, [0x34, 0xC7, 0x59], [0x30, 0xD1, 0x58]),
        (RawWorkState.failed, [0xFF, 0x38, 0x3C], [0xFF, 0x42, 0x45]),
      ]) {
        for (final (brightness, want) in [
          (Brightness.light, light),
          (Brightness.dark, dark),
        ]) {
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(
            stage(
              GlassWorkMark(state: state, size: 40),
              color: brightness == Brightness.light ? _white : _black,
              brightness: brightness,
            ),
          );
          await t.pumpAndSettle();
          final seen = await see(t);
          expect(seen.colour(const Offset(206, 240)), want);
          // The sign on it is white.
          final sign = state == RawWorkState.done
              ? const Offset(217, 247)
              : const Offset(220, 234);
          expect(seen.colour(sign), everyElement(greaterThan(235)));
        }
      }
    });

    testWidgets('its question mark needs no font and turns round in Arabic', (
      t,
    ) async {
      await ready(t);
      // The lower half of the hook, and the same place on the other side.
      const right = Offset(223.6, 237.4), left = Offset(216.4, 237.4);
      for (final (locale, on, off) in const [
        (Locale('en'), right, left),
        (Locale('ar'), left, right),
      ]) {
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          stage(
            Localizations(
              locale: locale,
              delegates: const [DefaultWidgetsLocalizations.delegate],
              child: const Center(
                widthFactor: 1,
                heightFactor: 1,
                child: GlassWorkMark(state: RawWorkState.needsYou, size: 40),
              ),
            ),
            color: _white,
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t);
        expect(seen.colour(on)[0], greaterThan(200), reason: '$locale');
        expect(seen.colour(off)[0], lessThan(40), reason: '$locale');
        // Its dot.
        expect(seen.colour(const Offset(220, 248.2))[0], greaterThan(235));
      }
    });

    testWidgets(
      '16 wide with a Mac\'s sizes, 20 else, and grows with the words',
      (t) async {
        await ready(t);
        const mark = GlassWorkMark(state: RawWorkState.paused);
        for (final (part, text, across) in [
          (mark, 1.0, 20.0),
          (_mac(mark), 1.0, 16.0),
          (mark, 2.0, 40.0),
        ]) {
          await t.pumpWidget(stage(part, text: text));
          expect(t.getSize(find.byType(GlassWorkMark)), Size.square(across));
        }
      },
    );

    testWidgets('only work turns, and not with Reduce Motion', (t) async {
      await ready(t);
      for (final state in RawWorkState.values) {
        for (final still in [false, true]) {
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(
            stage(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(disableAnimations: still),
                  child: GlassWorkMark(state: state),
                ),
              ),
            ),
          );
          await t.pump(const Duration(seconds: 1));
          expect(
            t.hasRunningAnimations,
            state == RawWorkState.working && !still,
            reason: '$state, still: $still',
          );
        }
      }
      await t.pumpWidget(const SizedBox());
    });
  });

  group('code', () {
    testWidgets('13 high on a phone and on a Mac', (t) async {
      await ready(t);
      for (final mac in [false, true]) {
        final code = SizedBox(width: 300, child: GlassCodeBlock('run'));
        await t.pumpWidget(stage(mac ? _mac(code) : code));
        await t.pumpAndSettle();
        final words = t.renderObject<RenderParagraph>(
          find.descendant(
            of: find.byType(GlassCodeBlock),
            matching: find.textContaining('run', findRichText: true),
          ),
        );
        expect(words.text.style!.fontSize, 13);
        await t.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a grey ground, green and red under the changes', (t) async {
      await ready(t);
      for (final (brightness, page) in [
        (Brightness.light, _white),
        (Brightness.dark, _black),
      ]) {
        await t.pumpWidget(
          stage(
            const SizedBox(
              width: 300,
              child: GlassCodeBlock.lines([
                RawCodeLine('a'),
                RawCodeLine('b', change: RawLineChange.added),
                RawCodeLine('c', change: RawLineChange.removed),
              ], copyable: false),
            ),
            color: page,
            brightness: brightness,
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t), box = t.getRect(find.byType(GlassCodeBlock));
        List<int> under(String letter) => seen.colour(
          Offset(box.right - 30, t.getCenter(find.textContaining(letter)).dy),
        );
        final plain = under('a'), green = under('b'), red = under('c');
        final (paper, ground) = brightness == Brightness.light
            ? (255, 239)
            : (0, 29);
        expect(plain[0], closeTo(ground, 1));
        expect(plain[1], closeTo(ground, 1));
        expect(seen.colour(box.topLeft + const Offset(1, 1)), [
          paper,
          paper,
          paper,
        ]);
        expect(green[1] - green[0], greaterThan(18));
        expect(red[0] - red[1], greaterThan(18));
      }
    });

    testWidgets('Tab stops at lines wider than it, and the arrows move them', (
      t,
    ) async {
      await ready(t);
      for (final (code, stops) in [('ab', false), ('ab ' * 30, true)]) {
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          stage(
            SizedBox(width: 240, child: GlassCodeBlock(code, copyable: false)),
            color: _white,
          ),
        );
        await t.pumpAndSettle();
        final words = find.textContaining('ab', findRichText: true).first,
            left = t.getTopLeft(words).dx,
            still = await see(t);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        final ring = (await see(t)).changed(still);
        expect(ring.isEmpty, !stops, reason: code);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.pumpAndSettle();
        expect(t.getTopLeft(words).dx, lessThanOrEqualTo(left));
        expect(t.getTopLeft(words).dx < left - 20, stops);
        if (stops) {
          // The ring is round all of it, not only its lines.
          final box = t.getRect(find.byType(GlassCodeBlock));
          expect(ring.left, closeTo(box.left, 5));
          expect(ring.right, closeTo(box.right, 5));
          expect(ring.top, closeTo(box.top, 5));
          expect(ring.bottom, closeTo(box.bottom, 5));
        }
      }
    });

    testWidgets('words can run from right to left', (t) async {
      await ready(t);
      for (final direction in [null, TextDirection.rtl]) {
        await t.pumpWidget(
          stage(
            SizedBox(
              width: 240,
              child: GlassCodeBlock('ab', textDirection: direction),
            ),
          ),
        );
        await t.pumpAndSettle();
        final box = t.getRect(find.byType(GlassCodeBlock)),
            words = t.getRect(find.textContaining('ab', findRichText: true));
        expect(
          direction == null ? words.left - box.left : box.right - words.right,
          closeTo(16, 1),
        );
      }
    });

    testWidgets('the key copies with Space and says so', (t) async {
      await ready(t);
      final calls = <MethodCall>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call);
          return null;
        },
      );
      addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      var copied = 0;
      await t.pumpWidget(
        stage(
          SizedBox(
            width: 340,
            child: GlassCodeBlock(
              'flutter pub get',
              label: 'Terminal',
              onCopy: () => copied++,
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsOne);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pump(const Duration(milliseconds: 700));
      await t.pump();
      expect(copied, 1);
      expect(
        calls
            .where((call) => call.method == 'Clipboard.setData')
            .single
            .arguments,
        {'text': 'flutter pub get'},
      );
      expect(find.text('Copied'), findsOne);
      await t.pump(const Duration(seconds: 3));
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsOne);
      expect(find.text('Copied'), findsNothing);
    });
  });

  group('sound', () {
    Widget at({
      Duration position = const Duration(seconds: 5),
      ValueChanged<Duration>? onSeek,
      TextDirection way = TextDirection.ltr,
      Brightness brightness = Brightness.light,
    }) => stage(
      SizedBox(
        width: 200,
        child: GlassSoundBars(
          levels: const [1],
          position: position,
          duration: const Duration(seconds: 10),
          onSeek: onSeek,
        ),
      ),
      color: brightness == Brightness.light ? _white : _black,
      brightness: brightness,
      way: way,
    );

    // The colours of the bars in the row's middle, from the left.
    Future<List<List<int>>> bars(WidgetTester t, List<int> page) async {
      final seen = await see(t), found = <List<int>>[];
      for (var x = 122; x < 320; x += 5) {
        final c = seen.colour(Offset(x + .5, 240));
        if ('$c' != '$page') found.add(c);
      }
      return found;
    }

    testWidgets(
      'heard in the accent, still to come in grey, from the side reading starts',
      (t) async {
        await ready(t);
        for (final (brightness, page, blue) in [
          (Brightness.light, [255, 255, 255], [0x00, 0x88, 0xFF]),
          (Brightness.dark, [0, 0, 0], [0x00, 0x91, 0xFF]),
        ]) {
          for (final way in TextDirection.values) {
            await t.pumpWidget(at(brightness: brightness, way: way));
            await t.pumpAndSettle();
            final seen = await bars(t, page);
            expect(seen.length, 40);
            final heard = way == TextDirection.ltr ? seen.first : seen.last,
                ahead = way == TextDirection.ltr ? seen.last : seen.first;
            expect(heard, blue, reason: '${brightness.name} ${way.name}');
            expect((ahead[0] - ahead[1]).abs(), lessThan(4));
          }
        }
      },
    );

    testWidgets('the arrow keys move through it', (t) async {
      await ready(t);
      var at1 = const Duration(seconds: 5);
      await t.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) =>
              at(position: at1, onSeek: (to) => setState(() => at1 = to)),
        ),
      );
      await t.pumpAndSettle();
      final plain = await see(t);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final ring = (await see(t)).changed(plain),
          box = t.getRect(find.byType(GlassSoundBars));
      expect(ring.left, lessThan(box.left));
      expect(ring.bottom, greaterThan(box.bottom));
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pumpAndSettle();
      expect(at1, const Duration(seconds: 6));
    });
  });

  testWidgets('arriving words clear out of a blur where they stand', (t) async {
    await ready(t);
    Widget at(String text, bool done) => stage(
      SizedBox(
        width: 400,
        child: GlassArrivingText(
          text,
          done: done,
          style: const TextStyle(fontSize: 20, color: _black),
        ),
      ),
      color: _white,
    );
    await t.pumpWidget(at('one two ', false));
    await t.pump(const Duration(seconds: 1));
    final before = await see(t);
    await t.pumpWidget(at('one two three', true));
    final mid = await seeLast(t, 6);
    await t.pumpAndSettle();
    final after = await see(t);
    final word = after.changed(before);
    expect(word.left, greaterThanOrEqualTo(20 + 8 * 20 - 2));
    // Half way it is paler and reaches a little past its letters.
    expect(mid.at(word.center), greaterThan(after.at(word.center) + 20));
    expect(mid.changed(before, by: 3).height, greaterThan(word.height));
  });
}
