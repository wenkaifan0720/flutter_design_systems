// The description every public part gives of itself in the inspector and
// in a failing test's tree: each field it is built with, a field at its
// default hidden.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// What each part, built with what it requires alone, says of itself.
final Map<String, List<Object>> _expected = {
  'RawPopover': ['has anchorBuilder', 'has overlayBuilder'],
  'RawCalendarDatePicker': [
    'controller: Instance of \'RawCalendarController\'',
    'has dayBuilder',
  ],
  'RawCarousel': ['itemCount: 3', 'has itemBuilder'],
  'RawRoutePresentationScope': ['presentation: sheet'],
  'RawShellInsets': ['bottomInset: 80.0'],
  'RawColorArea': [
    startsWith('controller: RawColorController#'),
    'has builder',
    'has thumbBuilder',
  ],
  'RawColorSlider': [
    startsWith('controller: RawColorController#'),
    'channel: hue',
    'has trackBuilder',
    'has thumbBuilder',
  ],
  'RawColorPicker': [
    startsWith('controller: RawColorController#'),
    'has areaBuilder',
    'has areaThumbBuilder',
    'has trackBuilder',
    'has thumbBuilder',
  ],
  'RawCombobox': [
    'has fieldBuilder',
    'has optionBuilder',
    'has displayStringForOption',
  ],
  'RawSelect': [
    'options: []',
    'has fieldBuilder',
    'has optionBuilder',
    'has displayStringForOption',
  ],
  'RawDisclosure': ['has headerBuilder', 'has bodyBuilder'],
  'RawAccordion': [],
  'RawCommandPalette': [
    'commands: []',
    'has fieldBuilder',
    'has itemBuilder',
    'has score',
  ],
  'RawCommandShortcut': ['has onOpen'],
  'RawControlBox': ['minHeight: 48.0'],
  'RawTextEntryBox': ['minHeight: 48.0'],
  'RawDataTable': [
    'controller: Instance of \'RawDataTableController<String>\'',
    'has headerBuilder',
    'has cellBuilder',
    'has rowBuilder',
  ],
  'RawInputDecorator': ['has builder'],
  'RawForm': [],
  'RawInputGroup': [startsWith('focusNode: FocusNode#'), 'has builder'],
  'RawPasswordReveal': ['has builder'],
  'RawPasswordPeek': ['hidden'],
  'RawKeylineRegion': [],
  'RawListRow': ['has builder'],
  'RawBesideOrUnder': ['spacing: 12.0', 'underSpacing: 2.0'],
  'RawMenuBar': ['menus: []', 'has itemBuilder', 'has surfaceBuilder'],
  'RawMenuRow': ['has onPressed', 'semanticLabel: "Rename"', 'has builder'],
  'RawSubmenuRow': [
    'entry: "Move to"',
    'has itemBuilder',
    'has surfaceBuilder',
  ],
  'RawOtpField': ['has slotBuilder'],
  'RawButton': ['has builder'],
  'RawRefreshIndicator': ['has onRefresh', 'has indicatorBuilder'],
  'RawRangeSlider': [
    'values: RawRangeValues(0.2, 0.8)',
    'has trackBuilder',
    'has thumbBuilder',
  ],
  'RawSchedule': [
    'view: week',
    'events: 0',
    'has slotOf',
    'has labelOf',
    'has eventBuilder',
  ],
  'RawSlider': ['value: 0.5', 'has trackBuilder'],
  'RawPagination': ['page: 0', 'count: 3', 'disabled', 'has itemBuilder'],
  'RawProgress': ['has builder', 'value: indeterminate'],
  'RawMeter': ['value: 0.5', 'has builder'],
  'RawReorderableList': [
    'items: []',
    'has onReorder',
    'has itemBuilder',
    'has labelOf',
  ],
  'RawScrollArea': [
    startsWith('controller: ScrollController#'),
    'has thumbBuilder',
  ],
  'RawSplitButton': [
    'label: "Save"',
    'actions: []',
    'has buttonBuilder',
    'has itemBuilder',
    'has surfaceBuilder',
  ],
  'RawSplitView': ['has dividerBuilder'],
  'RawImageCropper': [
    'image: AssetImage(bundle: null, name: "a.jpg")',
    'has onChanged',
    'shapes: RawImageCropShape.free()',
    'has frameBuilder',
  ],
  'RawDockView': [
    'layout: RawDockLayout(RawDockGroup(a), front: null)',
    'has onChanged',
    'has panelOf',
    'has tabBuilder',
    'has dividerBuilder',
    'has targetBuilder',
    'has trailingBuilder',
  ],
  'RawSwipeActions': ['has actionBuilder'],
  'RawTagInput': [
    'values: []',
    'has onChanged',
    'has fieldBuilder',
    'has optionBuilder',
    'has tagBuilder',
    'has displayStringForOption',
  ],
  'RawToaster': ['has toastBuilder'],
  'RawSegmentedButton': [
    'options: Day, Week',
    'selected: Day',
    'has onSelectionChanged',
    'has itemBuilder',
  ],
  'RawTree': [
    'controller: Instance of \'RawTreeController<String>\'',
    'has rowBuilder',
    'has labelOf',
  ],
  'RawTypeToFind': [],
  'RawValueHandle': ['value: 0.5', 'has builder'],
};

