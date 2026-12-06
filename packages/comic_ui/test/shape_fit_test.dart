// Every shipped shape set must contain the painted content it surrounds.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

import 'support.dart';
import 'shape_fit_support.dart';
import 'tiers.dart';

final _parts = <String, Widget Function()>{
  'act': () => ComicButton.filled(onPressed: () {}, child: const Text('Save')),
  'small act': () => ComicButton.filled(
    size: ComicButtonSize.small,
    onPressed: () {},
    child: const Text('Save'),
  ),
  'wide act': () => ComicButton.filled(
    expand: true,
    icon: const Icon(ComicGlyphs.plus),
    onPressed: () {},
    child: const Text('Save issue'),
  ),
  'line': () => ComicButton(onPressed: () {}, child: const Text('Share')),
  'danger': () => ComicButton(
    isDestructiveAction: true,
    icon: const Icon(ComicGlyphs.trash2),
    onPressed: () {},
    child: const Text('Delete'),
  ),
  'icon': () => ComicIconButton(
    const Icon(ComicGlyphs.search),
    semanticLabel: 'Search',
    onPressed: () {},
  ),
  'checkbox': () =>
      ComicCheckbox(semanticLabel: 'Keep', value: true, onChanged: (_) {}),
  'check row': () =>
      ComicCheckRow(label: const Text('Keep'), value: true, onChanged: (_) {}),
  'radio': () => ComicRadioGroup(
    labelText: 'Edition',
    groupValue: 1,
    options: const [ComicRadio(1, 'Print')],
    onChanged: (_) {},
  ),
  'switch': () => ComicSwitch(value: true, onChanged: (_) {}),
  'field': () => const ComicTextField(hintText: 'Your name'),
  'filled field': () => const ComicTextField(initialValue: 'Thursday'),
  'reply': () => const ComicTextField(hintText: 'A reply', onPaper: true),
  'search': () => ComicSearchField(hintText: 'Find issue', onChanged: (_) {}),
  'area': () => const ComicTextArea(hintText: 'A few words'),
  'code': () => const ComicInputOtp(labelText: 'Code'),
  'select': () => ComicSelect<String>(
    value: 'p',
    options: const [ComicSelectOption('p', 'Print')],
    onChanged: (_) {},
  ),
  'value': () => ComicSelectField(value: 'Thursday', onPressed: () {}),
  'chip': () => ComicChip(
    const Text('Print'),
    icon: const Icon(ComicGlyphs.search),
    onPressed: () {},
  ),
  'remove chip': () => ComicChip(const Text('Print'), onDeleted: () {}),
  'option': () =>
      ComicChoiceBox(onPressed: () {}, child: const Text('Your content')),
  'segments': () => ComicSegmentedButton(
    semanticLabel: 'View',
    value: 1,
    segments: const [
      ComicButtonSegment(1, 'Day'),
      ComicButtonSegment(2, 'Week'),
    ],
    onChanged: (_) {},
  ),
  'stepper': () => ComicNumberField(value: 3, onChanged: (_) {}),
  'slider': () => ComicSlider(label: 'Level', value: .5, onChanged: (_) {}),
  'caption': () => const ComicCaption(Text('Narration'), free: true),
  'badge': () => const ComicBadge(12),
  'avatar': () => const ComicColumn(
    children: [
      ComicAvatar('AB'),
      ComicAvatarGroup([
        ComicAvatarGroupMember('NW'),
        ComicAvatarGroupMember('AK'),
      ]),
    ],
  ),
  'grouped key values': () => const ComicListSection(
    children: [
      ComicKvRow(Text('Pages'), Text('24'), isFirst: true),
      ComicKvRow(Text('Print run'), Text('500')),
    ],
  ),
  'grouped list rows': () => const ComicListSection(
    children: [
      ComicListTile(
        title: Text('First'),
        subtitle: Text('Issue'),
        isFirst: true,
      ),
      ComicListTile(title: Text('Second'), trailing: Text('24')),
    ],
  ),
  'table cells': () => const ComicTable(
    columns: [Text('Issue'), Text('Pages')],
    rows: [
      [Text('Twelve'), Text('24')],
      [Text('Thirteen'), Text('32')],
    ],
  ),
  'panel': () => const ComicPanel(child: Text('A short issue.')),
  'well': () => const ComicWell(child: Text('A short issue.')),
  'card': () =>
      const ComicCard(title: Text('Issue'), children: [Text('A short issue.')]),
  'dialog': () => const ComicDialog(
    title: Text('Issue'),
    message: Text('Keep this issue?'),
  ),
  'sheet': () => const ComicBottomSheet(
    title: Text('Issue'),
    showClose: false,
    child: Text('A short issue.'),
  ),
  'menu': () => ComicMenu<String>(
    items: const [ComicMenuItem('save', 'Save')],
    onSelected: (_) {},
  ),
  'snack': () => const ComicSnackBar(Text('Issue saved')),
  'tooltip': () => const ComicTooltipBox(message: 'Save this issue'),
  'date': () => ComicDatePicker(
    value: DateTime(2026, 11, 6),
    currentDate: DateTime(2026, 11, 6),
    onChanged: (_) {},
  ),
  'time': () =>
      ComicTimePicker(value: const ComicTime(12, 0), onChanged: (_) {}),
};

void main() {
  setUpAll(loadComicFonts);
  final sets = {
    'square': const ComicShapes(),
    'small': comicRounded(4),
    'medium': comicRounded(8),
    'large': comicRounded(12),
  };
  for (final (s, MapEntry(key: set, value: shapes)) in sets.entries.indexed) {
    for (final (w, width) in [120.0, 240.0, 390.0].indexed) {
      for (final (d, density) in [
        ComicDensity.standard,
        ComicDensity.comfortable,
        ComicDensity.compact,
      ].indexed) {
        for (final (c, scale) in [1.0, 1.3].indexed) {
          // Every run fits each part under 12 of the 72 settings: every shape set at every width, the density and
          // the text scale turning with them, so any two settings meet in each pair of their values (a pairwise
          // cover). The sweep fits the other 60.
          final everyday = d == (s + w) % 3 && c == (s + w) % 2;
          for (final MapEntry(key: name, value: build) in _parts.entries) {
            testWidgets(
              '$name / $set / $width / ${density.vertical} / $scale',
              (tester) async {
                final theme = (ComicThemeData.offset().copyWith(
                  density: density,
                )).copyWith(shapes: shapes);
                await tester.pumpWidget(
                  MaterialApp(
                    home: ComicTheme(
                      data: theme,
                      child: MediaQuery(
                        data: MediaQueryData(
                          textScaler: TextScaler.linear(scale),
                          disableAnimations: true,
                        ),
                        child: SingleChildScrollView(
                          child: Center(
                            child: SizedBox(width: width, child: build()),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
                await tester.pumpAndSettle();
                expect(tester.takeException(), isNull);
                expectComicContentClearance(tester);
                if (name == 'avatar') {
                  for (final paragraph
                      in tester.renderObjectList<RenderParagraph>(
                        find.byType(RichText),
                      )) {
                    final text = paragraph.text.toPlainText();
                    for (final box in paragraph.getBoxesForSelection(
                      TextSelection(baseOffset: 0, extentOffset: text.length),
                    )) {
                      final painted = MatrixUtils.transformRect(
                        paragraph.getTransformTo(null),
                        box.toRect(),
                      );
                      expect(
                        painted.height,
                        greaterThanOrEqualTo(10),
                        reason:
                            'Initials must remain readable inside custom marks',
                      );
                    }
                  }
                }
              },
              tags: sweepUnless(everyday),
            );
          }
        }
      }
    }
  }
}
