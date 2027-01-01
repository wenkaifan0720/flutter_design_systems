import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/built_in_words.dart';
import 'package:liquid_glass_design_ui/src/plain_colour.dart';

// The words the parts have on their own come in the app's language, unless the app gives them.
void main() {
  Future<BuildContext> show(
    WidgetTester t,
    Locale locale,
    Widget child, {
    Size size = const Size(1200, 900),
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    late BuildContext at;
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      GlassApp(
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: GlassScope(
          child: Builder(
            builder: (context) {
              at = context;
              return Center(child: child);
            },
          ),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    return at;
  }

  List<String> all(BuiltInWords w) => [
    w.showSidebar,
    w.hideSidebar,
    w.reorder,
    w.noResultsFor('Oslo'),
    w.checkSpelling,
    w.typeCommand,
    w.noCommands,
    w.time,
    w.grid,
    w.spectrum,
    w.sliders,
    w.opacity,
    w.red,
    w.green,
    w.blue,
    w.hex,
    w.save,
    w.eyedropper,
    w.inProgress,
    w.dropFiles,
    w.choose,
    w.select,
    w.find,
    w.replace,
    w.findReplace,
    w.wholeWords,
    w.matchCase,
    w.searchOptions,
    w.previousResult,
    w.nextResult,
    w.replaceAll,
    w.resultOf('3', '14'),
    w.tabs('4'),
    w.customizeToolbar,
    w.removeFromToolbar,
    w.dragToToolbar,
    w.useDefaultSet,
    w.inToolbar,
    w.showAsList,
    w.showAsIcons,
    w.dontAskAgain,
    w.help,
    w.halfScreen,
    w.fullScreen,
  ];

  List<String> colours(BuildContext at) => BuiltInWords.of(at).colours;

  testWidgets('every language of ui_core has words of its own', (t) async {
    final english = all(
      BuiltInWords.of(await show(t, const Locale('en'), const SizedBox())),
    );
    final seen = <String>{english.join()};
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      if (locale.languageCode == 'en') continue;
      final words = all(
        BuiltInWords.of(await show(t, locale, const SizedBox())),
      );
      expect(words, everyElement(isNotEmpty), reason: '$locale');
      expect(words[3], contains('Oslo'), reason: '$locale');
      expect(
        colours(await show(t, locale, const SizedBox())).toSet(),
        hasLength(PlainColour.values.length),
        reason: '$locale: a name for each colour, none twice',
      );
      expect(seen.add(words.join()), isTrue, reason: '$locale repeats another');
      // A word or two may be the same in both, as "Grid" in Malay.
      final same = [
        for (final (i, word) in words.indexed)
          if (word == english[i]) word,
      ];
      expect(same.length, lessThan(5), reason: '$locale: $same');
    }
  });

  testWidgets("without ui_core's words in the app, all are English", (t) async {
    late BuildContext at;
    await t.pumpWidget(
      Localizations(
        locale: const Locale('de'),
        delegates: const [DefaultWidgetsLocalizations.delegate],
        child: Builder(
          builder: (context) {
            at = context;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(RawWidgetsLocalizations.of(at).backButtonTooltip, 'Back');
    expect(BuiltInWords.of(at).time, 'Time');
  });

  // What is shown and what a screen reader hears.
  Set<String> said(WidgetTester t) {
    final out = <String>{
      for (final e in find.byType(Text).evaluate())
        if ((e.widget as Text).data case final s?) s,
    };
    void visit(SemanticsNode node) {
      out
        ..add(node.label)
        ..add(node.value)
        ..add(node.hint);
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(
      t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
    );
    return {
      for (final s in out) ...[s, ...s.split('\n')],
    };
  }

  Widget line(List<Widget> children) =>
      Row(mainAxisSize: MainAxisSize.min, children: children);

  final parts = <String, (Widget Function(), List<String>)>{
    'a bar': (
      () => GlassNavigationBar(
        title: const Text('Mail'),
        leading: [
          GlassButtonGroup(
            items: [
              GlassBarItem.back(onPressed: () {}),
              GlassBarItem.sidebar(onPressed: () {}),
            ],
          ),
        ],
      ),
      ['Zurück', 'Seitenleiste einblenden'],
    ),
    'a search field': (
      () => SizedBox(
        width: 300,
        child: GlassSearchField(
          controller: TextEditingController(text: 'x'),
          autofocus: true,
          onClose: () {},
        ),
      ),
      ['Leeren', 'Schließen'],
    ),
    'an empty search field': (
      () => const SizedBox(width: 300, child: GlassSearchField()),
      ['Suchen'],
    ),
    'a search without results': (
      () => GlassEmptyState.search(text: 'Oslo'),
      [
        'Keine Ergebnisse für „Oslo“',
        'Schreibweise prüfen oder anders suchen.',
      ],
    ),
    'an empty search': (GlassEmptyState.search, ['Keine Ergebnisse']),
    'a tag': (
      () => GlassTag(label: const Text('Rot'), onDeleted: () {}),
      ['Entfernen'],
    ),
    'a spinner': (() => const GlassSpinner(), ['In Arbeit']),
    'a place for files': (
      () => SizedBox(width: 400, child: GlassFileDrop(onChoose: () {})),
      ['Dateien hier ablegen', 'Auswählen'],
    ),
    'a calendar with its time': (
      () => SizedBox(
        width: 408,
        child: GlassCalendar(
          value: DateTime(2026, 3, 9, 15, 30),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          showTime: true,
          onChanged: (_) {},
        ),
      ),
      ['Uhrzeit', '15:30'],
    ),
    'a colour picker': (
      () => SizedBox(
        width: 400,
        child: GlassColorPicker(
          value: const Color(0xFF0088FF),
          onChanged: (_) {},
          onEyedropper: () {},
          mode: GlassColorPickerMode.sliders,
        ),
      ),
      ['Raster', 'Spektrum', 'Regler', 'Pipette', 'sRGB-Hexfarbe #'],
    ),
    'a command palette': (
      () => RawPlatformScope(
        platform: TargetPlatform.iOS,
        child: SizedBox(
          width: 400,
          child: GlassCommandPalette(
            commands: [
              GlassCommand(
                label: 'Neu',
                shortcut: const SingleActivator(
                  LogicalKeyboardKey.enter,
                  shift: true,
                  meta: true,
                ),
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
      ['Befehl eingeben', 'Umschalttaste Befehl Eingabetaste'],
    ),
    'an empty command palette': (
      () =>
          const SizedBox(width: 400, child: GlassCommandPalette(commands: [])),
      ['Keine Befehle'],
    ),
    'a list to put in order': (
      () => GlassReorderableSection<String>(
        items: const ['Eins', 'Zwei'],
        onReorder: (_, _) {},
        labelOf: (item) => item,
        itemBuilder: (context, item, grabber) =>
            GlassListRow(title: Text(item), trailing: grabber),
      ),
      ['Reihenfolge ändern'],
    ),
  };
  for (final MapEntry(key: name, value: (part, words)) in parts.entries) {
    testWidgets('$name in German', (t) async {
      final heard = t.ensureSemantics();
      await show(t, const Locale('de'), part());
      final got = said(t);
      for (final word in words) {
        expect(
          got.any((s) => s.contains(word)),
          isTrue,
          reason: '"$word" is not among $got',
        );
      }
      heard.dispose();
    });
  }

  testWidgets("a split view's buttons in German, or as the app words them", (
    t,
  ) async {
    final heard = t.ensureSemantics();
    Widget view({String? hide}) => GlassSplitView(
      hideSidebarLabel: hide,
      sidebar: GlassSidebar<int>(
        title: const Text('Post'),
        value: 0,
        onChanged: (_) {},
        sections: const [],
      ),
      detail: const SizedBox(),
    );
    await show(t, const Locale('de'), view());
    expect(said(t), contains('Seitenleiste ausblenden'));
    await show(t, const Locale('de'), view(hide: 'Weg damit'));
    expect(said(t), contains('Weg damit'));
    expect(said(t), isNot(contains('Seitenleiste ausblenden')));
    heard.dispose();
  });

  testWidgets("words the app gives stay, the others are the language's", (
    t,
  ) async {
    await show(
      t,
      const Locale('fr'),
      line([
        GlassEmptyState.search(
          text: 'Oslo',
          words: GlassEmptyStateWords(noResultsFor: (s) => 'Pas de $s ici'),
        ),
      ]),
    );
    expect(find.text('Pas de Oslo ici'), findsOneWidget);
    expect(
      find.text('Vérifiez l’orthographe ou essayez une autre recherche.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'counts and numbers of steps and pages are in the digits of the language',
    (t) async {
      Widget parts() => line([
        const GlassBadge(count: 1204, child: SizedBox.square(dimension: 44)),
        const SizedBox(
          width: 600,
          child: GlassStepProgress(steps: ['A', 'B', 'C'], index: 1),
        ),
        GlassPagination(index: 0, count: 3, onChanged: (_) {}),
      ]);
      await show(t, const Locale('ar'), parts());
      for (final words in ['١٬٢٠٤', '٢', '٣']) {
        expect(find.text(words), findsAtLeast(1), reason: words);
      }
      expect(find.textContaining(RegExp('[0-9]')), findsNothing);
      await show(t, const Locale('en'), parts());
      expect(find.text('1,204'), findsOneWidget);
    },
  );
}
