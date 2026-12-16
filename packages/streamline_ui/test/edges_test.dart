// What stands side by side or one over the other lines up: fields of one
// height, headings on their panel's edge, figures in windows of one height.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('every field of one line has one height at $scale', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1200, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final search = TextEditingController(text: 'Porto');
      addTearDown(search.dispose);
      final fields = <Widget>[
        const StreamlineTextField(hintText: 'Name'),
        StreamlineTextField(
          hintText: 'Code',
          leading: const StreamlineIcon(StreamlineIcons.search),
          trailing: StreamlineFieldButton(
            icon: const StreamlineIcon(StreamlineIcons.copy),
            semanticLabel: 'Copy',
            onPressed: () {},
          ),
        ),
        const StreamlineSearchField(),
        StreamlineSearchField(controller: search),
        const StreamlinePasswordField(label: null),
        StreamlineNumberField(value: 2, onChanged: (_) {}),
        StreamlineSelect<int>(
          value: 1,
          onChanged: (_) {},
          items: const [StreamlineSelectItem(value: 1, label: 'One')],
        ),
        StreamlineMultiSelect<int>(
          values: const {1},
          onChanged: (_) {},
          items: const [StreamlineSelectItem(value: 1, label: 'One')],
        ),
        StreamlineCombobox<String>(
          options: const ['Porto'],
          value: null,
          onSelected: (_) {},
          displayStringForOption: (o) => o,
        ),
        const StreamlineInputGroup(prefix: '€', suffix: 'per seat'),
        StreamlineTagInput<String>(values: const [], onChanged: (_) {}),
        StreamlineTagInput<String>(values: const ['Sea'], onChanged: (_) {}),
        StreamlineDatePicker(
          value: DateTime(2026, 11, 12),
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          onChanged: (_) {},
        ),
        StreamlineTimePicker(
          value: const StreamlineTimeOfDay(hour: 9, minute: 30),
          onChanged: (_) {},
        ),
        StreamlineDateField(value: DateTime(2026, 11, 12), onChanged: (_) {}),
        StreamlineTimeField(
          value: const StreamlineTimeOfDay(hour: 9, minute: 30),
          onChanged: (_) {},
        ),
      ];
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 480,
            child: Column(mainAxisSize: MainAxisSize.min, children: fields),
          ),
          textScale: scale,
        ),
      );
      await tester.pumpAndSettle();
      double height(Widget f) => tester.getSize(find.byWidget(f)).height;
      expect(
        [
          for (final (i, f) in fields.indexed)
            if (height(f) != height(fields.first))
              '$i ${f.runtimeType}: ${height(f)}',
        ],
        isEmpty,
        reason: 'a text field is ${height(fields.first)}',
      );
    });
  }

  testWidgets('a time that is typed reads as it is written at rest', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: StreamlineTimeField(
            value: const StreamlineTimeOfDay(hour: 9, minute: 30),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    double apart(String a, String b) =>
        tester.getRect(find.text(b)).left - tester.getRect(find.text(a)).right;
    // A word's space before AM, none round the colon.
    final space = tester.getSize(find.text('\u{A0}')).width;
    expect(apart('30', 'AM'), moreOrLessEquals(space, epsilon: 0.5));
    expect(space, greaterThan(2));
    expect(apart(':', '30'), moreOrLessEquals(0, epsilon: 0.5));
  });

  for (final rail in [true, false]) {
    testWidgets('a ${rail ? 'rail' : 'bar'} shows its names whole in large '
        'type', (tester) async {
      const places = [
        StreamlineDestination(
          icon: StreamlineIcon(StreamlineIcons.home),
          label: 'Home',
        ),
        StreamlineDestination(
          icon: StreamlineIcon(StreamlineIcons.search),
          label: 'Messages',
        ),
      ];
      await tester.pumpWidget(
        host(
          rail
              ? StreamlineNavigationRail(
                  destinations: places,
                  selectedIndex: 0,
                  onDestinationSelected: (_) {},
                )
              : SizedBox(
                  width: 240,
                  child: StreamlineNavigationBar(
                    destinations: places,
                    selectedIndex: 0,
                    onDestinationSelected: (_) {},
                  ),
                ),
          textScale: 2,
        ),
      );
      await tester.pumpAndSettle();
      RenderParagraph name(String n) =>
          tester.renderObject<RenderParagraph>(find.text(n));
      for (final p in places) {
        expect(name(p.label).didExceedMaxLines, isFalse, reason: p.label);
      }
      // Of one size in one row of places.
      double line(String n) => tester.getRect(find.text(n)).height;
      expect(line('Home'), moreOrLessEquals(line('Messages')));
    });
  }

  testWidgets('figures stand in windows of one height, whole or stepped down', (
    tester,
  ) async {
    const stats = [
      StreamlineStat(label: 'Refunds', value: r'$310'),
      StreamlineStat(label: 'Revenue', value: r'$12,400,000'),
    ];
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 420,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final s in stats) Expanded(child: s)],
          ),
        ),
        textScale: 2,
      ),
    );
    await tester.pumpAndSettle();
    final windows = find.byType(StreamlineReadout);
    expect(
      tester.getSize(windows.first).height,
      tester.getSize(windows.last).height,
    );
  });

  for (final rtl in [false, true]) {
    testWidgets('a heading and a note stand on their panel\'s edge'
        '${rtl ? ', right to left' : ''}', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 320,
            child: StreamlineListGroup(
              header: StreamlineSectionHeader(title: 'Seat'),
              footer: Text('Chosen at the gate'),
              children: [StreamlineListTile(title: Text('Window'))],
            ),
          ),
          rtl: rtl,
        ),
      );
      await tester.pumpAndSettle();
      double start(Finder f) =>
          rtl ? tester.getRect(f).right : tester.getRect(f).left;
      final edge = start(find.byType(StreamlineListGroup));
      expect(start(find.text('SEAT')), edge);
      expect(start(find.text('Chosen at the gate')), edge);
    });
  }

  testWidgets('the keys at the end of fields stand one over the other', (
    tester,
  ) async {
    final fields = [
      const StreamlinePasswordField(),
      StreamlineNumberField(value: 2, onChanged: (_) {}),
      StreamlineSelect<int>(
        value: 1,
        onChanged: (_) {},
        items: const [StreamlineSelectItem(value: 1, label: 'One')],
      ),
      StreamlineInputGroup(
        trailing: StreamlineFieldButton(
          icon: const StreamlineIcon(StreamlineIcons.copy),
          semanticLabel: 'Copy',
          onPressed: () {},
        ),
      ),
    ];
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: Column(mainAxisSize: MainAxisSize.min, children: fields),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect([
      for (final f in fields)
        tester
            .getRect(
              _keyOf(
                find
                    .descendant(
                      of: find.byWidget(f),
                      matching: find.byType(StreamlineIcon),
                    )
                    .last,
              ),
            )
            .right,
    ], everyElement(tester.getRect(find.byWidget(fields.first)).right - 8));
  });

  testWidgets('an icon in large type stays within its key', (tester) async {
    const home = StreamlineIcon(StreamlineIcons.home);
    const places = [
      StreamlineDestination(icon: home, label: 'Home'),
      StreamlineDestination(icon: home, label: 'Trips'),
    ];
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const StreamlinePasswordField(),
              StreamlineNumberField(value: 2, onChanged: (_) {}),
              StreamlineSelect<int>(
                value: 1,
                onChanged: (_) {},
                items: const [StreamlineSelectItem(value: 1, label: 'One')],
              ),
              for (final small in [true, false])
                StreamlineIconButton(
                  icon: home,
                  small: small,
                  semanticLabel: 'Home',
                  onPressed: () {},
                ),
              StreamlineNavigationBar(
                destinations: places,
                selectedIndex: 0,
                onDestinationSelected: (_) {},
              ),
            ],
          ),
        ),
        textScale: 2,
      ),
    );
    await tester.pumpAndSettle();
    final icons = find.byType(StreamlineIcon);
    expect(icons, findsNWidgets(8));
    for (var i = 0; i < 8; i++) {
      final icon = tester.getSize(icons.at(i)).height;
      // A place's plate is 34 high, in a part as high as its name too.
      final key = i < 6 ? tester.getSize(_keyOf(icons.at(i))).height : 34;
      expect(icon, greaterThan(16), reason: '$i');
      expect(icon, lessThanOrEqualTo(key * 0.8), reason: '$i in $key');
    }
  });
}

/// The face [icon] is printed on.
Finder _keyOf(Finder icon) => find
    .ancestor(
      of: icon,
      matching: find.byWidgetPredicate(
        (w) => '${w.runtimeType}' == 'MetalPart',
      ),
    )
    .first;