// The widget classes of the package's public libraries, read from its source.
final _widgetSupers = RegExp(
  r'\b(StatelessWidget|StatefulWidget|RenderObjectWidget|'
  r'SingleChildRenderObjectWidget|LeafRenderObjectWidget|'
  r'MultiChildRenderObjectWidget|InheritedWidget|InheritedTheme|'
  r'InheritedNotifier|ProxyWidget)\b',
);

void _chose(Set<String> _) {}

void main() {
  test('every public widget describes every public field it is built with', () {
    // The whole lib.
    final lib = Directory('lib');
    final missing = <String>[];
    var widgets = 0;
    for (final file in lib.listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart') || file.path.contains('/internal/')) {
        continue;
      }
      final source = file.readAsStringSync();
      for (final m in RegExp(
        r'^(?:abstract |final |base )*class ([A-Z]\w*)[^{]*?'
        r'\b(?:extends|with|implements)\b([^{]*)\{',
        multiLine: true,
      ).allMatches(source)) {
        if (!_widgetSupers.hasMatch(m.group(2)!)) continue;
        final end = source.indexOf('\n}\n', m.end);
        final body = source.substring(m.end, end < 0 ? source.length : end);
        final lines = body.split('\n');
        final fields = <String>[];
        for (var i = 0; i < lines.length; i++) {
          final f = RegExp(r'^  final (.+) (\w+);$').firstMatch(lines[i]);
          if (f == null || f.group(2)!.startsWith('_')) continue;
          if (i > 0 && lines[i - 1].trim().startsWith('@Deprecated')) continue;
          final type = f.group(1)!;
          if (RegExp(r'^(Widget\??|List<Widget>)$').hasMatch(type)) continue;
          fields.add(f.group(2)!);
        }
        if (fields.isEmpty) continue;
        widgets++;
        for (final field in fields) {
          if (!body.contains("'$field'")) missing.add('${m.group(1)}.$field');
        }
      }
    }
    expect(widgets, greaterThan(40));
    expect(missing, isEmpty, reason: 'fields left out of debugFillProperties');
  });

  testWidgets('each part, built with what it requires, says so and hides its '
      'defaults', (tester) async {
    final parts = _parts();
    expect(parts.keys, unorderedEquals(_expected.keys));
    for (final MapEntry(key: name, value: part) in parts.entries) {
      expect(_description(part), _expected[name], reason: name);
    }
  });

  test('a value handle says each field set off its default', () {
    expect(
      _description(
        RawValueHandle(
          value: .25,
          onChanged: (_) {},
          builder: _b2,
          max: 2,
          step: .25,
          divisions: 8,
          axis: Axis.vertical,
          autofocus: true,
          semanticLabel: 'Volume',
        ),
      ),
      [
        'value: 0.3',
        'has onChanged',
        'has builder',
        'max: 2.0',
        'step: 0.3',
        'divisions: 8',
        'axis: vertical',
        'semanticLabel: "Volume"',
        'autofocus',
      ],
    );
  });

  test('a pressable says its states and roles set off their defaults', () {
    expect(
      _description(
        RawButton(
          builder: _b3,
          onPressed: () {},
          selected: true,
          semanticLabel: 'Save',
          button: false,
          link: true,
          expanded: false,
        ),
      ),
      [
        'has builder',
        'has onPressed',
        'selected',
        'semanticLabel: "Save"',
        'button: false',
        'link',
        'expanded: false',
      ],
    );
  });

  group('a value out of its range asserts', () {
    final cases = <String, Object? Function()>{
      'a handle past its max': () =>
          RawValueHandle(value: 2, onChanged: null, builder: _b2),
      'a handle whose min passes its max': () => RawValueHandle(
        value: .5,
        min: 1,
        max: 0,
        onChanged: null,
        builder: _b2,
      ),
      'a handle of no divisions': () => RawValueHandle(
        value: .5,
        divisions: 0,
        onChanged: null,
        builder: _b2,
      ),
      'a handle of no step': () =>
          RawValueHandle(value: .5, step: 0, onChanged: null, builder: _b2),
      'a range whose start passes its end': () => RawRangeValues(.8, .2),
      'a range slider whose min passes its max': () => RawRangeSlider(
        values: const RawRangeValues(.2, .8),
        min: 1,
        max: 0,
        onChanged: null,
        thumbBuilder: _b3,
        trackBuilder: _b2,
      ),
      'a range slider of a negative gap': () => RawRangeSlider(
        values: const RawRangeValues(.2, .8),
        minGap: -1,
        onChanged: null,
        thumbBuilder: _b3,
        trackBuilder: _b2,
      ),
      'a slider whose min passes its max': () => RawSlider(
        value: .5,
        min: 1,
        max: 0,
        onChanged: null,
        trackBuilder: _b2,
      ),
      'a slider of no divisions': () => RawSlider(
        value: .5,
        divisions: 0,
        onChanged: null,
        trackBuilder: _b2,
      ),
      'a slider whose value passes its max': () =>
          RawSlider(value: 2, onChanged: null, trackBuilder: _b2),
      'a progress whose min passes its max': () =>
          RawProgress(min: 1, max: 0, builder: _b2),
      'a page bar of fewer than no pages': () =>
          RawPagination(page: 0, count: -1, onChanged: null, itemBuilder: _b2),
      'a page bar whose page is past its count': () =>
          RawPagination(page: 3, count: 3, onChanged: null, itemBuilder: _b2),
      'a page window of fewer than no siblings': () =>
          RawPageWindow(siblings: -1),
      'a page window of fewer than no boundaries': () =>
          RawPageWindow(boundaries: -1),
      'a gap that hides no page': () => RawPageItem.gap(3, 2),
      'a meter whose min passes its max': () =>
          RawMeter(value: .5, min: 1, max: 0, builder: _b2),
      'a carousel of fewer than no items': () =>
          RawCarousel(itemBuilder: _b2, itemCount: -1),
      'a carousel whose pages take no room': () =>
          RawCarousel(itemBuilder: _b2, itemCount: 3, viewportFraction: 0),
      'a split past its end': () => RawSplitView(
        first: _box,
        second: _box,
        dividerBuilder: _b3,
        initialFraction: 1.5,
      ),
      'a tag input that takes no tags': () => RawTagInput<String>(
        values: const [],
        onChanged: (_) {},
        fieldBuilder: _b2,
        optionBuilder: _b3,
        tagBuilder: _b3,
        maxTags: 0,
      ),
      'a toaster of no stiffness': () =>
          RawToaster(toastBuilder: _b2, stiffness: 0, child: _box),
      'an overlay of no damping': () =>
          RawPopover(anchorBuilder: _b2, overlayBuilder: _b2, dampingRatio: 0),
      'a palette of no height': () => RawCommandPalette(
        commands: const [],
        fieldBuilder: _b2,
        itemBuilder: _b3,
        maxHeight: 0,
      ),
      'a refresh that triggers at once': () => RawRefreshIndicator(
        onRefresh: () async {},
        indicatorBuilder: _b2,
        triggerDistance: 0,
        child: _box,
      ),
      'a swipe action of no width': () =>
          RawSwipeActions(actionBuilder: _b3, actionExtent: 0, child: _box),
      'a combobox list of no height': () => RawCombobox<String>(
        fieldBuilder: _b2,
        optionBuilder: _b3,
        optionsMaxHeight: 0,
      ),
    };
    for (final MapEntry(key: what, value: build) in cases.entries) {
      test(what, () => expect(build, throwsAssertionError));
    }

    test('a calendar whose week starts on an eighth day', () {
      final controller = RawCalendarController(
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
      );
      addTearDown(controller.dispose);
      expect(
        () => RawCalendarDatePicker(
          controller: controller,
          dayBuilder: _b3,
          firstWeekday: 8,
        ),
        throwsAssertionError,
      );
    });

    test('a colour area of no step and a picker of no height', () {
      final controller = RawColorController();
      addTearDown(controller.dispose);
      expect(
        () => RawColorArea(
          controller: controller,
          builder: _b2,
          thumbBuilder: _b2,
          step: 0,
        ),
        throwsAssertionError,
      );
      expect(
        () => RawColorPicker(
          controller: controller,
          areaBuilder: _b2,
          areaThumbBuilder: _b2,
          thumbBuilder: _b2,
          trackBuilder: _b3,
          areaHeight: 0,
        ),
        throwsAssertionError,
      );
    });

    test('a scroll area of no thickness', () {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      expect(
        () => RawScrollArea(
          controller: controller,
          thumbBuilder: _b2,
          thickness: 0,
          child: _box,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('a progress of a negative delay or minimum, as it builds', (
      tester,
    ) async {
      for (final progress in [
        const RawProgress(delay: Duration(seconds: -1), builder: _b2),
        const RawProgress(minimumShow: Duration(seconds: -1), builder: _b2),
      ]) {
        await tester.pumpWidget(progress);
        expect(tester.takeException(), isAssertionError);
      }
    });

    testWidgets('a range slider whose values pass its ends, as it builds', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: RawRangeSlider(
            values: RawRangeValues(.2, 1.5),
            onChanged: null,
            thumbBuilder: _b3,
            trackBuilder: _b2,
          ),
        ),
      );
      expect(tester.takeException(), isAssertionError);
    });
  });
}

