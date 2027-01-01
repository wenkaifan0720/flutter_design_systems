// A tree with check boxes, folders that load as they open, and items that are
// selected although others are inside them; on the web, on Windows and on a
// phone, with the sizes of WinUI's TreeView and Fluent UI's TreeItem.
import 'dart:async';
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/components/checkbox/checkbox.dart'
    show Fluent2CheckboxFace;
import 'package:fluent2_design_ui/src/fluent2_design/parts/windows.dart'
    show Fluent2WinAccent, Fluent2WinColors;

const _items = [
  Fluent2TreeItem(
    'design',
    'Design',
    children: [
      Fluent2TreeItem(
        'brand',
        'Brand',
        children: [
          Fluent2TreeItem('logo', 'Logo.svg'),
          Fluent2TreeItem('guide', 'Guide.pdf'),
        ],
      ),
      Fluent2TreeItem('brief', 'Brief.docx'),
    ],
  ),
  Fluent2TreeItem('notes', 'Notes.txt'),
];

const _photos = [
  Fluent2TreeItem<String>('photos', 'Photos', loadsChildren: true),
];

// An app with a tree, which takes what the tree tells it unless it [refuses].
class _Files extends StatefulWidget {
  const _Files({
    this.items = _items,
    this.value,
    this.selected,
    this.expanded,
    this.initiallyExpanded,
    this.selectsBranches = false,
    this.opensFiles = true,
    this.canCheck = true,
    this.refuses = false,
    this.onLoad,
    this.style,
  });

  final List<Fluent2TreeItem<String>> items;
  final String? value;
  final Set<String>? selected, expanded, initiallyExpanded;
  final bool selectsBranches, opensFiles, canCheck, refuses;
  final Future<void> Function(_FilesState app, String value)? onLoad;
  final Fluent2Style? style;

  @override
  State<_Files> createState() => _FilesState();
}

class _FilesState extends State<_Files> {
  late List<Fluent2TreeItem<String>> items = widget.items;
  late String? value = widget.value;
  late Set<String>? selected = widget.selected, expanded = widget.expanded;
  final did = <String>[];

  void now(VoidCallback change) => setState(change);

  @override
  Widget build(BuildContext context) => Fluent2Tree<String>(
    semanticLabel: 'Files',
    items: items,
    value: value,
    selected: selected,
    expanded: expanded,
    initiallyExpanded: widget.initiallyExpanded,
    selectsBranches: widget.selectsBranches,
    style: widget.style,
    onChanged: !widget.opensFiles
        ? null
        : (v) {
            did.add('open $v');
            if (!widget.refuses) setState(() => value = v);
          },
    onSelectionChanged: !widget.canCheck
        ? null
        : (v) {
            did.add('check ${(v.toList()..sort()).join(' ')}');
            if (!widget.refuses) setState(() => selected = v);
          },
    onExpansionChanged: (v, open) {
      did.add('${open ? 'unfold' : 'fold'} $v');
      if (expanded != null && !widget.refuses) {
        setState(
          () =>
              expanded = open ? {...expanded!, v} : ({...expanded!}..remove(v)),
        );
      }
    },
    onLoad: switch (widget.onLoad) {
      null => null,
      final load => (v) {
        did.add('load $v');
        return load(this, v);
      },
    },
  );
}

Future<_FilesState> _pump(
  WidgetTester t,
  _Files files, {
  Fluent2Device device = Fluent2Device.web,
  Brightness brightness = Brightness.light,
  bool isRtl = false,
}) async {
  t.view
    ..physicalSize = const Size(600, 800)
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    Fluent2App(
      device: device,
      brightness: brightness,
      home: Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 400, child: files),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
  return t.state(find.byType(_Files));
}

// What stands in the row of [label]: its background, its arrow, its box.
Finder _row(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(Row)).first;
Finder _in(String label, Type type) =>
    find.descendant(of: _row(label), matching: find.byType(type));
Finder _arrow(String label) =>
    find.descendant(of: _row(label), matching: find.byIcon(_chevron));
const _chevron = Fluent2Icons.chevronRight12;