const Widget _box = SizedBox();
Widget _b2(Object? _, Object? _) => _box;
Widget _b3(Object? _, Object? _, Object? _) => _box;
Widget _b4(Object? _, Object? _, Object? _, Object? _) => _box;

/// Every public part, built with what it requires and nothing else; the
/// controllers it needs are disposed when the test ends.
Map<String, Widget> _parts() {
  T held<T extends ChangeNotifier>(T notifier) {
    addTearDown(notifier.dispose);
    return notifier;
  }

  return {
    'RawPopover': const RawPopover(anchorBuilder: _b2, overlayBuilder: _b2),
    'RawCalendarDatePicker': RawCalendarDatePicker(
      controller: held(
        RawCalendarController(
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
        ),
      ),
      dayBuilder: _b3,
    ),
    'RawCarousel': const RawCarousel(itemBuilder: _b2, itemCount: 3),
    'RawRoutePresentationScope': const RawRoutePresentationScope(
      presentation: RawRoutePresentation.sheet,
      child: _box,
    ),
    'RawShellInsets': const RawShellInsets(bottomInset: 80, child: _box),
    'RawColorArea': RawColorArea(
      controller: held(RawColorController()),
      builder: _b2,
      thumbBuilder: _b2,
    ),
    'RawColorSlider': RawColorSlider(
      channel: RawColorChannel.hue,
      controller: held(RawColorController()),
      thumbBuilder: _b2,
      trackBuilder: _b3,
    ),
    'RawColorPicker': RawColorPicker(
      controller: held(RawColorController()),
      areaBuilder: _b2,
      areaThumbBuilder: _b2,
      thumbBuilder: _b2,
      trackBuilder: _b3,
    ),
    'RawCombobox': const RawCombobox<String>(
      fieldBuilder: _b2,
      optionBuilder: _b3,
    ),
    'RawSelect': const RawSelect<String>(
      options: [],
      fieldBuilder: _b2,
      optionBuilder: _b3,
    ),
    'RawDisclosure': const RawDisclosure(headerBuilder: _b2, bodyBuilder: _b2),
    'RawAccordion': const RawAccordion<String>(child: _box),
    'RawCommandPalette': const RawCommandPalette(
      commands: [],
      fieldBuilder: _b2,
      itemBuilder: _b3,
    ),
    'RawCommandShortcut': RawCommandShortcut(onOpen: () {}, child: _box),
    'RawControlBox': const RawControlBox(minHeight: 48, child: _box),
    'RawTextEntryBox': const RawTextEntryBox(minHeight: 48, child: _box),
    'RawDataTable': RawDataTable<String>(
      controller: held(
        RawDataTableController<String>(rows: const [], columns: const []),
      ),
      headerBuilder: _b4,
      rowBuilder: _b3,
      cellBuilder: _b3,
    ),
    'RawInputDecorator': const RawInputDecorator(builder: _b2, child: _box),
    'RawForm': const RawForm(child: _box),
    'RawInputGroup': RawInputGroup(
      focusNode: held(FocusNode()),
      builder: _b3,
      child: _box,
    ),
    'RawPasswordReveal': const RawPasswordReveal(builder: _b2),
    'RawPasswordPeek': RawPasswordPeek(
      password: RawPasswordDetails(
        obscured: true,
        toggle: () {},
        toggleLabel: 'Show password',
      ),
      child: _box,
    ),
    'RawKeylineRegion': const RawKeylineRegion(child: _box),
    'RawMenuBar': const RawMenuBar(
      menus: [],
      itemBuilder: _b4,
      surfaceBuilder: _b3,
    ),
    'RawOtpField': const RawOtpField(slotBuilder: _b2),
    'RawButton': const RawButton(builder: _b3),
    'RawRefreshIndicator': RawRefreshIndicator(
      onRefresh: () async {},
      indicatorBuilder: _b2,
      child: _box,
    ),
    'RawRangeSlider': const RawRangeSlider(
      values: RawRangeValues(.2, .8),
      onChanged: null,
      thumbBuilder: _b3,
      trackBuilder: _b2,
    ),
    'RawSchedule': RawSchedule<String>(
      events: const [],
      slotOf: (_) => RawScheduleSlot(DateTime(2027), DateTime(2027)),
      labelOf: (event) => event,
      eventBuilder: _b2,
    ),
    'RawSlider': const RawSlider(value: .5, onChanged: null, trackBuilder: _b2),
    'RawPagination': const RawPagination(
      page: 0,
      count: 3,
      onChanged: null,
      itemBuilder: _b2,
    ),
    'RawProgress': const RawProgress(builder: _b2),
    'RawMeter': const RawMeter(value: .5, builder: _b2),
    'RawReorderableList': RawReorderableList<String>(
      items: const [],
      labelOf: (item) => item,
      onReorder: (_, _) {},
      itemBuilder: _b3,
    ),
    'RawScrollArea': RawScrollArea(
      controller: held(ScrollController()),
      thumbBuilder: _b2,
      child: _box,
    ),
    'RawSplitButton': const RawSplitButton(
      label: 'Save',
      onPressed: null,
      actions: [],
      buttonBuilder: _b2,
      itemBuilder: _b3,
      surfaceBuilder: _b3,
    ),
    'RawSplitView': const RawSplitView(
      first: _box,
      second: _box,
      dividerBuilder: _b3,
    ),
    'RawImageCropper': RawImageCropper(
      image: const AssetImage('a.jpg'),
      value: null,
      onChanged: (_) {},
      frameBuilder: (_, _) => _box,
    ),
    'RawDockView': RawDockView(
      layout: const RawDockLayout(RawDockGroup(['a'])),
      onChanged: (_) {},
      panelOf: (id) => null,
      tabBuilder: (_, _, _) => _box,
      dividerBuilder: _b3,
      targetBuilder: (_) => _box,
      trailingBuilder: (_, _) => null,
    ),
    'RawListRow': RawListRow(control: _box, builder: (_, room) => room),
    'RawMenuRow': RawMenuRow(
      onPressed: () {},
      semanticLabel: 'Rename',
      builder: _b2,
    ),
    'RawSubmenuRow': RawSubmenuRow(
      entry: const RawMenuEntry(label: 'Move to', children: []),
      itemBuilder: (_, _, _, _) => _box,
      surfaceBuilder: (_, _, _) => _box,
    ),
    'RawBesideOrUnder': const RawBesideOrUnder(
      spacing: 12,
      underSpacing: 2,
      child: _box,
    ),
    'RawSwipeActions': const RawSwipeActions(actionBuilder: _b3, child: _box),
    'RawTagInput': RawTagInput<String>(
      values: const [],
      onChanged: (_) {},
      fieldBuilder: _b2,
      optionBuilder: _b3,
      tagBuilder: _b3,
    ),
    'RawToaster': const RawToaster(toastBuilder: _b2, child: _box),
    'RawSegmentedButton': const RawSegmentedButton<String>(
      options: ['Day', 'Week'],
      selected: {'Day'},
      onSelectionChanged: _chose,
      itemBuilder: _b3,
    ),
    'RawTree': RawTree<String>(
      controller: held(
        RawTreeController<String>(roots: const [], childrenOf: (_) => const []),
      ),
      labelOf: (node) => node,
      rowBuilder: _b2,
    ),
    'RawTypeToFind': const RawTypeToFind(child: _box),
    'RawValueHandle': const RawValueHandle(
      value: .5,
      onChanged: null,
      builder: _b2,
    ),
  };
}

List<String> _description(Widget part) {
  final builder = DiagnosticPropertiesBuilder();
  part.debugFillProperties(builder);
  return [
    for (final p in builder.properties)
      if (!p.isFiltered(DiagnosticLevel.info)) p.toString(),
  ];
}