bool? _box(WidgetTester t, String label) =>
    t.widget<Fluent2CheckboxFace>(_in(label, Fluent2CheckboxFace)).value;

(Rect, Color?) _face(WidgetTester t, String label) {
  final box = find
      .ancestor(of: _row(label), matching: find.byType(DecoratedBox))
      .first;
  return (
    t.getRect(box),
    (t.widget<DecoratedBox>(box).decoration as BoxDecoration).color,
  );
}

SemanticsNode _said(String label) =>
    find.semantics.byLabel(label).evaluate().single;

void main() {
  group('what a press does', () {
    testWidgets('an item with others inside opens, and only its arrow does '
        'where it can be selected', (t) async {
      var app = await _pump(t, const _Files());
      await t.tap(find.text('Design'));
      await t.pumpAndSettle();
      await t.tap(find.text('Brief.docx'));
      await t.pumpAndSettle();
      expect(app.did, ['unfold design', 'open brief']);

      await t.pumpWidget(const SizedBox());
      app = await _pump(t, const _Files(selectsBranches: true));
      await t.tap(find.text('Design'));
      await t.pumpAndSettle();
      expect(app.did, ['open design']);
      expect(find.text('Brief.docx'), findsNothing);
      await t.tap(_arrow('Design'));
      await t.pumpAndSettle();
      expect(app.did.last, 'unfold design');
      expect(find.text('Brief.docx'), findsOne);
      await t.tap(_arrow('Design'));
      await t.pumpAndSettle();
      expect(app.did, ['open design', 'unfold design', 'fold design']);
    });

    testWidgets('a check box checks all items inside, and shows a part', (
      t,
    ) async {
      final app = await _pump(
        t,
        const _Files(
          selected: {},
          opensFiles: false,
          initiallyExpanded: {'design', 'brand'},
        ),
      );
      await t.tap(_in('Brand', Fluent2CheckboxFace));
      await t.pumpAndSettle();
      expect(app.did, ['check brand guide logo']);
      expect(
        [
          for (final l in ['Design', 'Brand', 'Logo.svg', 'Brief.docx'])
            _box(t, l),
        ],
        [null, true, true, false],
      );
      // An item without others is checked by a press anywhere on it.
      await t.tap(find.text('Brief.docx'));
      await t.pumpAndSettle();
      expect(app.did.last, 'check brand brief design guide logo');
      expect(_box(t, 'Design'), true);
      await t.tap(find.text('Logo.svg'));
      await t.pumpAndSettle();
      expect(app.selected, {'brief', 'guide'});
      expect(_box(t, 'Brand'), null);
      // One with others opens and closes.
      await t.tap(find.text('Brand'));
      await t.pumpAndSettle();
      expect(app.did.last, 'fold brand');
    });

    testWidgets('with both, a press opens the file and the box checks it', (
      t,
    ) async {
      final app = await _pump(t, const _Files(selected: {}));
      await t.tap(find.text('Notes.txt'));
      await t.pumpAndSettle();
      await t.tap(_in('Notes.txt', Fluent2CheckboxFace));
      await t.pumpAndSettle();
      expect(app.did, ['open notes', 'check notes']);
    });

    testWidgets('the keyboard opens with Enter and checks with Space', (
      t,
    ) async {
      final app = await _pump(t, const _Files(selected: {}));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.end);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(app.did, [
        'unfold design',
        'check brand brief design guide logo',
        'open notes',
      ]);
    });

    testWidgets('boxes that the app disables stay as they are', (t) async {
      final app = await _pump(
        t,
        const _Files(
          selected: {'notes'},
          canCheck: false,
          opensFiles: false,
          style: Fluent2Style(),
        ),
      );
      await t.tap(_in('Notes.txt', Fluent2CheckboxFace));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      expect(app.did, isEmpty);
      // It is as the rest of the row then.
      await t.tap(_in('Design', Fluent2CheckboxFace));
      await t.pumpAndSettle();
      expect(app.did, ['unfold design']);
      expect(_box(t, 'Notes.txt'), true);
      expect(_box(t, 'Design'), false);
      final face = t.widget<Fluent2CheckboxFace>(
        _in('Notes.txt', Fluent2CheckboxFace),
      );
      expect(face.press, Fluent2Press.disabled);
    });
  });

  group('what the app says', () {
    testWidgets('stays, until the app changes it', (t) async {
      final app = await _pump(
        t,
        const _Files(
          value: 'notes',
          selected: {'notes'},
          expanded: {},
          refuses: true,
        ),
      );
      await t.tap(_in('Notes.txt', Fluent2CheckboxFace));
      await t.pumpAndSettle();
      await t.tap(find.text('Design'));
      await t.pumpAndSettle();
      expect(app.did, ['check ', 'unfold design']);
      expect(_box(t, 'Notes.txt'), true);
      expect(find.text('Brand'), findsNothing);
      // From code: open, and check a folder.
      app.now(() {
        app.expanded = {'design', 'brand'};
        app.selected = {'brand'};
      });
      await t.pumpAndSettle();
      expect(find.text('Logo.svg'), findsOne);
      expect([_box(t, 'Logo.svg'), _box(t, 'Notes.txt')], [true, false]);
      expect(app.did, hasLength(2), reason: 'it knows this already');
    });

    testWidgets('new items keep what is open and where the keyboard is', (
      t,
    ) async {
      final app = await _pump(t, const _Files(initiallyExpanded: {'design'}));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pumpAndSettle();
      expect(_in('Brand', Row), findsNothing);
      app.now(
        () => app.items = const [
          Fluent2TreeItem('first', 'First.txt'),
          Fluent2TreeItem(
            'design',
            'Design 2',
            children: [
              Fluent2TreeItem(
                'brand',
                'Brand',
                children: [Fluent2TreeItem('logo', 'Logo.svg')],
              ),
            ],
          ),
        ],
      );
      await t.pumpAndSettle();
      expect(find.text('Design 2'), findsOne);
      expect(find.text('Brand'), findsOne);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(app.did, ['unfold brand']);
      expect(find.text('Logo.svg'), findsOne);
    });

    testWidgets('what is added under a checked folder is checked', (t) async {
      final app = await _pump(
        t,
        const _Files(
          items: [Fluent2TreeItem('inbox', 'Inbox')],
          selected: {'inbox'},
          expanded: {'inbox'},
        ),
      );
      app.now(
        () => app.items = const [
          Fluent2TreeItem(
            'inbox',
            'Inbox',
            children: [Fluent2TreeItem('letter', 'Letter.pdf')],
          ),
        ],
      );
      await t.pumpAndSettle();
      expect(_box(t, 'Letter.pdf'), true);
    });

    testWidgets('two items may have the same value', (t) async {
      final app = await _pump(
        t,
        const _Files(
          items: [
            Fluent2TreeItem(
              'recent',
              'Recent',
              children: [Fluent2TreeItem('plan', 'Plan.pdf')],
            ),
            Fluent2TreeItem('plan', 'Plan.pdf'),
          ],
          initiallyExpanded: {'recent'},
          value: 'plan',
        ),
      );
      expect(t.takeException(), isNull);
      await t.tap(find.text('Plan.pdf').last);
      await t.pumpAndSettle();
      expect(app.did, ['open plan']);
    });

    testWidgets('the boxes can come and go', (t) async {
      final app = await _pump(t, const _Files(initiallyExpanded: {'design'}));
      expect(find.byType(Fluent2CheckboxFace), findsNothing);
      app.now(() => app.selected = {'brief'});
      await t.pumpAndSettle();
      expect(_box(t, 'Brief.docx'), true);
      expect(_box(t, 'Design'), null);
      app.now(() => app.selected = null);
      await t.pumpAndSettle();
      expect(find.byType(Fluent2CheckboxFace), findsNothing);
      expect(find.text('Brief.docx'), findsOne, reason: 'still open');
    });
  });

  group('a folder that loads', () {
    for (final isControlled in [false, true]) {
      testWidgets('shows a spinner in place of its arrow'
          '${isControlled ? ', when the app opens it' : ''}', (t) async {
        final handle = t.ensureSemantics();
        final coming = Completer<void>();
        final app = await _pump(
          t,
          _Files(
            items: _photos,
            expanded: isControlled ? const {} : null,
            onLoad: (app, value) async {
              await coming.future;
              app.now(
                () => app.items = const [
                  Fluent2TreeItem(
                    'photos',
                    'Photos',
                    loadsChildren: true,
                    children: [Fluent2TreeItem('hut', 'Hut.jpg')],
                  ),
                ],
              );
            },
          ),
        );
        final arrow = t.getCenter(_arrow('Photos'));
        await t.tap(find.text('Photos'));
        await t.pump();
        await t.pump();
        expect(app.did, ['load photos', 'unfold photos']);
        expect(_arrow('Photos'), findsNothing);
        expect(t.getCenter(_in('Photos', Fluent2Spinner)), arrow);
        expect(_said('Photos').value, 'Loading');
        coming.complete();
        await t.pumpAndSettle();
        expect(find.text('Hut.jpg'), findsOne);
        expect(_arrow('Photos'), findsOne);
        expect(_in('Photos', Fluent2Spinner), findsNothing);
        // Closed and opened again, they are there.
        await t.tap(find.text('Photos'));
        await t.pumpAndSettle();
        await t.tap(find.text('Photos'));
        await t.pumpAndSettle();
        expect(app.did, [
          'load photos',
          'unfold photos',
          'fold photos',
          'unfold photos',
        ]);
        handle.dispose();
      });
    }

    // The app has shown the error.
    Future<void> nothing(_FilesState app, String value) async {
      await Future<void>.delayed(const Duration(seconds: 1));
      app.did.add('failed');
    }

    for (final isControlled in [false, true]) {
      testWidgets('closes when nothing comes, and can be opened again'
          '${isControlled ? ', when the app opens it' : ''}', (t) async {
        final app = await _pump(
          t,
          _Files(
            items: _photos,
            expanded: isControlled ? const {} : null,
            onLoad: nothing,
          ),
        );
        await t.tap(find.text('Photos'));
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        await t.pumpAndSettle();
        expect(app.did, [
          'load photos',
          'unfold photos',
          'failed',
          'fold photos',
        ]);
        expect(_arrow('Photos'), findsOne);
        await t.tap(find.text('Photos'));
        await t.pump();
        expect(app.did.skip(4), ['load photos', 'unfold photos']);
        await t.pump(const Duration(seconds: 1));
        await t.pumpAndSettle();
        if (!isControlled) return;
        // And from code.
        app.now(() => app.expanded = {'photos'});
        await t.pumpAndSettle();
        expect(app.did.skip(8), ['load photos', 'failed', 'fold photos']);
      });
    }

    testWidgets('is not loaded again and again for an app that keeps it open', (
      t,
    ) async {
      final app = await _pump(
        t,
        _Files(
          items: _photos,
          expanded: const {'photos'},
          refuses: true,
          onLoad: nothing,
        ),
      );
      expect(app.did, ['load photos', 'failed', 'fold photos']);
      app.now(() {});
      await t.pumpAndSettle();
      expect(app.did, hasLength(3));
      expect(_arrow('Photos'), findsOne);
      await t.tap(find.text('Photos'));
      await t.pumpAndSettle();
      expect(app.did.skip(3), [
        'load photos',
        'unfold photos',
        'failed',
        'fold photos',
      ]);
    });

    testWidgets('can go while it loads', (t) async {
      final coming = Completer<void>();
      await _pump(t, _Files(items: _photos, onLoad: (_, _) => coming.future));
      await t.tap(find.text('Photos'));
      await t.pump();
      await t.pumpWidget(const SizedBox());
      coming.complete();
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  });

  testWidgets('a screen reader hears the item that is shown, and the boxes', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    final app = await _pump(
      t,
      const _Files(
        value: 'brief',
        refuses: true,
        initiallyExpanded: {'design', 'brand'},
      ),
    );
    bool isSelected(String label) =>
        _said(label).flagsCollection.isSelected == Tristate.isTrue;
    expect([isSelected('Brief.docx'), isSelected('Notes.txt')], [true, false]);
    await t.tap(find.text('Notes.txt'));
    await t.pumpAndSettle();
    expect([isSelected('Brief.docx'), isSelected('Notes.txt')], [true, false]);
    app.now(() => app.value = 'notes');
    await t.pumpAndSettle();
    expect([isSelected('Brief.docx'), isSelected('Notes.txt')], [false, true]);
    app.now(() => app.selected = {'logo'});
    await t.pumpAndSettle();
    CheckedState checked(String label) =>
        _said(label).flagsCollection.isChecked;
    expect(
      [
        for (final l in ['Design', 'Logo.svg', 'Notes.txt']) checked(l),
      ],
      [CheckedState.mixed, CheckedState.isTrue, CheckedState.isFalse],
    );
    handle.dispose();
  });

  group('on Windows', () {
    Future<_FilesState> pump(
      WidgetTester t,
      _Files files, {
      Brightness brightness = Brightness.light,
      bool isRtl = false,
    }) => _pump(
      t,
      files,
      device: Fluent2Device.windows,
      brightness: brightness,
      isRtl: isRtl,
    );

    testWidgets('a row has the sizes of a TreeViewItem', (t) async {
      await pump(t, const _Files(initiallyExpanded: {'design', 'brand'}));
      final (design, _) = _face(t, 'Design');
      expect(design, const Rect.fromLTRB(4, 2, 396, 30));
      expect(_face(t, 'Brand').$1.top - design.top, 32);
      expect(t.getRect(_arrow('Design')), const Rect.fromLTWH(18, 10, 12, 12));
      expect(t.getTopLeft(find.text('Design')), const Offset(44, 5));
      expect(
        [
          for (final l in ['Brand', 'Logo.svg', 'Brief.docx', 'Notes.txt'])
            t.getTopLeft(find.text(l)).dx,
        ],
        [60, 76, 60, 44],
      );
    });

    testWidgets('a box stands before the arrow', (t) async {
      await pump(
        t,
        const _Files(selected: {}, initiallyExpanded: {'design', 'brand'}),
      );
      expect(
        t.getRect(_in('Design', Fluent2CheckboxFace)),
        const Rect.fromLTWH(14, 6, 20, 20),
      );
      expect(t.getRect(_arrow('Design')).left, 46);
      expect(t.getTopLeft(find.text('Design')).dx, 72);
      expect(t.getTopLeft(_in('Logo.svg', Fluent2CheckboxFace)).dx, 46);
      expect(t.getTopLeft(find.text('Logo.svg')).dx, 104);
      expect(_face(t, 'Design').$1.height, 28);
    });

    testWidgets('right to left it is mirrored', (t) async {
      await pump(t, const _Files(selected: {}), isRtl: true);
      expect(t.getRect(_in('Design', Fluent2CheckboxFace)).right, 400 - 14);
      expect(t.getRect(_arrow('Design')).right, 400 - 46);
      expect(t.getRect(find.text('Design')).right, 400 - 72);
    });

    for (final brightness in Brightness.values) {
      testWidgets('${brightness.name} it has the colours of a TreeViewItem', (
        t,
      ) async {
        await pump(t, const _Files(value: 'notes'), brightness: brightness);
        final theme = t.element(find.text('Design')).fluent2Theme;
        final w = Fluent2WinColors.of(theme);
        Color ink(String label) => t
            .renderObject<RenderParagraph>(find.text(label))
            .text
            .style!
            .color!;
        expect(_face(t, 'Design').$2, w.subtleFillColorTransparent);
        expect(_face(t, 'Notes.txt').$2, w.subtleFillColorSecondary);
        expect(ink('Notes.txt'), w.textFillColorPrimary);
        // Selected, it has no heavier text but a line at its start.
        expect(
          t
              .renderObject<RenderParagraph>(find.text('Notes.txt'))
              .text
              .style!
              .fontWeight,
          theme.body1.fontWeight,
        );
        Finder line(String label) => find.descendant(
          of: find
              .ancestor(of: _row(label), matching: find.byType(Stack))
              .first,
          matching: find.byWidgetPredicate(
            (b) =>
                b is DecoratedBox &&
                (b.decoration as BoxDecoration).color ==
                    Fluent2WinAccent.of(theme).fill,
          ),
        );
        expect(t.getRect(line('Notes.txt')), const Rect.fromLTWH(4, 40, 3, 16));

        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: t.getCenter(find.text('Design')));
        await t.pumpAndSettle();
        expect(_face(t, 'Design').$2, w.subtleFillColorSecondary);
        await mouse.down(t.getCenter(find.text('Design')));
        await t.pumpAndSettle(const Duration(milliseconds: 200));
        expect(_face(t, 'Design').$2, w.subtleFillColorTertiary);
        expect(ink('Design'), w.textFillColorSecondary);
        await mouse.cancel();
        await mouse.moveTo(t.getCenter(find.text('Notes.txt')));
        await t.pumpAndSettle();
        expect(_face(t, 'Notes.txt').$2, w.subtleFillColorTertiary);
        await mouse.removePointer();
        await t.pumpAndSettle();
      });
    }

    testWidgets('a checked item has the background of a selected one', (
      t,
    ) async {
      await pump(t, const _Files(selected: {'notes'}));
      final w = Fluent2WinColors.of(
        t.element(find.text('Design')).fluent2Theme,
      );
      expect(_face(t, 'Notes.txt').$2, w.subtleFillColorSecondary);
      expect(_face(t, 'Design').$2, w.subtleFillColorTransparent);
    });

    testWidgets('the arrow turns at once', (t) async {
      await pump(t, const _Files());
      await t.tap(find.text('Design'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 1));
      expect(
        t
            .widget<RotationTransition>(
              find.ancestor(
                of: _arrow('Design'),
                matching: find.byType(RotationTransition),
              ),
            )
            .turns
            .value,
        .25,
      );
      await t.pumpAndSettle();
    });
  });

  testWidgets('on the web a box stands between the arrow and the label', (
    t,
  ) async {
    await _pump(
      t,
      const _Files(
        value: 'notes',
        selected: {},
        initiallyExpanded: {'design', 'brand'},
      ),
    );
    final (design, _) = _face(t, 'Design');
    expect(design, const Rect.fromLTRB(0, 0, 400, 32));
    expect(t.getCenter(_arrow('Design')).dx, 12);
    expect(
      t.getRect(_in('Design', Fluent2CheckboxFace)),
      const Rect.fromLTWH(32, 8, 16, 16),
    );
    expect(t.getTopLeft(find.text('Design')).dx, 58);
    // An item without an arrow is set in as far as its parent's box.
    expect(t.getTopLeft(_in('Brief.docx', Fluent2CheckboxFace)).dx, 56);
    expect(t.getTopLeft(_in('Notes.txt', Fluent2CheckboxFace)).dx, 32);
    expect(
      t
          .renderObject<RenderParagraph>(find.text('Notes.txt'))
          .text
          .style!
          .fontWeight,
      FontWeight.w600,
    );
  });

  testWidgets('on a phone a finger finds the arrow and the box', (t) async {
    final app = await _pump(
      t,
      const _Files(selected: {}, selectsBranches: true),
      device: Fluent2Device.mobile,
    );
    final (design, _) = _face(t, 'Design');
    expect(design.height, 48);
    for (final (part, does) in [
      (_arrow('Design'), 'unfold design'),
      (
        _in('Design', Fluent2CheckboxFace),
        'check brand brief design guide logo',
      ),
    ]) {
      final at = t.getCenter(part);
      for (final off in const [Offset(18, 0), Offset(-18, 0), Offset(0, 22)]) {
        app.did.clear();
        await t.tapAt(at + off);
        await t.pumpAndSettle();
        expect(app.did, hasLength(1));
        expect(app.did.single, isNot('open design'), reason: '$does at $off');
      }
    }
  });
}
