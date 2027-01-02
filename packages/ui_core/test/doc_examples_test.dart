// Every doc example in lib, compiled and run. Each `/// Example:` (a fenced
// dart block in the package) is written out below as the body of an entry,
// so an example that stops compiling fails analysis; the first test fails
// when lib has an example this file lacks; the rest build each widget
// example (and push each route, run each call) in a bare app.
//
// An example may name `controller` or `focusNode`: the caller's own, which
// its entry makes first, as the docs say the caller does.
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart' show LogicalKeyboardKey, rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/names.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';
import 'doc_examples.dart';

/// What the caller made for an example, disposed once its tree is gone.
final List<VoidCallback> _disposers = [];

T _own<T extends ChangeNotifier>(T value) {
  _disposers.add(value.dispose);
  return value;
}

// The caller's own words on their way in, message and player.
class _FadeIn extends RawArrivalPainter {
  @override
  void paintArrival(Canvas canvas, RawArrival arrival) => arrival.paint();
}

typedef _Message = ({List<double> levels, Duration length});

// An image of one clear pixel.
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class Task {
  const Task(this.title, this.due);

  final String title;
  final DateTime due;
}

final fields = <RawFilterField<Task>>[
  RawFilterField.text('title', label: 'Title', valueOf: (task) => task.title),
  RawFilterField.date('due', label: 'Due date', valueOf: (task) => task.due),
];

final List<Uri> servers = [Uri.parse('http://localhost:8080')];

Future<({List<Uri> servers, int total})> findServers(
  String query, {
  required int from,
  required int count,
  String? sortBy,
  bool descending = false,
}) async => (servers: servers, total: servers.length);

Future<Map<Uri, String>> saveServers(List<Uri> servers) async => const {};

Future<List<({String code, String name, int count})>> countServers() async => [
  (code: 'PT', name: 'Portugal', count: servers.length),
];

Future<List<Uri>> serversIn(String country, int from) async =>
    servers.skip(from).toList();

class _Player {
  Duration position = Duration.zero;

  void seek(Duration to) => position = to;
}

Widget _pin(Widget button, {required bool pinned}) => RawTooltip(
  semanticsTooltip: pinned ? 'Unpin' : 'Pin',
  tooltipBuilder: (context, animation) => RawTooltipContent(
    animation: animation,
    child: Text(pinned ? 'Unpin' : 'Pin'),
  ),
  child: button,
);

final Map<String, DocExample> _examples = {
  'avatarGroupStep': (context) {
    const size = 32.0;
    const letterStyle = TextStyle(fontSize: 12);
    const people = [(initials: 'AB'), (initials: 'CD')];
    final step = avatarGroupStep(
      context,
      step: size * 0.75,
      size: size,
      ring: 2,
      initials: [
        for (final person in people.take(people.length - 1))
          (person.initials, letterStyle),
      ],
    );
    return SizedBox(width: step + size, height: size);
  },
  'RawClipRRect': (context) {
    const photo = SizedBox(width: 44, height: 44);
    return const RawClipRRect(
      borderRadius: BorderRadius.all(Radius.circular(22)),
      child: photo,
    );
  },
  'RawArrivingText': (context) {
    final fadeIn = _FadeIn();
    return RawArrivingText(
      const TextSpan(text: 'The first train leaves at '),
      done: false,
      painter: fadeIn,
    );
  },
  'RawFollowEnd': (context) {
    final scroll = _own(ScrollController());
    const messages = [Text('Hello')];
    return RawFollowEnd(
      controller: scroll,
      builder: (context, details, child) => Column(
        children: [
          Expanded(child: child),
          if (!details.isFollowing)
            GestureDetector(onTap: details.toEnd, child: const Text('Newest')),
        ],
      ),
      child: ListView(controller: scroll, children: messages),
    );
  },
  'RawSwap': (context) {
    const copied = false;
    return RawSwap<bool>(
      value: copied,
      builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
      transitionBuilder: (context, details, child) =>
          FadeTransition(opacity: details.presence, child: child),
    );
  },
  'RawCounter': (context) {
    const points = 128;
    return RawCounter(
      value: points,
      transitionBuilder: (context, details, isUp, child) =>
          FadeTransition(opacity: details.presence, child: child),
    );
  },
  'RawCodeBlock': (context) => RawCodeBlock(
    lines: RawCodeLine.of('flutter pub add ui_core'),
    textStyle: const TextStyle(fontFamily: 'monospace'),
    builder: (context, details, child) => child,
  ),
  'RawAnimatedRows': (context) {
    const tasks = ['Water the plants'];
    return RawAnimatedRows<String>(
      items: tasks,
      itemBuilder: (context, task) => Text(task),
      transitionBuilder: (context, details, child) =>
          FadeTransition(opacity: details.presence, child: child),
    );
  },
  'RawWorkMark': (context) => RawWorkMark(
    state: RawWorkState.done,
    builder: (context, details) => Text(details.state.name),
  ),
  'RawSoundBars': (context) {
    const _Message message = (levels: [.2, .8], length: Duration(seconds: 2));
    final player = _Player();
    return RawSoundBars(
      levels: message.levels,
      position: player.position,
      duration: message.length,
      onSeek: player.seek,
      builder: (context, details) => Text('${details.bars.length} bars'),
    );
  },
  'RawSlideToConfirm': (context) => RawSlideToConfirm(
    label: 'Slide to pay',
    onConfirm: () async {},
    thumbExtent: 56,
    builder: (context, details) => SizedBox(
      height: 56,
      child: Stack(
        children: [
          Center(child: Text(details.label)),
          Align(
            alignment: AlignmentDirectional(details.progress * 2 - 1, 0),
            child: const SizedBox.square(dimension: 56),
          ),
        ],
      ),
    ),
  ),
  'RawHoldToConfirm': (context) => RawHoldToConfirm(
    label: 'Hold to delete',
    onConfirm: () {},
    builder: (context, details) =>
        Opacity(opacity: 1 - details.progress / 2, child: Text(details.label)),
  ),
  'RawMentionsController': (context) {
    final comment = RawMentionsController();
    List<Object?> people() => [for (final m in comment.mentions) m.value];
    expect(people(), isEmpty);
    _own(comment);
    return null;
  },
  'RawMentionOption': (context) =>
      const RawMentionOption('@Ada Lovelace', title: 'Ada Lovelace', value: 7),
  'RawMentionTrigger': (context) => RawMentionTrigger(
    '@',
    label: 'People',
    search: (words) async => const [],
  ),
  'RawMentionsEditor': (context) {
    final note = _own(TextEditingController());
    final focusNode = _own(FocusNode());
    Rect? rectOf(TextRange range) => null;
    void replace(TextRange range, RawMention? mention) {}
    return RawMentionsEditor(
      changes: note,
      focusNode: focusNode,
      value: () => note.value,
      rectOf: rectOf,
      replace: replace,
    );
  },
  'RawMentions': (context) {
    final comment = _own(RawMentionsController());
    return RawMentions(
      triggers: const [
        RawMentionTrigger('@', options: [RawMentionOption('@Ada', value: 7)]),
      ],
      optionBuilder: (context, option, states) => Text(option.title),
      child: RawTextField(controller: comment),
    );
  },
  'RawDragEscape': (context) {
    const volume = 0.5;
    void setVolume(double to) {}
    void turn(DragUpdateDetails details) {}
    final Widget dial = SizedBox(key: UniqueKey());
    return RawDragEscape<double>(
      value: volume,
      onEscape: setVolume,
      child: GestureDetector(onHorizontalDragUpdate: turn, child: dial),
    );
  },
  'RawEscapeClears': (context) => RawEscapeClears(
    child: RawTextField(
      hintText: 'Search',
      textInputAction: TextInputAction.search,
      onChanged: (words) {},
    ),
  ),
  'RawEnterToSend': (context) {
    final draft = _own(TextEditingController());
    void send() => draft.clear();
    return RawEnterToSend(
      controller: draft,
      onSend: send,
      child: RawTextField(controller: draft, maxLines: null),
    );
  },
  'RawWholeInView': (context) {
    final draft = _own(TextEditingController());
    const sendButton = Text('Send');
    return RawWholeInView(
      child: Column(
        children: [
          RawTextField(controller: draft, maxLines: null),
          sendButton,
        ],
      ),
    );
  },
  'RawBoard': (context) => RawBoard<String>(
    columns: const [
      RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']),
      RawBoardColumn(id: 'done', label: 'Done', items: []),
    ],
    labelOf: (item) => item,
    itemBuilder: (context, item, details) => Text(item),
    columnBuilder: (context, column, cards) => Column(
      children: [
        Text(column.column.label),
        Expanded(child: cards),
      ],
    ),
    onMove: (move) {},
  ),
  'RawDockLayout': (context) {
    const layout = RawDockLayout(
      RawDockSplit(
        children: [
          RawDockGroup(['files'], extent: 240),
          RawDockGroup(['readme'], id: 'middle'),
        ],
      ),
    );
    final opened = layout.put('license', near: 'middle');
    final saved = jsonEncode(opened);
    return Text(saved, textDirection: TextDirection.ltr);
  },
  'RawDockView': (context) {
    var layout = const RawDockLayout(RawDockGroup(['readme', 'license']));
    void setState(VoidCallback change) => change();
    return RawDockView(
      layout: layout,
      onChanged: (next) => setState(() => layout = next),
      panelOf: (id) => RawDockPanel(
        label: id,
        closable: true,
        builder: (context) => Center(child: Text(id)),
      ),
      tabBuilder: (context, panel, details) => Text(panel.label),
      dividerBuilder: (context, states, axis) =>
          const ColoredBox(color: Color(0xFFDDDDDD)),
      targetBuilder: (context) => const ColoredBox(color: Color(0x332266FF)),
    );
  },
  'RawDockView.onChanged': (context) {
    var layout = const RawDockLayout(RawDockGroup(['readme', 'license']));
    const unsaved = {'readme'};
    Future<bool> askToSave(Set<String> closed) async => false;
    void setState(VoidCallback change) => change();
    return RawDockView(
      layout: layout,
      onChanged: (next) async {
        final closed = layout.panels.difference(next.panels);
        if (closed.any(unsaved.contains) && !await askToSave(closed)) return;
        setState(() => layout = next);
      },
      panelOf: (id) => RawDockPanel(label: id, builder: (context) => Text(id)),
      tabBuilder: (context, panel, details) => Text(panel.label),
      dividerBuilder: (context, states, axis) =>
          const ColoredBox(color: Color(0xFFDDDDDD)),
      targetBuilder: (context) => const ColoredBox(color: Color(0x332266FF)),
    );
  },
  'RawDragArea': (context) => RawDragArea(
    child: Column(
      children: [
        RawDragTarget<String>(
          label: 'Bills',
          onAccept: (drag) {},
          builder: (context, drag) => Text(drag == null ? 'Bills' : 'Here'),
        ),
        RawDraggable<String>(
          data: 'March.pdf',
          label: 'March',
          builder: (context, states) => const Text('March'),
        ),
      ],
    ),
  ),
  'RawDraggable': (context) => RawDragArea(
    child: RawDraggable<String>(
      data: 'March.pdf',
      label: 'March',
      builder: (context, states) => Opacity(
        opacity: states.contains(WidgetState.dragged) ? 0.4 : 1,
        child: const Text('March'),
      ),
    ),
  ),
  'RawDragTarget': (context) => RawDragArea(
    child: RawDragTarget<String>(
      label: 'Invoices',
      onAccept: (drag) {},
      builder: (context, drag) => ColoredBox(
        color: Color(drag == null ? 0xFFEEEEEE : 0xFFBBDDFF),
        child: const Text('Invoices'),
      ),
    ),
  ),
  'RawDragHandle': (context) => RawDragArea(
    child: RawDraggable<String>(
      data: 'Lunch',
      label: 'Lunch',
      edges: const {RawDragEdge.end},
      builder: (context, states) => const Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Lunch'),
          RawDragHandle(
            edge: RawDragEdge.end,
            child: SizedBox(height: 12, width: 40),
          ),
        ],
      ),
    ),
  ),
  'RawDragPlaces': (context) => RawDragArea(
    child: RawDragPlaces<String, int>(
      label: 'Shelf',
      placeAt: (drag, at) => (at.dx - drag.grab.dx + 30) ~/ 60,
      nextPlace: (drag, from, way) => switch (way) {
        AxisDirection.right when from != 4 => (from ?? -1) + 1,
        AxisDirection.left when from != null && from > 0 => from - 1,
        _ => null,
      },
      rectOf: (place) => Rect.fromLTWH(place * 60, 0, 60, 80),
      placeLabel: (place) => '${place + 1} of 5',
      onAccept: (drag, place) {},
      builder: (context, drag, place) => Text('${place ?? 'Empty'}'),
    ),
  ),
  'RawViewerImage': (context) => const RawViewerImage(
    NetworkImage('https://example.com/bison.jpg'),
    title: 'Bison calf',
    caption: 'Yellowstone',
  ),
  'RawThumbnail': (context) => RawThumbnail(
    images: const [RawViewerImage(NetworkImage('https://example.com/a.jpg'))],
    index: 0,
    onPressed: () {},
    builder: (context, states, picture) =>
        SizedBox.square(dimension: 80, child: picture),
  ),
  'RawControlActions': (context) => RawControlActions(
    onLongPress: () => debugPrint('the menu opens'),
    onLongPressHint: 'Show menu',
    actions: {const .new(label: 'Copy'): () => debugPrint('copied')},
    child: RawButton(
      onPressed: () => debugPrint('opened'),
      builder: (context, states, child) => child!,
      child: const Text('Canal path'),
    ),
  ),
  'RawHoldRegion': (context) {
    void record() {}
    void send() {}
    void discard() {}
    void toggleRecording() {}
    Widget face(BuildContext context, Set<WidgetState> states, Widget? child) =>
        const SizedBox.square(dimension: 48);
    return RawHoldRegion(
      onHoldStart: record,
      onHoldEnd: send,
      onHoldCancel: discard,
      child: RawButton(
        semanticLabel: 'Record',
        onPressed: toggleRecording,
        builder: face,
      ),
    );
  },
  'RawImageCrop': (context) =>
      const RawImageCrop(rect: Rect.fromLTWH(400, 0, 3000, 3000)),
  'RawCroppedImage': (context) {
    final photo = MemoryImage(_pixel);
    const crop = RawImageCrop(rect: Rect.fromLTWH(0, 0, 1, 1));
    return RawCroppedImage(photo, crop, width: 256);
  },
  'RawImageCropper': (context) {
    RawImageCrop? crop;
    void setState(VoidCallback change) => change();
    return RawImageCropper(
      image: const NetworkImage('https://example.com/bison.jpg'),
      value: crop,
      onChanged: (value) => setState(() => crop = value),
      shapes: const [
        RawImageCropShape.ratio(16, 9),
        RawImageCropShape.square(),
      ],
      padding: const EdgeInsets.all(24),
      frameBuilder: (context, details) => Stack(
        children: [
          Positioned.fromRect(
            rect: details.frame,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFFFFFFF), width: 2),
              ),
            ),
          ),
        ],
      ),
      layoutBuilder: (context, details, image) => Column(
        children: [
          Expanded(child: image),
          GestureDetector(
            onTap: details.turnRight,
            child: const Text('Rotate right'),
          ),
        ],
      ),
    );
  },
  'RawImageViewerRoute': (context) => RawImageViewerRoute(
    images: const [RawViewerImage(NetworkImage('https://example.com/a.jpg'))],
    layoutBuilder: (context, details, pictures) => Stack(
      children: [
        Positioned.fill(
          child: FadeTransition(
            opacity: details.presence,
            child: const ColoredBox(color: Color(0xFF000000)),
          ),
        ),
        pictures,
        GestureDetector(onTap: details.close, child: const Text('Close')),
      ],
    ),
  ),
  'RawPartsMeter': (context) => RawPartsMeter(
    parts: const [RawMeterPart('Photos', 84), RawMeterPart('Videos', 61)],
    total: 256,
    semanticLabel: 'Storage',
    builder: (context, details) => RawPartsMeterBar(
      child: SizedBox(
        height: 12,
        child: Row(
          children: [
            for (final part in details.parts)
              Expanded(
                flex: (part.share * 1000).round(),
                child: ColoredBox(color: part.color ?? const Color(0xFF7C3AED)),
              ),
          ],
        ),
      ),
    ),
  ),
  'RawTextField.suggestion': (context) {
    final controller = _own(TextEditingController(text: 'See you'));
    const guess = 'See you on Monday';
    return RawTextField(
      controller: controller,
      maxLines: null,
      suggestion: guess, // 'See you on Monday' for a text of 'See you'
      suggestionButtonBuilder: (context, take) =>
          GestureDetector(onTap: take, child: const Text('Use')),
    );
  },
  'RawTextField': (context) {
    final controller = _own(TextEditingController());
    return RawTextField(
      controller: controller,
      hintText: 'Search',
      builder: (context, field) =>
          RawTextFieldHint(field: field, hint: Text(field.hintText!)),
    );
  },
  'RawTextFieldHint': (context) => RawTextField(
    hintText: 'Your name',
    builder: (context, field) => RawTextFieldHint(
      field: field,
      hint: Text(
        field.hintText!,
        style: const TextStyle(color: Color(0xFF8A8A8A)),
      ),
    ),
  ),
  'RawTextFormField': (context) => RawTextFormField(
    validator: (value) => (value ?? '').isEmpty ? 'Required' : null,
    builder: (context, field) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field.editableText,
        if (field.errorText != null) Text(field.errorText!),
      ],
    ),
  ),
  'RawInputDecorator.isErrorOf': (context) => RawInputDecorator(
    errorText: 'Pick a size.',
    builder: (context, parts) => parts.control,
    child: Builder(
      builder: (context) => RawButton(
        isError: RawInputDecorator.isErrorOf(context),
        onPressed: () {},
        builder: (context, states, child) => const SizedBox(),
      ),
    ),
  ),
  'RawTextSelectionControls': (context) => RawTextSelectionControls(
    handleSize: (lineHeight) => const Size(16, 16),
    handleBuilder: (context, type, lineHeight) => const DecoratedBox(
      decoration: BoxDecoration(
        color: Color(0xFF1B6EF3),
        shape: BoxShape.circle,
      ),
    ),
  ),
  'RawTextSelectionMenu': (context) => RawTextField(
    contextMenuBuilder: (context, editableTextState) =>
        RawTextSelectionMenu.editable(
          context,
          editableTextState,
          builder: (context, menu) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final item in menu.items)
                GestureDetector(onTap: item.onPressed, child: Text(item.label)),
            ],
          ),
        ),
  ),
  'RawTextSelectionMenuBar': (context) => RawTextSelectionMenuBar(
    previousBuilder: (context, onPressed) => RawButton(
      onPressed: onPressed,
      semanticLabel: RawWidgetsLocalizations.of(context).previousPageTooltip,
      builder: (context, states, child) => child!,
      child: const Text('‹'),
    ),
    nextBuilder: (context, onPressed) => RawButton(
      onPressed: onPressed,
      semanticLabel: RawWidgetsLocalizations.of(context).nextPageTooltip,
      builder: (context, states, child) => child!,
      child: const Text('›'),
    ),
    children: [
      for (final word in ['Cut', 'Copy', 'Paste', 'Select All'])
        RawButton(
          onPressed: () {},
          builder: (context, states, child) => child!,
          child: Text(word),
        ),
    ],
  ),
  'RawTextSelectionMenuControl': (context) {
    void copy() {}
    return RawTextSelectionMenuControl(
      onPressed: copy,
      builder: (context, highlighted) => GestureDetector(
        onTap: copy,
        child: Text(highlighted ? '› Copy' : 'Copy'),
      ),
    );
  },
  'RawTextMagnifier': (context) => TextMagnifierConfiguration(
    magnifierBuilder: (context, controller, magnifierInfo) =>
        RawTextMagnifier(magnifierInfo: magnifierInfo, controller: controller),
  ),
  'RawSegmentedButton.layoutBuilder': (context) => RawSegmentedButton<String>(
    options: const ['day', 'week', 'month'],
    selected: const {'week'},
    onSelectionChanged: (next) {},
    layoutBuilder: (context, items) =>
        Row(children: [for (final item in items) Expanded(child: item)]),
    itemBuilder: (context, value, states) => SizedBox(
      width: double.infinity,
      child: Text(value, textAlign: TextAlign.center),
    ),
  ),
  'RawControlBox': (context) =>
      const RawControlBox(minHeight: 40, child: Text('Save')),
  'RawControlBox.grownHeight': (context) => SizedBox(
    height: RawControlBox.grownHeight(
      context,
      40,
      const TextStyle(fontSize: 16, height: 1.5),
    ),
    child: const Center(widthFactor: 1, child: Text('Week')),
  ),
  'RawTextEntryBox': (context) {
    final controller = _own(TextEditingController());
    final focusNode = _own(FocusNode());
    return RawTextEntryBox(
      minHeight: 40,
      controller: controller,
      hint: const Text('Search'),
      child: EditableText(
        controller: controller,
        focusNode: focusNode,
        style: const TextStyle(fontSize: 16),
        cursorColor: const Color(0xFF1B1F24),
        backgroundCursorColor: const Color(0xFF8C959F),
      ),
    );
  },
  'RawShellInsets': (context) =>
      const RawShellInsets(bottomInset: 80, child: Text('Today')),
  'RawSpacingScope': (context) =>
      const RawSpacingScope(spacing: RawSpacing(grid: 2), child: Text('App')),
  'RawTapTargetScope, one line': (context) => const RawTapTargetScope(
    targets: RawTapTargets.material,
    child: Text('App'),
  ),
  'DefaultRawWidgetsLocalizations': (context) =>
      AppTexts(const Locale('de')).searchFieldLabel,
  'RawPopover': (context) => RawPopover(
    anchorBuilder: (context, anchor) =>
        GestureDetector(onTap: anchor.toggle, child: const Text('More')),
    overlayBuilder: (context, info) => const Text('Details'),
  ),
  'RawContextMenu': (context) => RawContextMenu(
    menuChildren: [RawMenuEntry(label: 'Copy', onPressed: () {})],
    itemBuilder: (context, entry, level, states) => Text(entry.label),
    surfaceBuilder: (context, info, items) =>
        Column(mainAxisSize: MainAxisSize.min, children: items),
    child: const Text('Report.pdf'),
  ),
  'rawShortcutKeys': (context) => rawShortcutKeys(
    context,
    const SingleActivator(LogicalKeyboardKey.keyN, meta: true, shift: true),
  ),
  'rawShortcutLabel': (context) => rawShortcutLabel(
    context,
    const SingleActivator(LogicalKeyboardKey.keyS, control: true),
  ),
  'RawPopoverPadding': (context) => const RawPopoverPadding(
    padding: EdgeInsetsDirectional.only(start: 280),
    child: Text('A page beside the side bar'),
  ),
  'RawCalendarDatePicker': (context) {
    final controller = _own(
      RawCalendarController(
        firstDate: DateTime(2026),
        lastDate: DateTime(2030),
      ),
    );
    return RawCalendarDatePicker(
      controller: controller,
      dayBuilder: (context, day, states) => Text(day.label),
    );
  },
  'RawNamedDateRange': (context) {
    final ranges = [
      const RawNamedDateRange.today(),
      RawNamedDateRange.lastDays(7),
      const RawNamedDateRange.thisMonth(),
      RawNamedDateRange(
        'Since the launch',
        (today, firstWeekday) => RawDateRange(DateTime(2026, 3, 2), today),
      ),
    ];
    return ranges;
  },
  'RawNamedDateRanges': (context) {
    final calendar = _own(
      RawCalendarController(
        firstDate: DateTime(2026),
        lastDate: DateTime(2030),
        mode: RawCalendarMode.range,
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RawNamedDateRanges(
          controller: calendar,
          ranges: const [
            RawNamedDateRange.today(),
            RawNamedDateRange.thisMonth(),
          ],
        ),
        Expanded(
          child: RawCalendarDatePicker(
            controller: calendar,
            dayBuilder: (context, day, states) => Text(day.label),
          ),
        ),
      ],
    );
  },
  'rawWeekOf': (context) {
    final (:year, :number) = rawWeekOf(DateTime(2026, 11, 16)); // 2026, 47
    return Text('$number $year');
  },
  'RawPeriodWords': (context) =>
      Text(RawPeriodWords.of(context).quarterYearLabel(DateTime(2026, 11, 16))),
  'RawCalendarBand': (context) {
    const accent = Color(0xFF377AFF);
    return RawCalendarBand(
      child: ColoredBox(color: accent.withValues(alpha: 0.16)),
    );
  },
  'RawCalendarController': (context) => _own(
    RawCalendarController(firstDate: DateTime(2026), lastDate: DateTime(2030)),
  ),
  'RawCarousel': (context) => RawCarousel(
    itemCount: 3,
    itemBuilder: (context, index) => Text('Slide $index'),
  ),
  'RawColorArea': (context) {
    final controller = _own(RawColorController());
    return RawColorArea(
      controller: controller,
      builder: (context, area) => const SizedBox.expand(),
      thumbBuilder: (context, area) => const SizedBox(width: 16, height: 16),
    );
  },
  'RawColorController': (context) =>
      _own(RawColorController(const Color(0xFF3366FF))),
  'RawColorPicker': (context) {
    final controller = _own(RawColorController());
    return RawColorPicker(
      controller: controller,
      areaBuilder: (context, area) => const SizedBox.expand(),
      areaThumbBuilder: (context, area) =>
          const SizedBox(width: 16, height: 16),
      trackBuilder: (context, channel, color) => const SizedBox(height: 8),
      thumbBuilder: (context, states) => const SizedBox(width: 16, height: 16),
    );
  },
  'RawColorSlider': (context) {
    final controller = _own(RawColorController());
    return RawColorSlider(
      controller: controller,
      channel: RawColorChannel.hue,
      trackBuilder: (context, channel, color) => const SizedBox(height: 8),
      thumbBuilder: (context, states) => const SizedBox(width: 16, height: 16),
    );
  },
  'RawCombobox': (context) => RawCombobox<String>(
    options: const ['Apple', 'Pear'],
    fieldBuilder: (context, field) => EditableText(
      controller: field.controller,
      focusNode: field.focusNode,
      style: const TextStyle(),
      cursorColor: const Color(0xFF000000),
      backgroundCursorColor: const Color(0xFF808080),
      onEditingComplete: field.submit,
    ),
    optionBuilder: (context, option, states) => Text(option),
  ),
  'RawCombobox.onCreate': (context) {
    var size = '12';
    void setState(VoidCallback change) => change();
    Widget buildField(BuildContext context, RawComboboxField field) =>
        EditableText(
          controller: field.controller,
          focusNode: field.focusNode,
          style: const TextStyle(),
          cursorColor: const Color(0xFF000000),
          backgroundCursorColor: const Color(0xFF808080),
          onEditingComplete: field.submit,
        );
    Widget buildOption(
      BuildContext context,
      String option,
      Set<WidgetState> states,
    ) => Text(option);
    return RawCombobox<String>(
      options: const ['10', '12', '14'],
      value: size,
      requireSelection: true,
      onSelected: (value) => setState(() => size = value),
      onCreate: (text) => double.tryParse(text) == null ? null : text,
      fieldBuilder: buildField,
      optionBuilder: buildOption,
    );
  },
  'RawSelectKeys': (context) => RawPopover(
    arrowKeyNavigation: true,
    anchorBuilder: (context, anchor) => RawSelectKeys(
      isOpen: anchor.isOpen,
      onOpen: anchor.open,
      child: RawButton(
        onPressed: anchor.toggle,
        builder: (context, states, _) => const Text('Size'),
      ),
    ),
    overlayBuilder: (context, info) => const Text('Small'),
  ),
  'RawSelect': (context) => RawSelect<String>(
    options: const ['Small', 'Medium', 'Large'],
    value: 'Medium',
    onChanged: (size) {},
    fieldBuilder: (context, field) => RawButton(
      focusNode: field.focusNode,
      onPressed: field.toggle,
      expanded: field.isOpen,
      semanticValue: field.label,
      builder: (context, states, _) => Text(field.label ?? 'Size'),
    ),
    optionBuilder: (context, option, states) => Text(option),
  ),
  'RawWebSemanticsActions': (context) {
    final actions = {const CustomSemanticsAction(label: 'Archive'): () {}};
    return RawWebSemanticsActions(
      actions: actions,
      child: Semantics(
        container: true,
        customSemanticsActions: actions,
        child: const Text('Route note'),
      ),
    );
  },
  'RawPressableHeading': (context) => RawPressableHeading(
    level: 3,
    child: Semantics(
      expanded: true,
      child: RawButton(
        onPressed: () {},
        builder: (context, states, _) => const Text('Returns'),
      ),
    ),
  ),
  'RawDisclosure': (context) => RawDisclosure(
    headerBuilder: (context, details) => RawButton(
      onPressed: details.toggle,
      semanticLabel: 'Shipping',
      excludeSemantics: true,
      builder: (context, states, _) => const Text('Shipping'),
    ),
    bodyBuilder: (context, details) => SizeTransition(
      sizeFactor: details.animation,
      child: const Text('Ships in two days.'),
    ),
  ),
  'RawAccordion': (context) => RawAccordion<String>(
    multiple: false,
    child: Column(
      children: [
        for (final topic in const ['Shipping', 'Returns'])
          RawDisclosure(
            value: topic,
            heading: true,
            headerBuilder: (context, details) => RawButton(
              onPressed: details.toggle,
              semanticLabel: topic,
              excludeSemantics: true,
              builder: (context, states, _) => Text(topic),
            ),
            bodyBuilder: (context, details) => SizeTransition(
              sizeFactor: details.animation,
              child: Text('About $topic'),
            ),
          ),
      ],
    ),
  ),
  'RawCheckboxGroup': (context) => RawCheckboxGroup<String>(
    options: const ['Mail', 'Text'],
    initialValue: const {'Mail'},
    onChanged: (checked) {},
    builder: (context, group) => Column(
      children: [
        for (final item in group.items)
          RawButton(
            checked: item.checked,
            onPressed: item.onChanged == null
                ? null
                : () => item.onChanged!(!item.checked),
            semanticLabel: item.value,
            builder: (context, states, _) => Text(item.value),
          ),
      ],
    ),
  ),
  'RawToolbar': (context) => RawToolbar(
    semanticLabel: 'Text formatting',
    child: Row(
      children: [
        RawButton(
          onPressed: () {},
          semanticLabel: 'Bold',
          builder: (context, states, _) => const Text('B'),
        ),
        RawButton(
          onPressed: () {},
          semanticLabel: 'Italic',
          builder: (context, states, _) => const Text('I'),
        ),
      ],
    ),
  ),
  'RawArrowKeyControl': (context) {
    KeyEventResult turnDial(FocusNode node, KeyEvent event) =>
        KeyEventResult.ignored;
    final Widget dial = SizedBox(key: UniqueKey());
    return RawArrowKeyControl(
      child: Focus(
        onKeyEvent: turnDial,
        child: SizedBox.square(dimension: 48, child: dial),
      ),
    );
  },
  'RawToolbarOverflow': (context) => RawToolbar(
    semanticLabel: 'Editing',
    child: RawToolbarOverflow(
      overflowBuilder: (context, hidden) => RawButton(
        onPressed: () {},
        semanticLabel: 'More, ${hidden.length}',
        builder: (context, states, _) => const Text('...'),
      ),
      children: [
        for (final label in const ['Cut', 'Copy', 'Paste'])
          RawButton(
            onPressed: () {},
            builder: (context, states, _) => Text(label),
          ),
      ],
    ),
  ),
  'RawSearchError': (context) =>
      RawSearchError(error: StateError('offline'), retry: () {}),
  'RawCommandPalette': (context) => RawCommandPalette(
    commands: const [RawCommand(label: 'New file')],
    fieldBuilder: (context, field) => EditableText(
      controller: field.controller,
      focusNode: field.focusNode,
      style: const TextStyle(),
      cursorColor: const Color(0xFF000000),
      backgroundCursorColor: const Color(0xFF808080),
      onEditingComplete: field.submit,
    ),
    itemBuilder: (context, command, states) => Text(command.label),
  ),
  'RawCommandShortcut': (context) =>
      RawCommandShortcut(onOpen: () {}, child: const SizedBox()),
  'RawFilterField': (context) => fields,
  'RawFilterDate': (context) => const RawFilterCondition(
    'due',
    RawFilterOperator.before,
    RawFilterDate.weekday(DateTime.friday),
  ),
  'RawFilterRows': (context) {
    final details = RawFilterSelectDetails(
      semanticLabel: 'Field',
      labels: const ['Title', 'Due date'],
      selected: null,
      onSelected: (index) {},
    );
    return RawFilterRows(
      semanticLabel: details.semanticLabel,
      rows: details.rows,
      rowBuilder: (context, row, states) => Text(row.label),
    );
  },
  'RawFilterWords': (context) {
    const fields = [RawFilterField<Task>.text('title', label: 'Title')];
    final filter = RawFilterGroup.fromJson('["title","empty"]', fields);
    return Text(RawFilterWords.of(context).describe(filter, fields));
  },
  'RawFilterWords, a text of your own': (context) =>
      Text(TaskFilterWords.of(context).addFilterLabel),
  'RawFilterGroup': (context) => const RawFilterGroup.all([
    RawFilterCondition(
      'due',
      RawFilterOperator.before,
      RawFilterDate.weekday(DateTime.friday),
    ),
    RawFilterGroup.any([
      RawFilterCondition('project', RawFilterOperator.anyOf, {'guide', 'shop'}),
      RawFilterCondition('hours', RawFilterOperator.greaterThan, 2),
    ]),
  ]),
  'RawTableColumns': (context) {
    var layout = const RawTableLayout();
    void keepLayout(RawTableLayout now) => layout = now;
    const files = [(name: 'Report.pdf', size: '2 MB')];
    return RawTableColumns(
      columns: const [
        RawTableColumn(id: 'name'),
        RawTableColumn(id: 'size', width: 80),
      ],
      layout: layout,
      onLayoutChanged: keepLayout,
      child: Column(
        children: [
          const RawTableLine(
            child: RawTableHeadings(children: [Text('Name'), Text('Size')]),
          ),
          for (final file in files)
            RawTableLine(
              child: RawTableCells(
                children: [Text(file.name), Text(file.size)],
              ),
            ),
        ],
      ),
    );
  },
  'RawDataTable': (context) {
    final controller = _own(
      RawDataTableController<String>(
        rows: const ['a', 'b'],
        columns: [
          RawDataColumn<String>(
            id: 'name',
            label: 'Name',
            sortKey: (row) => row,
          ),
        ],
      ),
    );
    return RawDataTable<String>(
      controller: controller,
      headerBuilder: (context, column, sort, states) => Text(column.label),
      cellBuilder: (context, row, column) => Text(row),
      rowBuilder: (context, row, cells) => Row(children: cells),
    );
  },
  'RawDataTableController': (context) => _own(
    RawDataTableController<String>(
      rows: const ['a', 'b'],
      columns: [
        RawDataColumn<String>(id: 'name', label: 'Name', sortKey: (row) => row),
      ],
    ),
  ),
  'RawDataGrid': (context) {
    final controller = _own(
      RawDataGridController<Uri>(rows: servers, columns: const []),
    );
    return RawDataGrid<Uri>(
      controller: controller,
      semanticLabel: 'Servers',
      rowExtent: 32,
      headingBuilder: (context, heading) => Text(heading.column.label),
      cellBuilder: (context, cell) => Text(cell.text),
    );
  },
  'RawDataGridMenu': (context) {
    final controller = _own(
      RawDataGridController<Uri>(rows: servers, columns: const []),
    );
    return RawDataGridMenu<Uri>(
      controller: controller,
      itemBuilder: (context, item, items, states) => Text(item.label),
      surfaceBuilder: (context, info, items) => Column(children: items),
      builder: (context, chooseColumns) => RawDataGrid<Uri>(
        controller: controller,
        rowExtent: 32,
        headingBuilder: (context, heading) => Text(heading.column.label),
        cellBuilder: (context, cell) => Text(cell.text),
        onChooseColumns: chooseColumns,
      ),
    );
  },
  'RawDataGridColumn': (context) {
    final column = RawDataGridColumn<Uri>.number(
      id: 'port',
      label: 'Port',
      valueOf: (server) => server.port,
      withValue: (server, port) => port == null || port < 65536
          ? server.replace(port: port?.toInt() ?? 0)
          : throw const FormatException('Up to 65535'),
    );
    return Text(column.label);
  },
  'RawDataGridController': (context) => _own(
    RawDataGridController<Uri>(
      rows: servers,
      groupBy: const ['scheme'],
      columns: [
        RawDataGridColumn.text(
          id: 'host',
          label: 'Host',
          valueOf: (server) => server.host,
        ),
        RawDataGridColumn.text(
          id: 'scheme',
          label: 'Scheme',
          valueOf: (server) => server.scheme,
        ),
      ],
    ),
  ),
  'RawDataGridController.lazy': (context) {
    final columns = <RawDataGridColumn<Uri>>[];
    return _own(
      RawDataGridController<Uri>.lazy(
        rowKey: (server) => server,
        load: (request) async {
          final (:servers, :total) = await findServers(
            request.query,
            from: request.first,
            count: request.count,
            sortBy: request.sortColumn,
            descending: request.sortDirection == RawSortDirection.descending,
          );
          return RawDataGridResponse(rows: servers, rowCount: total);
        },
        save: (changes) async {
          final refused = await saveServers([
            for (final change in changes) change.after,
          ]);
          return RawDataGridSaved(refused: refused);
        },
        columns: columns,
      ),
    );
  },
  'RawDataGridGroup': (context) {
    final columns = <RawDataGridColumn<Uri>>[
      RawDataGridColumn.text(
        id: 'country',
        label: 'Country',
        valueOf: (server) => 'PT',
      ),
    ];
    return _own(
      RawDataGridController<Uri>.lazy(
        rowKey: (server) => server,
        groupBy: const ['country'],
        load: (request) async {
          if (request.groupColumn == null) {
            final country = request.group['country']! as String;
            return RawDataGridResponse(
              rows: await serversIn(country, request.first),
            );
          }
          return RawDataGridResponse.groups([
            for (final (:code, :name, :count) in await countServers())
              RawDataGridGroup(code, label: name, rowCount: count),
          ]);
        },
        columns: columns,
      ),
    );
  },
  'RawInputDecorator': (context) => RawInputDecorator(
    labelText: 'Email',
    builder: (context, parts) =>
        Column(children: [?parts.label, parts.control]),
    child: const Text('field'),
  ),
  'RawFieldFormat': (context) => Text('${const IbanFormat().asTyped('DE89')}'),
  'RawFieldFormat.formatter': (context) => RawTextField(
    inputFormatters: [const RawMaskFormat('## ##').formatter],
    builder: (context, field) => field.editableText,
  ),
  'RawFormattedField': (context) => RawFormattedField<String>(
    format: const RawMaskFormat('#### #### #### ####'),
    value: '4111111111111111',
    onChanged: (digits) {},
    fieldBuilder: (context, field) => EditableText(
      controller: field.controller,
      focusNode: field.focusNode,
      keyboardType: field.keyboardType,
      inputFormatters: field.inputFormatters,
      style: const TextStyle(),
      cursorColor: const Color(0xFF000000),
      backgroundCursorColor: const Color(0xFF808080),
    ),
  ),
  'RawForm': (context) => RawForm(onSubmitted: () {}, child: const SizedBox()),
  'RawFormField': (context) => RawFormField<String>(
    validator: (value) => (value ?? '').isEmpty ? 'Required' : null,
    builder: (field) => Text(field.errorText ?? ''),
  ),
  'RawInputGroup': (context) {
    final focusNode = _own(FocusNode());
    return RawInputGroup(
      focusNode: focusNode,
      builder: (context, states, child) => child,
      child: const Text('kg'),
    );
  },
  'RawMenuBar': (context) => RawMenuBar(
    menus: [
      RawMenuEntry(
        label: 'File',
        children: [RawMenuEntry(label: 'New', onPressed: () {})],
      ),
    ],
    itemBuilder: (context, entry, level, states) => Text(entry.label),
    surfaceBuilder: (context, info, items) =>
        Column(mainAxisSize: MainAxisSize.min, children: items),
  ),
  'RawOtpField': (context) => RawOtpField(
    length: 4,
    slotBuilder: (context, slot) => Text(slot.character),
  ),
  'RawOtpController': (context) => _own(RawOtpController(length: 6)),
  'RawPasswordReveal': (context) => RawPasswordReveal(
    builder: (context, password) => Text(password.toggleLabel),
  ),
  'RawPasswordReveal.peek': (context) {
    final text = _own(TextEditingController());
    final focusNode = _own(FocusNode());
    return RawPasswordReveal.peek(
      textController: text,
      focusNode: focusNode,
      builder: (context, password) => Row(
        children: [
          Expanded(
            child: RawTextField(
              controller: text,
              focusNode: focusNode,
              obscureText: password.obscured,
            ),
          ),
          if (password.hasButton)
            RawPasswordPeek(password: password, child: const Text('Show')),
        ],
      ),
    );
  },
  'RawPasswordPeek': (context) => RawPasswordReveal(
    builder: (context, password) =>
        RawPasswordPeek(password: password, child: const Text('Show')),
  ),
  'RawPasswordController': (context) =>
      _own(RawPasswordController(obscured: false)),
  'rawSwipeBack': (context) => rawSwipeBack({
    TargetPlatform.iOS: const FadeUpwardsPageTransitionsBuilder(),
  }),
  'SwipeBackPageTransitionsBuilder': (context) =>
      const SwipeBackPageTransitionsBuilder(
        FadeUpwardsPageTransitionsBuilder(),
      ),
  'RawPage': (context) => Navigator(
    pages: const [
      RawPage<void>(
        transitionsBuilder: FadeUpwardsPageTransitionsBuilder(),
        child: Text('Recipes'),
      ),
    ],
    onDidRemovePage: (page) {},
  ),
  'RawPageRoute': (context) => RawPageRoute<void>(
    transitionsBuilder: const FadeUpwardsPageTransitionsBuilder(),
    builder: (context) => const Text('Recipe'),
  ),
  'RawMenuRoute': (context) => PlannerMenuRoute<void>(const Text('Sort')),
  'RawPageRouteTimes': (context) =>
      NotesPageRoute<void>(builder: (context) => const Text('Recipe')),
  'RawRoutePresentation': (context) => Builder(
    builder: (context) {
      final at = RawRoutePresentation.of(context);
      final label = at.dismissLabel(context);
      if (label == null) return const SizedBox.shrink();
      return Semantics(
        button: true,
        label: label,
        onTap: () => Navigator.maybePop(context),
        child: Text(at == RawRoutePresentation.sheet ? '×' : '‹'),
      );
    },
  ),
  'RawRoutePresentation.of': RawRoutePresentation.of,
  'RawRoutePresentation.dismissLabel': (context) =>
      RawRoutePresentation.of(context).dismissLabel(context),
  'RawRoutePresentationScope': (context) => const RawRoutePresentationScope(
    presentation: RawRoutePresentation.sheet,
    child: Text('Share'),
  ),
  'RawButton': (context) => RawButton(
    onPressed: () {},
    semanticLabel: 'Save',
    builder: (context, states, child) => Opacity(
      opacity: states.contains(WidgetState.pressed) ? 0.6 : 1,
      child: const Text('Save'),
    ),
  ),
  'RawMenuSemantics': (context) => RawMenuSemantics(
    semanticLabel: 'Sort files',
    child: RawMenuRow(
      onPressed: () {},
      semanticLabel: 'Name',
      builder: (context, states) => const Text('Name'),
    ),
  ),
  'RawErrorAnnouncer': (context) => RawErrorAnnouncer(
    errorText: 'Pick a day',
    child: Column(
      children: [
        RawButton(
          semanticHint: 'Pick a day',
          isError: true,
          onPressed: () {},
          builder: (context, states, child) => const Text('Any day'),
        ),
        const ExcludeSemantics(child: Text('Pick a day')),
      ],
    ),
  ),
  'RawErrorBelow': (context) => RawErrorBelow(
    errorText: 'Pick one',
    errorBuilder: (context, error) => error,
    child: RawButton(
      onPressed: () {},
      builder: (context, states, child) => const Text('Delivery'),
    ),
  ),
  'RawPageSemantics': (context) => const RawPageSemantics(
    label: 'Share',
    child: Column(children: [Text('Share'), Text('Only with your team')]),
  ),
  'RawOpener': (context) => RawOpener(
    isOpen: false,
    child: RawButton(
      onPressed: () {},
      builder: (context, states, _) => const Text('Filters'),
    ),
  ),
  'RawSpacing': (context) {
    const app = Text('App');
    return const RawSpacingScope(spacing: RawSpacing(grid: 2), child: app);
  },
  'RawPressReach': (context) {
    final app = SizedBox(key: UniqueKey());
    return RawPressReachScope(
      reach: const RawPressReach.beyondEdge(70),
      child: app,
    );
  },
  'RawPressReachScope': (context) => const RawPressReachScope(
    reach: RawPressReach.beyondEdge(70),
    child: Text('App'),
  ),
  'RawTapTargetScope': (context) {
    const app = Text('App');
    return const RawTapTargetScope(targets: RawTapTargets.material, child: app);
  },
  'RawTapTargetPadding, on its start edge': (context) {
    void onPressed() {}
    Widget face(BuildContext context, Set<WidgetState> states, Widget? child) =>
        const Text('Add');
    return RawTapTargetPadding(
      alignment: AlignmentDirectional.centerStart,
      child: RawButton(onPressed: onPressed, builder: face),
    );
  },
  'RawButton, a small icon in its tap target': (context) {
    void play() {}
    return RawTapTargetPadding(
      child: RawButton(
        semanticLabel: 'Play',
        onPressed: play,
        builder: (context, states, _) => const SizedBox.square(dimension: 16),
      ),
    );
  },
  'RawTapTargetPadding': (context) {
    void onPressed() {}
    Widget face(BuildContext context, Set<WidgetState> states, Widget? child) =>
        const Text('Add');
    return RawTapTargetPadding(
      child: RawButton(onPressed: onPressed, builder: face),
    );
  },
  'RawStyle': (context) {
    final style = RawStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.pressed)
            ? const Color(0xFF1D4ED8)
            : const Color(0xFF2563EB),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20),
      ),
    );
    const themed = RawStyle();
    const states = <WidgetState>{};
    final forwarded = RawStyle.layered([style, themed]);
    final fill =
        RawStyle.first([style, themed], (s) => s.backgroundColor, states) ??
        const Color(0xFFFFFFFF);
    return ColoredBox(
      color: fill,
      child: SizedBox(height: forwarded.isEmpty ? 0 : 40),
    );
  },
  'RawStyleOf': (context) {
    const style = RawStyle();
    const themed = RawStyle();
    const states = <WidgetState>{};
    final look = const RawStyleOf([style, themed], states);
    final fill = look.backgroundColor ?? const Color(0xFFFFFFFF);
    return ColoredBox(color: fill);
  },
  'RawDensity': (context) {
    final height = RawDensity.compact.height(44); // 36
    return SizedBox(height: height, child: const Text('Row'));
  },
  'RawRefreshIndicator': (context) => RawRefreshIndicator(
    onRefresh: () async {},
    indicatorBuilder: (context, details) => const SizedBox(height: 40),
    child: ListView(),
  ),
  'RawRangeSlider': (context) => RawRangeSlider(
    values: const RawRangeValues(20, 80),
    max: 100,
    onChanged: (values) {},
    trackBuilder: (context, track) => const SizedBox(height: 4),
    thumbBuilder: (context, index, states) =>
        const SizedBox(width: 20, height: 20),
  ),
  'RawProgress': (context) => RawProgress(
    value: 0.4,
    semanticLabel: 'Upload',
    builder: (context, details) => SizedBox(
      height: 4,
      child: FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: details.fraction ?? 0.3,
        child: const ColoredBox(color: Color(0xFF2563EB)),
      ),
    ),
  ),
  'RawValueSemantics': (context) => const RawValueSemantics(
    container: true,
    label: 'Storage',
    value: '70%',
    child: SizedBox(
      width: 80,
      height: 4,
      child: ColoredBox(color: Color(0xFF2563EB)),
    ),
  ),
  'RawProgressSemantics': (context) => const RawProgressSemantics(
    value: 0.4,
    semanticLabel: 'Upload',
    child: SizedBox(
      width: 80,
      height: 4,
      child: ColoredBox(color: Color(0xFF2563EB)),
    ),
  ),
  'RawMeter': (context) => RawMeter(
    value: 0.7,
    high: 0.9,
    semanticLabel: 'Storage',
    builder: (context, details) => SizedBox(
      height: 8,
      child: FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: details.fraction,
        child: ColoredBox(
          color: details.zone == RawMeterZone.optimum
              ? const Color(0xFF16A34A)
              : const Color(0xFFDC2626),
        ),
      ),
    ),
  ),
  'RawPageWindow': (context) =>
      const RawPageWindow(shape: RawPageWindowShape.compact).itemsFor(4, 12),
  'RawPagination': (context) => RawPagination(
    page: 2,
    count: 12,
    onChanged: (page) {},
    itemBuilder: (context, details) => SizedBox(
      width: 32,
      height: 32,
      child: Center(
        child: Text(details.item.isGap ? '…' : '${details.item.first + 1}'),
      ),
    ),
    stepBuilder: (context, details) => SizedBox(
      width: 32,
      height: 32,
      child: Center(
        child: Text(details.step == RawPageStep.previous ? '‹' : '›'),
      ),
    ),
  ),
  'RawSwitchDrag': (context) => RawButton(
    role: RawButtonRole.toggleSwitch,
    checked: true,
    onPressed: () {},
    builder: (context, states, _) => RawSwitchDrag(
      value: true,
      onChanged: (value) {},
      builder: (context, thumb) => SizedBox(
        width: 44,
        height: 24,
        child: AnimatedAlign(
          // While it is pushed, the thumb is where the finger is.
          duration: thumb.isHeld
              ? Duration.zero
              : const Duration(milliseconds: 150),
          alignment: AlignmentDirectional(2 * thumb.position - 1, 0),
          child: const Text('●'),
        ),
      ),
    ),
  ),
  'RawSlider': (context) => RawSlider(
    value: 0.5,
    onChanged: (value) {},
    semanticLabel: 'Volume',
    trackBuilder: (context, details) => const Center(
      child: SizedBox(
        height: 4,
        width: double.infinity,
        child: ColoredBox(color: Color(0xFFCBD5E1)),
      ),
    ),
    thumbBuilder: (context, details) => const SizedBox(
      width: 20,
      height: 20,
      child: ColoredBox(color: Color(0xFF2563EB)),
    ),
  ),
  'RawReorderableList': (context) => RawReorderableList<String>(
    items: const ['a', 'b'],
    onReorder: (from, to) {},
    labelOf: (item) => item,
    itemBuilder: (context, item, reorder) => reorder.handle(Text(item)),
  ),
  'RawReorderItemDetails.buildHandle': (context) => RawReorderableList<String>(
    items: const ['a', 'b'],
    onReorder: (from, to) {},
    labelOf: (item) => item,
    itemBuilder: (context, item, reorder) => Row(
      children: [
        Text(item),
        reorder.buildHandle(
          (context, states, _) =>
              Text(states.contains(WidgetState.focused) ? '[=]' : '='),
        ),
      ],
    ),
  ),
  'RawMenuRow': (context) => RawPopover(
    arrowKeyNavigation: true,
    anchorBuilder: (context, anchor) => RawButton(
      onPressed: anchor.toggle,
      builder: (context, states, _) => const Text('More'),
    ),
    overlayBuilder: (context, info) => RawMenuRow(
      onPressed: () => info.closeFor(RawOpenChangeReason.itemPress),
      semanticLabel: 'Rename',
      builder: (context, states) => const Text('Rename'),
    ),
  ),
  'RawSubmenuRow': (context) => RawPopover(
    arrowKeyNavigation: true,
    anchorBuilder: (context, anchor) => RawButton(
      onPressed: anchor.toggle,
      builder: (context, states, _) => const Text('More'),
    ),
    overlayBuilder: (context, info) => RawSubmenuRow(
      entry: RawMenuEntry(
        label: 'Move to',
        children: [
          RawMenuEntry(
            label: 'Archive',
            onPressed: () => info.closeFor(RawOpenChangeReason.itemPress),
          ),
        ],
      ),
      itemBuilder: (context, entry, level, states) => Text(entry.label),
      surfaceBuilder: (context, info, items) =>
          Column(mainAxisSize: MainAxisSize.min, children: items),
    ),
  ),
  'RawScrollArea': (context) {
    final controller = _own(ScrollController());
    return RawScrollArea(
      controller: controller,
      thumbBuilder: (context, thumb) =>
          const ColoredBox(color: Color(0x66000000)),
      child: SingleChildScrollView(
        controller: controller,
        child: const Text('Terms'),
      ),
    );
  },
  'RawSideSheetRoute': (context) => RawSideSheetRoute<void>(
    builder: (context, sheet) => const SizedBox(width: 320),
  ),
  'RawSplitButton': (context) => RawSplitButton(
    label: 'Save',
    onPressed: () {},
    actions: [RawSplitAction(label: 'Save as', onPressed: () {})],
    buttonBuilder: (context, details) => Text(details.part.name),
    itemBuilder: (context, action, states) => Text(action.label),
    surfaceBuilder: (context, info, items) =>
        Column(mainAxisSize: MainAxisSize.min, children: items),
  ),
  'RawSplitView': (context) => RawSplitView(
    first: const SizedBox(),
    second: const SizedBox(),
    dividerBuilder: (context, states, axis) =>
        const ColoredBox(color: Color(0xFFDDDDDD), child: SizedBox.expand()),
  ),
  'RawSwipeActionsSemantics': (context) => RawSwipeActions(
    endActions: [RawSwipeAction(label: 'Delete', onPressed: () {})],
    actionBuilder: (context, action, details) => Text(action.label),
    child: Semantics(
      container: true,
      button: true,
      onTap: () {},
      child: const RawSwipeActionsSemantics(child: Text('Message')),
    ),
  ),
  'RawSwipeActions': (context) => RawSwipeActions(
    endActions: [
      RawSwipeAction(
        label: 'Delete',
        onPressed: () {},
        isDestructiveAction: true,
      ),
    ],
    actionBuilder: (context, action, details) => Text(action.label),
    child: const Text('Message'),
  ),
  'RawTagInput': (context) => RawTagInput<String>(
    values: const ['red'],
    onChanged: (values) {},
    onCreate: (text) => text,
    fieldBuilder: (context, field) => EditableText(
      controller: field.controller,
      focusNode: field.focusNode,
      style: const TextStyle(),
      cursorColor: const Color(0xFF000000),
      backgroundCursorColor: const Color(0xFF808080),
      onEditingComplete: field.submit,
    ),
    optionBuilder: (context, option, states) => Text(option),
    tagBuilder: (context, value, tag) => Text(value),
  ),
  'RawToaster': (context) => RawToaster(
    toastBuilder: (context, details) => Text(details.toast.message),
    child: const SizedBox(),
  ),
  'RawTypeToFind': (context) => RawTypeToFind(
    child: Column(
      children: [
        for (final city in ['Lima', 'Lisbon', 'Oslo'])
          RawButton(
            onPressed: () {},
            semanticLabel: city,
            builder: (context, states, _) => Text(city),
          ),
      ],
    ),
  ),
  'RawScrollPadding': (context) => RawScrollPadding(
    padding: const EdgeInsets.only(top: 56),
    child: ListView(
      padding: const EdgeInsets.only(top: 56),
      children: const [Text('First'), Text('Second')],
    ),
  ),
  'RawListIndex': (context) {
    const people = [
      ('A', ['Ada', 'Ann']),
      ('B', ['Bo']),
    ];
    return RawListIndex(
      markExtent: 14,
      markBuilder: (context, mark) => Text(mark.label ?? '•'),
      child: CustomScrollView(
        slivers: [
          for (final (letter, names) in people)
            RawSliverList(
              indexLabels: {0: letter},
              delegate: SliverChildListDelegate([
                Text(letter),
                for (final name in names) Text(name),
              ]),
            ),
        ],
      ),
    );
  },
  'RawSliverList': (context) {
    final rows = _own(RawListController());
    return CustomScrollView(
      slivers: [
        RawSliverList.builder(
          controller: rows,
          itemCount: 5000,
          itemBuilder: (context, index) => Text('Row $index'),
        ),
      ],
    );
  },
  'RawListController': (context) {
    final rows = _own(RawListController(initialIndex: 1));
    const messages = ['Are we still on for tonight?', 'Yes, see you at six.'];
    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              RawSliverList.builder(
                controller: rows,
                itemCount: messages.length,
                itemBuilder: (context, index) => Text(messages[index]),
              ),
            ],
          ),
        ),
        ListenableBuilder(
          listenable: rows,
          builder: (context, _) => (rows.lastVisible ?? 0) < messages.length - 1
              ? GestureDetector(
                  onTap: () => rows.show(messages.length - 1),
                  child: const Text('Newest'),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  },
  'RawListSelection': (context) => RawListSelection<String>(
    values: const ['Lima', 'Lisbon', 'Oslo'],
    selected: const {'Lima'},
    onChanged: (cities) {},
    labelOf: (city) => city,
    child: ListView(
      children: [
        for (final city in ['Lima', 'Lisbon', 'Oslo'])
          RawListSelectionItem<String>(
            value: city,
            builder: (context, row) => RawButton(
              focusNode: row.focusNode,
              onPressed: row.press,
              builder: (context, states, _) => Text(city),
            ),
          ),
      ],
    ),
  ),
  'RawListSelection.frameBuilder': (context) => RawListSelection<int>(
    values: [for (var i = 0; i < 20; i++) i],
    selected: const {},
    multiple: true,
    onChanged: (photos) {},
    grid: true,
    frameBuilder: (context) => const ColoredBox(color: Color(0x1A000000)),
    child: GridView.count(
      crossAxisCount: 4,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        for (var i = 0; i < 20; i++)
          RawListSelectionItem<int>(
            value: i,
            builder: (context, card) => RawButton(
              focusNode: card.focusNode,
              onPressed: card.press,
              builder: (context, states, _) => Text('Photo $i'),
            ),
          ),
      ],
    ),
  ),
  'RawListSelectionItemDetails.handle': (context) => RawListSelection<String>(
    values: const ['Lima'],
    selected: const {},
    multiple: true,
    editing: true,
    onChanged: (cities) {},
    child: RawListSelectionItem<String>(
      value: 'Lima',
      builder: (context, row) => RawButton(
        focusNode: row.focusNode,
        onPressed: row.press,
        builder: (context, states, _) => Row(
          children: [
            if (row.editing)
              row.handle(
                SizedBox(width: 48, child: Text(row.selected ? '●' : '○')),
              ),
            const Text('Lima'),
          ],
        ),
      ),
    ),
  ),
  'RawListSelectionItem': (context) => RawListSelection<String>(
    values: const ['Lima'],
    selected: const {},
    onChanged: (cities) {},
    child: RawListSelectionItem<String>(
      value: 'Lima',
      builder: (context, row) => RawButton(
        focusNode: row.focusNode,
        onPressed: row.press,
        builder: (context, states, _) => const Text('Lima'),
      ),
    ),
  ),
  'RawTooltipFocusTrigger': (context) => RawTooltip(
    semanticsTooltip: 'Save the report',
    tooltipBuilder: (context, animation) => const Text('Save the report'),
    child: const RawTooltipFocusTrigger(child: Focus(child: Text('Save'))),
  ),
  'RawTooltipPlacement': (context) => RawTooltipPlacement(
    builder: (context, positionDelegate) => RawTooltip(
      semanticsTooltip: 'Save the report',
      positionDelegate: positionDelegate,
      ignorePointer: true,
      tooltipBuilder: (context, animation) =>
          Text('Save the report, ${RawTooltipPlacement.sideOf(context)}'),
      child: const RawTooltipFocusTrigger(child: Text('Save')),
    ),
  ),
  'RawWrap': (context) => const IntrinsicWidth(
    child: RawWrap(spacing: 8, children: [Text('Ada'), Text('Kit')]),
  ),
  'RawTooltipContent': (context) => _pin(const Text('Pin'), pinned: false),
  'RawTooltipSemantics': (context) => RawTooltipSemantics(
    child: RawTooltip(
      semanticsTooltip: 'Save',
      tooltipBuilder: (context, animation) => const Text('Save'),
      child: Semantics(button: true, label: 'Save', child: const Text('S')),
    ),
  ),
  'RawTooltipSemantics.isRound': (context) {
    const button = Text('S');
    const tipped = LookTooltip(message: 'Save', child: button);
    Widget build(BuildContext context) =>
        RawTooltipSemantics.isRound(context) ? button : tipped;
    return Builder(builder: build);
  },
  'RawRadioGroupTraversal': (context) {
    String? chosen = 'Day';
    void choose(String? value) => chosen = value;
    const dayRadio = LookRadio<String>(value: 'Day');
    const weekRadio = LookRadio<String>(value: 'Week');
    return RadioGroup<String>(
      groupValue: chosen,
      onChanged: choose,
      child: const RawRadioGroupTraversal<String>(
        child: Column(children: [dayRadio, weekRadio]),
      ),
    );
  },
  'RawPressAction': (context) {
    void send() {}
    const face = Text('Send');
    return FocusableActionDetector(
      actions: {
        ActivateIntent: RawPressAction<ActivateIntent>(send),
        // Enter in a browser.
        ButtonActivateIntent: RawPressAction<ButtonActivateIntent>(send),
      },
      child: face,
    );
  },
  'RawStepButtons': (context) {
    final guests = MediaQuery.sizeOf(context).width ~/ 200;
    const minus = Text('-');
    const plus = Text('+');
    return RawStepButtons(child: Row(children: [minus, Text('$guests'), plus]));
  },
  'RawRadioButton': (context) {
    Widget radioBox(Set<WidgetState> states, bool chosen) =>
        Text(chosen ? 'Day, chosen' : 'Day');
    return RadioGroup<String>(
      groupValue: 'Day',
      onChanged: (value) {},
      child: RawRadioGroupTraversal<String>(
        // Inside the group, where RadioGroup.maybeOf finds it.
        child: Builder(
          builder: (context) => MergeSemantics(
            child: RawRadioButton<String>(
              value: 'Day',
              groupRegistry: RadioGroup.maybeOf<String>(context),
              builder: (context, radio, states) => Semantics(
                label: 'Day',
                child: ExcludeSemantics(
                  child: radioBox({
                    ...states,
                    if (radio.downPosition != null) WidgetState.pressed,
                  }, radio.value ?? false),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  },
  'RawChipGroup': (context) => RawChipGroup(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final tag in const ['Planning', 'Design'])
        RawTapTargetPadding(child: Text(tag)),
    ],
  ),
  'RawSegmentedButton': (context) => RawSegmentedButton<String>(
    options: const ['day', 'week'],
    selected: const {'day'},
    onSelectionChanged: (next) {},
    itemBuilder: (context, value, states) => Text(value),
  ),
  'RawTree': (context) {
    final controller = _own(
      RawTreeController<String>(
        roots: const ['src'],
        childrenOf: (node) => const [],
      ),
    );
    return RawTree<String>(
      controller: controller,
      labelOf: (node) => node,
      rowBuilder: (context, item) => Text(item.row.node),
    );
  },
  'RawTree.onMove': (context) {
    final controller = _own(
      RawTreeController<String>(
        roots: const ['src'],
        childrenOf: (node) => const [],
      ),
    );
    return RawTree<String>(
      controller: controller,
      labelOf: (node) => node,
      rowBuilder: (context, item) => Text(item.row.node),
      lineBuilder: (context, depth) => const SizedBox(height: 2),
      onMove: (move) {},
    );
  },
  'RawTree.onPressed': (context) {
    final controller = _own(
      RawTreeController<String>(
        roots: const ['src'],
        childrenOf: (node) => const [],
        multiSelectionEnabled: true,
      ),
    );
    return RawTree<String>(
      controller: controller,
      labelOf: (node) => node,
      onPressed: (item) => item.hasChildren ? item.toggle() : item.select(),
      rowBuilder: (context, item) => Row(
        children: [
          GestureDetector(
            onTap: item.select,
            child: Text(item.selected ? '☑' : '☐'),
          ),
          Text(item.row.node),
        ],
      ),
    );
  },
  'RawTreeController.loadChildren': (context) {
    final files = <String, List<String>>{};
    Future<List<String>> list(String folder) async => const ['Hut.jpg'];
    return _own(
      RawTreeController<String>(
        roots: const ['Photos'],
        childrenOf: (folder) => files[folder] ?? const [],
        hasChildrenToLoad: (folder) => !files.containsKey(folder),
        loadChildren: (folder) async => files[folder] = await list(folder),
      ),
    );
  },
  'RawTreeController': (context) => _own(
    RawTreeController<String>(
      roots: const ['src'],
      childrenOf: (node) => const [],
    ),
  ),
  'RawValueHandle': (context) => RawValueHandle(
    value: 0.5,
    onChanged: (value) {},
    semanticLabel: 'Volume',
    builder: (context, states) => const SizedBox(width: 20, height: 20),
  ),
  'Localizations': (context) => Localizations(
    locale: const Locale('en'),
    delegates: const [
      DefaultRawWidgetsLocalizations.delegate,
      DefaultWidgetsLocalizations.delegate,
    ],
    child: Builder(
      builder: (context) =>
          Text(RawWidgetsLocalizations.of(context).carouselLabel),
    ),
  ),
  'RawWidgetsLocalizations.delegates': (context) => WidgetsApp(
    color: const Color(0xFF000000),
    localizationsDelegates: RawWidgetsLocalizations.delegates,
    supportedLocales: RawWidgetsLocalizations.supportedLocales,
    builder: (context, child) => const Text('App'),
  ),
  'rawReduceMotionOf': (context) => rawReduceMotionOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 200),
  'RawMotionPolicy': (context) {
    final controller = AnimationController(vsync: const TestVSync());
    _disposers.add(controller.dispose);
    return controller.springTo(
      1,
      RawMotionPolicy.of(context).spatial(dampingRatio: 0.6, stiffness: 800),
    );
  },
  'RawKeylineRegion': (context) => const RawKeylineRegion(
    label: 'Settings',
    indents: [40],
    child: Text('Settings'),
  ),
  'RawKeylineFace': (context) =>
      const RawKeylineFace(child: SizedBox(width: 120, height: 40)),
  'RawCapCenter': (context) =>
      const RawCapCenter(capHeightFactor: 0.711, child: Text('Save')),
  'RawLabel': (context) => const RawLabel(child: Text('Save')),
  'RawMotion.durationOf': (context) => AnimatedOpacity(
    opacity: .5,
    duration: RawMotion.durationOf(
      fade,
      mode: RawMotionScope.of(context),
      effects: true,
    ),
    curve: RawMotion.curveOf(
      fade,
      mode: RawMotionScope.of(context),
      effects: true,
    ),
    child: const Text('Saved'),
  ),
  'RawMotion.curveOf': (context) => AnimatedContainer(
    duration: RawMotion.durationOf(press),
    curve: RawMotion.curveOf(press),
    width: 320,
    child: const Text('Panel'),
  ),
  'RawMotionScope': (context) =>
      const RawMotionScope(mode: RawMotionMode.off, child: Text('App')),
  'RawTypeface': (context) => const RawTypeface(
    family: 'Inter',
    capHeight: 0.728,
  ).apply(const TextStyle(fontSize: 14)),
  'rawWithKeySigns': (context) => TextStyle(
    fontFamily: 'packages/planner_ui/Planner Sans',
    fontFamilyFallback: rawWithKeySigns(null),
  ),
  'RawTypefaceScope': (context) => const RawTypefaceScope(
    typefaces: [RawTypeface(family: 'Mine', capHeight: 0.7)],
    child: Text('Save', style: TextStyle(fontFamily: 'Mine')),
  ),
  'RawTypefaceScope.merge': (context) => RawTypefaceScope.merge(
    typefaces: const [RawTypeface(family: 'Mine', capHeight: 0.7)],
    child: const Text('Save'),
  ),
  'rangeWords': (context) {
    final range = RawDateRange(DateTime(2026, 11, 23), DateTime(2026, 12, 18));
    final words = RawWidgetsLocalizations.of(context);
    return Text(
      rangeWords(
        context,
        words.formatMediumDate(range.start),
        words.formatMediumDate(range.end!),
      ),
    );
  },
  'upperCaseFor': (context) {
    const label = 'Bilgi';
    return Text(
      upperCaseFor(label, Localizations.maybeLocaleOf(context)),
      semanticsLabel: label,
    );
  },
  'RawHaptics': (context) {
    RawHaptics.of(context).selectionChanged?.call();
    return null;
  },
  'RawPlatformScope': (context) => RawPlatformScope(
    platform: TargetPlatform.iOS,
    child: ScrollConfiguration(
      behavior: ScrollConfiguration.of(context)
          .copyWith(platform: TargetPlatform.iOS),
      child: const Text('Preview'),
    ),
  ),
  'RawDevice.of': (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(size: const Size(390, 844)),
    child: const RawPlatformScope(
      platform: TargetPlatform.iOS,
      child: Text('Preview'),
    ),
  ),
  'RawSystemSettings': (context) {
    final solid = RawSystemSettings.of(context).reduceTransparency;
    final color = Color(solid ? 0xFF202020 : 0x80202020);
    return ColoredBox(color: color, child: const Text('Files'));
  },
  'RawStatusBarScrollToTop': (context) => RawStatusBarScrollToTop(
    child: ListView.builder(
      primary: true,
      itemCount: 50,
      itemBuilder: (context, index) => Text('Row $index'),
    ),
  ),
  'RawPageKeys': (context) => RawPageKeys(
    child: ListView.builder(
      itemCount: 50,
      itemBuilder: (context, index) => Text('Row $index'),
    ),
  ),
  'RawHapticsScope': (context) =>
      const RawHapticsScope(haptics: RawHaptics.silent(), child: Text('Quiet')),
  'RawPickerColumn': (context) => RawPickerColumn(
    itemCount: 12,
    itemLabel: (index) => 'Month ${index + 1}',
    semanticLabel: 'Month',
  ),
  'RawPicker': (context) => RawPicker(
    columns: (selection) => [
      RawPickerColumn(
        itemCount: 24,
        itemLabel: (index) => '$index',
        semanticLabel: 'Hour',
        looping: true,
      ),
    ],
    selection: const [9],
    onChanged: (selection) {},
    itemExtent: 40,
    itemBuilder: (context, details) => Center(child: Text(details.label)),
  ),
  'RawTimeOfDay': (context) => Text(
    RawWidgetsLocalizations.of(context)
        .formatTimeOfDay(const RawTimeOfDay(hour: 15, minute: 5)),
  ),
  'RawTimeFormatting': (context) => Text(
    RawWidgetsLocalizations.of(context)
        .formatMinute(const RawTimeOfDay(hour: 9, minute: 5)),
  ),
  'RawPickerWords': (context) =>
      Text(RawWidgetsLocalizations.of(context).datePickerHelpText),
  'RawPartWords': (context) =>
      Text(RawWidgetsLocalizations.of(context).tourStepLabel(2, 5)),
  'RawFileSizeFormatting': (context) =>
      Text(RawWidgetsLocalizations.of(context).formatFileSize(1572864)),
  'RawTranslations': (context) => Text(
    RawTranslations.of(context, const {
      'de': {'week': 'Woche {week}'},
      'ja': {'week': '第 {week} 週'},
    }).text('week', 'Week 3', {'week': '3'}),
  ),
  'RawGauge': (context) => RawGauge(
    value: 72,
    max: 120,
    high: 100,
    semanticLabel: 'Speed',
    valueFormat: const RawChartValueFormat(suffix: ' km/h'),
    builder: (context, details) => Text(details.valueLabel),
  ),
  'RawHeatmap': (context) => RawHeatmap(
    semanticLabel: 'Commits',
    values: const [
      [1, 0, 4],
      [2, 6, null],
    ],
    rowLabels: const ['Mon', 'Tue'],
    columnLabels: const ['9 AM', '10 AM', '11 AM'],
    builder: (context, heatmap) => CustomPaint(size: heatmap.size),
  ),
  'RawStat': (context) => RawStat(
    label: 'Revenue',
    value: r'$12,400',
    change: '12%',
    trend: RawStatTrend.up,
    builder: (context, details) => Text(details.value),
  ),
  'RawChatMessage': (context) => RawChatMessage(
    side: RawChatSide.outgoing,
    text: 'See you at six',
    status: RawChatStatus.read,
    builder: (context, details) => const Text('See you at six'),
  ),
  'RawStatValue': (context) => const RawStatValue(child: Text(r'$12,400')),
  'RawTapTargets.inLine': (context) => RawTapTargetScope(
    targets: RawTapTargets.of(context).inLine,
    child: const Text('Files / A / Drafts'),
  ),
  'RawBackdropBlur': (context) => const RawBackdropSurface(
    child: Stack(
      children: [
        Positioned.fill(
          child: RawBackdropBlur(sigma: 24, shape: StadiumBorder()),
        ),
        Padding(padding: EdgeInsets.all(16), child: Text('Now playing')),
      ],
    ),
  ),
  'RawStatGroup': (context) => const RawStatGroup(
    child: Row(
      children: [
        Expanded(child: RawStatValue(fit: true, child: Text('15h 45m'))),
        Expanded(child: RawStatValue(fit: true, child: Text(r'$12,400'))),
      ],
    ),
  ),
  'RawRulerPicker': (context) => RawRulerPicker(
    value: 72,
    min: 30,
    max: 200,
    onChanged: (kg) {},
    semanticLabel: 'Weight',
    tickBuilder: (context, tick) => Container(
      width: 1,
      height: tick.isMajor ? 24 : 12,
      color: const Color(0xFF000000),
    ),
  ),
  'RawDialPicker': (context) => RawDialPicker(
    value: 21,
    min: 10,
    max: 30,
    step: 0.5,
    onChanged: (celsius) {},
    semanticLabel: 'Temperature',
    builder: (context, dial) =>
        SizedBox.square(dimension: 160, child: Center(child: Text(dial.label))),
  ),
  'RawDateTimePicker': (context) => RawDateTimePicker(
    initialValue: DateTime(2026, 12, 10, 9, 30),
    firstDate: DateTime(2026),
    lastDate: DateTime(2030),
    onCommit: (when) {},
    builder: (context, picker) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RawCalendarDatePicker(
          controller: picker.calendar,
          dayBuilder: (context, day, states) => Text('${day.date.day}'),
        ),
        RawTimeField(
          value: picker.time,
          onChanged: picker.onTimeChanged,
          onEditingComplete: picker.commit,
          segmentBuilder: (context, segment) => Text(segment.text),
        ),
      ],
    ),
  ),
  'RawTour': (context) => RawTour(
    steps: const [RawTourStep(semanticLabel: 'Welcome')],
    step: 0,
    onStepChanged: (step) {},
    cardBuilder: (context, tour) => Text(tour.stepLabel),
    child: const SizedBox(),
  ),
  'RawMoney': (context) {
    const rate = RawMoney(8500, 'EUR'); // €85.00
    const hours = 12;
    final total = RawMoney(rate.minorUnits * hours, rate.currency);
    return Text('${total.minorUnits}', textDirection: TextDirection.ltr);
  },
  'RawSchedule': (context) {
    final nine = DateTime(2027, 1, 5, 9);
    final meetings = [
      (title: 'Review', from: nine, to: nine.add(const Duration(hours: 1))),
    ];
    final schedule = RawSchedule(
      view: const RawScheduleView.days(3),
      events: meetings,
      slotOf: (meeting) => RawScheduleSlot(meeting.from, meeting.to),
      labelOf: (meeting) => meeting.title,
      eventBuilder: (context, event) => ColoredBox(
        color: const Color(0xFFCFE0FF),
        child: Text('${event.label}, ${event.timeLabel}'),
      ),
    );
    return schedule;
  },
  'RawScheduleSlot': (context) {
    final review = RawScheduleSlot(
      DateTime(2027, 1, 5, 9, 30),
      DateTime(2027, 1, 5, 11),
    );
    final holiday = RawScheduleSlot.allDay(
      DateTime(2027, 1, 6),
      DateTime(2027, 1, 8),
    );
    return Text('${review.duration}, ${holiday.lastDay}');
  },
  'RawScheduleText': (context) => const RawScheduleText(
    extent: 16,
    child: Text('Review', style: TextStyle(fontSize: 12, height: 16 / 12)),
  ),
  'RawScheduleEventText': (context) => RawSchedule(
    events: [DateTime(2027, 1, 5, 9)],
    slotOf: (start) =>
        RawScheduleSlot(start, start.add(const Duration(hours: 1))),
    labelOf: (start) => 'Review',
    eventBuilder: (context, event) => RawScheduleEventText(
      event,
      style: const TextStyle(fontSize: 12, height: 16 / 12),
      timeStyle: const TextStyle(fontSize: 12, height: 16 / 12),
    ),
  ),
  'RawContentsHeading': (context) => const RawContentsHeading(
    label: 'From a file',
    level: 2,
    child: Text('From a file'),
  ),
  'RawContents': (context) => RawContents(
    sideBuilder: (context, contents) => RawContentsList(
      contents: contents,
      entryBuilder: (context, entry, states) => Text(entry.label),
    ),
    topBuilder: (context, contents) => Text(contents.current.label),
    child: const SingleChildScrollView(
      child: Column(
        children: [
          RawContentsHeading(label: 'Install', child: Text('Install')),
          RawContentsHeading(label: 'Configure', child: Text('Configure')),
        ],
      ),
    ),
  ),
  'RawContentsList': (context) => RawContents(
    sideBuilder: (context, contents) => RawContentsList(
      contents: contents,
      markBuilder: (context) => const ColoredBox(color: Color(0x1F3366FF)),
      entryBuilder: (context, entry, states) => Padding(
        padding: EdgeInsetsDirectional.only(
          start: 16.0 * contents.depthOf(entry),
        ),
        child: Text(entry.label),
      ),
    ),
    child: const SingleChildScrollView(
      child: Column(
        children: [
          RawContentsHeading(label: 'Install', child: Text('Install')),
          RawContentsHeading(label: 'Configure', child: Text('Configure')),
        ],
      ),
    ),
  ),
  'RawContentsMenu': (context) => RawContents(
    topBuilder: (context, contents) => RawContentsMenu(
      contents: contents,
      pagePadding: 16,
      buttonBuilder: (context, anchor, margin) => RawButton(
        onPressed: anchor.toggle,
        expanded: anchor.isOpen,
        builder: (context, states, _) => Padding(
          padding: EdgeInsets.symmetric(horizontal: margin, vertical: 12),
          child: Text(contents.current.label),
        ),
      ),
      overlayBuilder: (context, info) => ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: RawContentsList(
          contents: contents,
          onShown: (_) => info.close(),
          entryBuilder: (context, entry, states) => Text(entry.label),
        ),
      ),
    ),
    child: const SingleChildScrollView(
      child: Column(
        children: [
          RawContentsHeading(label: 'Install', child: Text('Install')),
          RawContentsHeading(label: 'Configure', child: Text('Configure')),
        ],
      ),
    ),
  ),
  'RawContentsTitle': (context) => RawContents(
    topBuilder: (context, contents) => RawContentsTitle(
      contents: contents,
      style: const TextStyle(color: Color(0xFF666666)),
      sectionStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
    child: const SingleChildScrollView(
      child: Column(
        children: [
          RawContentsHeading(label: 'Install', child: Text('Install')),
          RawContentsHeading(label: 'Configure', child: Text('Configure')),
        ],
      ),
    ),
  ),
  'RawPlayerControls': (context) => RawPlayerControls(
    playback: playback,
    onPlay: () {},
    onPause: () {},
    controlsBuilder: (context, details) => GestureDetector(
      onTap: details.playOrPause,
      child: Text(details.playback.isPlaying ? 'Pause' : 'Play'),
    ),
    child: const AspectRatio(aspectRatio: 16 / 9),
  ),
  'RawPlayerLine': (context) => RawPlayerControls(
    playback: playback,
    onPlay: () {},
    onPause: () {},
    onSeek: (position) {},
    controlsBuilder: (context, details) => Align(
      alignment: Alignment.bottomCenter,
      child: RawPlayerLine(
        details: details,
        trackBuilder: (context, line) => Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          child: FractionallySizedBox(
            widthFactor: line.fraction,
            child: const ColoredBox(
              color: Color(0xFF2563EB),
              child: SizedBox(width: double.infinity, height: 4),
            ),
          ),
        ),
      ),
    ),
  ),
  'RawWizard': (context) => RawWizard(
    steps: const [
      RawWizardStep(id: 'name', title: 'Name', child: SizedBox()),
      RawWizardStep(id: 'review', title: 'Review', child: SizedBox()),
    ],
    onFinished: () {},
    builder: (context, wizard) => Column(
      children: [
        Text('${wizard.stepLabel}, ${wizard.step.title}'),
        wizard.body,
        RawButton(
          onPressed: wizard.onNext,
          focusNode: wizard.nextFocusNode,
          builder: (context, states, _) => const Text('Next'),
        ),
      ],
    ),
  ),
  'RawTourBarrier': (context) =>
      const RawTourBarrier(hole: Rect.fromLTWH(16, 80, 120, 40)),
  'RawDateTimeField': (context) => RawDateTimeField(
    value: DateTime(2026, 12, 10, 9, 30),
    onChanged: (when) {},
    segmentBuilder: (context, segment) => Text(segment.text),
  ),
  'RawDateField': (context) => RawDateField(
    value: DateTime(2026, 11, 16),
    onChanged: (day) {},
    segmentBuilder: (context, details) => Text(details.text),
  ),
  'RawTimeField': (context) => RawTimeField(
    value: const RawTimeOfDay(hour: 9, minute: 30),
    onChanged: (time) {},
    segmentBuilder: (context, details) => Text(details.text),
  ),
  'RawTimeRange': (context) {
    const night = RawTimeRange(
      RawTimeOfDay(hour: 22, minute: 0),
      RawTimeOfDay(hour: 6, minute: 0),
    );
    final length = night.duration; // 8 hours
    return Text('${length.inHours}');
  },
  'RawTimeRangeDraft': (context) => RawTimeRangeDraft(
    value: const RawTimeRange(
      RawTimeOfDay(hour: 9, minute: 0),
      RawTimeOfDay(hour: 17, minute: 30),
    ),
    onChanged: (range) {},
    builder: (context, range, onChanged) => RawTimeRangeField(
      value: range,
      onChanged: onChanged,
      segmentBuilder: (context, segment) => Text(segment.text),
    ),
  ),
  'RawTimeRangeField': (context) => RawTimeRangeField(
    value: const RawTimeRange(
      RawTimeOfDay(hour: 9, minute: 0),
      RawTimeOfDay(hour: 17, minute: 30),
    ),
    onChanged: (range) {},
    segmentBuilder: (context, segment) => Text(segment.text),
  ),
  'RawPhoneNumber': (context) {
    final number = RawPhoneNumber.tryParse('020 7946 0018', country: 'GB');
    final toStore = number?.number; // +442079460018
    final toShow = number?.formatted; // +44 20 7946 0018
    return Text('$toShow $toStore');
  },
  'RawPhoneField': (context) => RawPhoneField(
    value: const RawPhoneNumber('+442079460018'),
    onChanged: (number) {},
    fieldBuilder: (context, field) => EditableText(
      controller: field.controller,
      focusNode: field.focusNode,
      keyboardType: field.keyboardType,
      inputFormatters: field.inputFormatters,
      autofillHints: field.autofillHints,
      textDirection: TextDirection.ltr,
      style: const TextStyle(),
      cursorColor: const Color(0xFF000000),
      backgroundCursorColor: const Color(0xFF808080),
    ),
  ),
  'RawPhoneFormField': (context) => RawPhoneFormField(
    validator: (number) => number == null ? 'Enter a phone number' : null,
    onSaved: (number) {},
    builder: (context, form) => RawPhoneField(
      value: form.value,
      onChanged: form.onChanged,
      controller: form.controller,
      focusNode: form.focusNode,
      fieldBuilder: (context, field) => RawInputDecorator(
        labelText: 'Phone',
        errorText: form.errorText ?? field.errorText,
        builder: (context, parts) =>
            Column(children: [?parts.label, parts.control, ?parts.error]),
        child: EditableText(
          controller: field.controller,
          focusNode: field.focusNode,
          inputFormatters: field.inputFormatters,
          style: const TextStyle(),
          cursorColor: const Color(0xFF000000),
          backgroundCursorColor: const Color(0xFF808080),
        ),
      ),
    ),
  ),
  'RawCountryList': (context) => RawPhoneField(
    value: null,
    onChanged: (number) {},
    fieldBuilder: (context, field) => RawCountryList(
      countries: field.countries,
      topCount: field.topCount,
      value: field.country,
      onSelected: (country) => field.onCountryChanged?.call(country.code),
      fieldBuilder: (context, search) => EditableText(
        controller: search.controller,
        focusNode: search.focusNode,
        onEditingComplete: search.submit,
        style: const TextStyle(),
        cursorColor: const Color(0xFF000000),
        backgroundCursorColor: const Color(0xFF808080),
      ),
      rowBuilder: (context, country, states) => Row(
        spacing: 8,
        children: [
          RawCountryCode(country),
          Expanded(child: Text(country.name)),
          RawCallingCode(country),
        ],
      ),
    ),
  ),
  'RawCountryNamesDelegate': (context) => WidgetsApp(
    color: const Color(0xFF000000),
    localizationsDelegates: const [
      ...RawWidgetsLocalizations.delegates,
      RawCountryNamesDelegate(),
      RawCurrencyNamesDelegate(),
    ],
    supportedLocales: RawWidgetsLocalizations.supportedLocales,
    builder: (context, child) => const Placeholder(),
  ),
  'RawMoneyField': (context) => RawMoneyField(
    value: const RawMoney(8500, 'EUR'),
    currencies: const ['EUR'],
    onChanged: (money) {},
    fieldBuilder: (context, field) => EditableText(
      controller: field.controller,
      focusNode: field.focusNode,
      keyboardType: field.keyboardType,
      inputFormatters: field.inputFormatters,
      style: const TextStyle(),
      cursorColor: const Color(0xFF000000),
      backgroundCursorColor: const Color(0xFF808080),
    ),
  ),
  'RawMoneyFormField': (context) => RawMoneyFormField(
    min: const RawMoney(1000, 'EUR'),
    onSaved: (amount) {},
    builder: (context, form) => RawMoneyField(
      value: form.value,
      currencies: const ['EUR'],
      min: const RawMoney(1000, 'EUR'),
      onChanged: form.onChanged,
      controller: form.controller,
      focusNode: form.focusNode,
      fieldBuilder: (context, field) => RawInputDecorator(
        labelText: 'Hourly rate',
        errorText: form.errorText ?? field.errorText,
        builder: (context, parts) =>
            Column(children: [?parts.label, parts.control, ?parts.error]),
        child: EditableText(
          controller: field.controller,
          focusNode: field.focusNode,
          inputFormatters: field.inputFormatters,
          style: const TextStyle(),
          cursorColor: const Color(0xFF000000),
          backgroundCursorColor: const Color(0xFF808080),
        ),
      ),
    ),
  ),
  'RawNumberField': (context) => RawNumberField(
    value: 2,
    onChanged: (value) {},
    min: 0,
    fieldBuilder: (context, field) => EditableText(
      controller: field.controller,
      focusNode: field.focusNode,
      keyboardType: field.keyboardType,
      inputFormatters: field.inputFormatters,
      onEditingComplete: field.onEditingComplete,
      style: const TextStyle(),
      cursorColor: const Color(0xFF000000),
      backgroundCursorColor: const Color(0xFF808080),
    ),
    buttonBuilder: (context, button) => Text(button.isIncrement ? '+' : '−'),
  ),
  'RawRating': (context) => RawRating(
    value: 3,
    onChanged: (value) {},
    itemBuilder: (context, item) => Text(item.fill >= 1 ? '★' : '☆'),
  ),
  'RawScale': (context) =>
      const RawLinearScale(min: 0, max: 100, start: 0, end: 300).map(50),
  'RawLinearScale': (context) =>
      RawLinearScale.nice(min: 3, max: 97, start: 300, end: 0),
  'RawTimeScale': (context) => RawTimeScale(
    min: DateTime(2026),
    max: DateTime(2026, 12),
    start: 0,
    end: 300,
  ),
  'RawBandScale': (context) => const RawBandScale(
    count: 4,
    start: 0,
    end: 400,
    labels: ['Q1', 'Q2', 'Q3', 'Q4'],
  ).map(2),
  'RawScaleTick.labelStep': (context) {
    const scale = RawLinearScale(min: 0, max: 100, start: 0, end: 300);
    final details = (xTicks: scale.ticks(RawWidgetsLocalizations.of(context)));
    final widths = [for (final tick in details.xTicks) tick.label.length * 9.0];
    final step = RawScaleTick.labelStep([
      for (final (i, tick) in details.xTicks.indexed)
        (tick.position - widths[i] / 2, tick.position + widths[i] / 2),
    ], gap: 8);
    for (var i = 0; i < details.xTicks.length; i += step) {
      // Draw the label of tick i.
    }
    return null;
  },
  'RawChartValueFormat': (context) =>
      const RawChartValueFormat(suffix: ' h')
          .format(4, RawWidgetsLocalizations.of(context)),
  'RawScaleTick.widestLabel': (context) => RawChart(
    semanticLabel: 'Hours',
    series: const [
      RawChartSeries(label: 'Hours', points: [RawChartPoint(0, 4)]),
    ],
    builder: (context, details) => Text(
      '${RawScaleTick.widestLabel(details.yTicks, style: const TextStyle(fontSize: 12), textScaler: MediaQuery.textScalerOf(context))}',
    ),
  ),
  'RawComboboxField.isOpen': (context) {
    final field = RawComboboxField(
      controller: _own(TextEditingController()),
      focusNode: _own(FocusNode()),
      submit: () {},
      isOpen: true,
    );
    return Semantics(
      expanded: field.isOpen,
      child: EditableText(
        controller: field.controller,
        focusNode: field.focusNode,
        onEditingComplete: field.submit,
        style: const TextStyle(),
        cursorColor: const Color(0xFF000000),
        backgroundCursorColor: const Color(0xFF808080),
      ),
    );
  },
  'RawToasterKeepClear': (context) => const Column(
    children: [
      Expanded(child: Text('Messages')),
      RawToasterKeepClear(
        child: SafeArea(
          top: false,
          child: SizedBox(height: 56, child: Text('Composer')),
        ),
      ),
    ],
  ),
  'RawActionBar': (context) => const RawActionBar(
    children: [Text('Cancel'), Text('Discard'), Text('Save changes')],
  ),
  'RawChart': (context) => RawChart(
    semanticLabel: 'Revenue',
    series: const [
      RawChartSeries(
        label: 'Revenue',
        points: [RawChartPoint(0, 820), RawChartPoint(1, 1240)],
      ),
    ],
    builder: (context, chart) => CustomPaint(size: chart.size),
  ),
  'RawChartOverview': (context) {
    final range = _own(RawChartRangeController());
    const series = [
      RawChartSeries(
        label: 'Visits',
        points: [RawChartPoint(0, 820), RawChartPoint(1, 1240)],
      ),
    ];
    return RawChartOverview(
      range: range,
      series: series,
      semanticLabel: 'Visits, overview',
      builder: (context, overview) => CustomPaint(size: overview.chart.size),
      partBuilder: (context, part, states) => const SizedBox.expand(),
    );
  },
  'RawChartRange': (context) =>
      RawChartRange.time(DateTime(2026, 3), DateTime(2026, 4)),
  'RawChartRangeController': (context) {
    final range = RawChartRangeController(const RawChartRange.last(7));
    range.showAll();
    _own(range);
    return range;
  },
  'RawPieChart': (context) => RawPieChart(
    semanticLabel: 'Spending',
    slices: const [
      RawPieSlice(label: 'Rent', value: 1200),
      RawPieSlice(label: 'Food', value: 600),
    ],
    builder: (context, pie) => CustomPaint(size: pie.size),
  ),
  'RawChartBounds': (context) => RawChartBounds(
    plotHeight: 240,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: SizedBox(height: 240, child: revenuePlot)),
        const Text('Revenue'),
      ],
    ),
  ),
  'RawChartTable': (context) => RawChartTable(
    xHeader: 'Month',
    series: const [
      RawChartSeries(label: 'Revenue', points: [RawChartPoint(0, 820)]),
    ],
    cellBuilder: (context, cell) => Text(cell.text),
  ),
  'RawModalDialogRoute': (context) => RawModalDialogRoute<bool>(
    isAlert: true,
    builder: (context, details) => RawAlertDialog(
      title: 'Delete the draft?',
      content: const Text('It cannot be brought back.'),
      actions: [
        RawDialogAction(
          label: 'Cancel',
          onPressed: () => Navigator.of(context).pop(false),
        ),
        RawDialogAction(
          label: 'Delete',
          isDestructiveAction: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
      actionBuilder: (context, action, details) => Text(action.label),
    ),
  ),
  'RawModalRoute': (context) => RawModalRoute<void>(
    builder: (context, details) => Align(
      alignment: Alignment.bottomCenter,
      child: Semantics(header: true, child: const Text('Lemon tart')),
    ),
  ),
  'RawModalRoute.closeOnEscape': (context) => RawModalRoute<void>(
    closeOnEscape: false,
    builder: (context, details) => const Text('Unsaved changes'),
  ),
  'RawAboveKeyboard': (context) => const RawAboveKeyboard(
    child: SafeArea(child: Center(child: SizedBox())),
  ),
  'RawSteadyAlign': (context) => const RawAboveKeyboard(
    child: SafeArea(
      child: RawSteadyAlign(alignment: Alignment(0, -0.6), child: SizedBox()),
    ),
  ),
  'RawReadingOrderTraversalPolicy': (context) => FocusTraversalGroup(
    policy: RawReadingOrderTraversalPolicy(),
    child: const SizedBox(),
  ),
  'rawFocusInView': (context) => FocusTraversalGroup(
    policy: ReadingOrderTraversalPolicy(requestFocusCallback: rawFocusInView),
    child: const SizedBox(),
  ),
  'RawScrollingBody': (context) => RawScrollingBody(
    padding: const EdgeInsets.all(24),
    // A field with its label, growing with the text.
    minChildHeight: MediaQuery.textScalerOf(context).scale(20) + 52,
    top: const Text('Rename the note'),
    bottom: const Text('Save'),
    child: const SizedBox(height: 120),
  ),
  'RawAlertDialog': (context) => RawAlertDialog(
    title: 'Discard changes?',
    content: const Text('Your edits to this note will be lost.'),
    actions: [
      RawDialogAction(label: 'Keep editing', onPressed: () {}),
      RawDialogAction(
        label: 'Discard',
        isDestructiveAction: true,
        onPressed: () {},
      ),
    ],
    actionBuilder: (context, action, details) => Text(action.label),
    frameBuilder: (context, details, child) => DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFFFFFFFF)),
      child: child,
    ),
  ),
  'RawSheetRoute': (context) =>
      RawSheetRoute<void>(builder: (context) => const Text('Edit recording')),
  'RawBottomSheetRoute': (context) => RawBottomSheetRoute<void>(
    snapSizes: const [0.5, 1],
    builder: (context, details) => ListView(
      controller: details.scrollController,
      children: [for (var i = 0; i < 30; i++) Text('Row $i')],
    ),
  ),
  'RawBottomSheetPage': (context) => Navigator(
    pages: [
      const RawPage<void>(
        transitionsBuilder: FadeUpwardsPageTransitionsBuilder(),
        child: Text('Recipe'),
      ),
      RawBottomSheetPage<void>(
        builder: (context, details) => const Text('Share'),
      ),
    ],
    onDidRemovePage: (page) {},
  ),
  'RawBottomSheetDragHandle': (context) => RawBottomSheetDragHandle(
    builder: (context, states) => const SizedBox(width: 32, height: 4),
  ),
  'RawSwipeActionsController': (context) {
    final controller = _own(RawSwipeActionsController());
    return RawSwipeActions(
      controller: controller,
      endActions: [
        RawSwipeAction(label: 'Archive', onPressed: controller.close),
      ],
      actionBuilder: (context, action, details) => Text(action.label),
      child: const Text('Message'),
    );
  },
  'RawTabBar': (context) {
    const vsync = TestVSync();
    final controller = _own(RawTabController(length: 2, vsync: vsync));
    return Column(
      children: [
        RawTabBar(
          controller: controller,
          tabs: const [
            RawTab(label: 'Inbox'),
            RawTab(label: 'Sent'),
          ],
          tabBuilder: (context, tab, details) => Text(tab.label),
        ),
        Expanded(
          child: RawTabBarView(
            controller: controller,
            children: const [Text('Inbox'), Text('Sent')],
          ),
        ),
      ],
    );
  },
  'RawTabBar.scrollInsets': (context) {
    const tabs = [
      RawTab(label: 'Inbox'),
      RawTab(label: 'Supplier reconciliation history'),
    ];
    final controller = _own(
      RawTabController(length: tabs.length, vsync: const TestVSync()),
    );
    return RawTabBar(
      controller: controller,
      tabs: tabs,
      isScrollable: true,
      scrollInsets: const EdgeInsets.symmetric(horizontal: 24),
      tabBuilder: (context, tab, state) => Text(
        tab.label,
        textDirection: RawTabBar.labelDirectionOf(context, tab.label),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  },
  'RawTabStrip': (context) {
    const titles = {'1': 'Offer', '2': 'Invoice', '3': 'Plan'};
    final open = [...titles.keys];
    String? shown = '1';
    return StatefulBuilder(
      builder: (context, setState) {
        return RawTabStrip<String>(
          tabs: open,
          selected: shown,
          labelOf: (id) => titles[id]!,
          onChanged: (id) => setState(() => shown = id),
          onClose: (id, next) => setState(() {
            open.remove(id);
            shown = next;
          }),
          onReorder: (from, to) =>
              setState(() => open.insert(to, open.removeAt(from))),
          tabBuilder: (context, id, details) => Row(
            children: [
              Expanded(child: Text(titles[id]!)),
              details.buildClose((context, states, _) => const Text('×')),
            ],
          ),
        );
      },
    );
  },
  'RawCarouselController': (context) {
    final controller = _own(RawCarouselController());
    return Column(
      children: [
        Expanded(
          child: RawCarousel(
            controller: controller,
            itemCount: 3,
            itemBuilder: (context, index) =>
                Center(child: Text('Slide $index')),
          ),
        ),
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RawButton(
                onPressed: controller.page > 0 ? controller.previousPage : null,
                semanticLabel: 'Previous',
                builder: (context, states, _) => const Text('<'),
              ),
              for (var i = 0; i < 3; i++)
                RawButton(
                  onPressed: () => controller.animateToPage(i),
                  semanticLabel: 'Slide ${i + 1}',
                  builder: (context, states, _) =>
                      Text(i == controller.page ? '●' : '○'),
                ),
              RawButton(
                onPressed: controller.page < 2 ? controller.nextPage : null,
                semanticLabel: 'Next',
                builder: (context, states, _) => const Text('>'),
              ),
            ],
          ),
        ),
      ],
    );
  },
  'RawNavigationGroup': (context) => RawNavigationGroup(
    mode: RawNavigationMode.rail,
    selectedIndex: 0,
    count: 2,
    child: Column(
      children: [
        for (final (i, name) in ['Home', 'Search'].indexed)
          RawNavigationItem(
            index: i,
            child: RawButton(
              onPressed: () {},
              builder: (context, states, _) => Text(name),
            ),
          ),
      ],
    ),
  ),
  'RawNavigationSafeArea': (context) => const ColoredBox(
    color: Color(0xFFEEEEEE),
    child: RawNavigationSafeArea(
      child: SizedBox(width: 80, child: Text('Today')),
    ),
  ),
  'RawRovingFocusIntent': (context) {
    const vsync = TestVSync();
    final controller = _own(RawTabController(length: 2, vsync: vsync));
    return Actions(
      actions: {RawRovingFocusIntent: DoNothingAction(consumesKey: false)},
      child: RawTabBar(
        controller: controller,
        tabs: const [
          RawTab(label: 'Inbox'),
          RawTab(label: 'Sent'),
        ],
        tabBuilder: (context, tab, details) => Text(tab.label),
      ),
    );
  },
  'RawRovingFocusGroup': (context) {
    final focusNode = _own(FocusNode());
    return RawRovingFocusGroup(
      orientation: Axis.horizontal,
      child: Row(
        children: [
          RawRovingFocusItem(
            focusNode: focusNode,
            selected: true,
            onMovedTo: () {},
            child: RawButton(
              focusNode: focusNode,
              onPressed: () {},
              builder: (context, states, _) => const Text('Bold'),
            ),
          ),
        ],
      ),
    );
  },
  'RawRovingFocusItem': (context) {
    final focusNode = _own(FocusNode());
    return RawRovingFocusItem(
      focusNode: focusNode,
      onMovedTo: () {},
      child: RawButton(
        focusNode: focusNode,
        onPressed: () {},
        builder: (context, states, _) => const Text('Bold'),
      ),
    );
  },
  'RawTabGroup': (context) => RawTabGroup<String>(
    groupValue: 'overview',
    onChanged: (value) {},
    child: Row(
      children: [
        RawTabGroupTab(
          value: 'overview',
          builder: (context, states, _) => const Text('Overview'),
        ),
        const Text('·'),
        RawTabGroupTab(
          value: 'reviews',
          builder: (context, states, _) => const Text('Reviews'),
        ),
      ],
    ),
  ),
  'RawTabGroup.maybeOf': (context) =>
      RawTabGroup.maybeOf<String>(context)?.groupValue,
  'RawTabGroupTab': (context) => RawTabGroup<String>(
    groupValue: 'overview',
    child: RawTabGroupTab(
      value: 'overview',
      builder: (context, states, _) => const Text('Overview'),
    ),
  ),
  'RawWindowSizeClass': (context) => RawWindowSizeClass.fromWidth(900),
  'RawNavigationMode.fromWidth': (context) =>
      RawNavigationMode.fromWidth(900, sidebar: 840),
  'RawAdaptiveShell.modeForWidth': (context) => RawAdaptiveShell(
    modeForWidth: (width) =>
        width < 600 ? RawNavigationMode.bar : RawNavigationMode.top,
    destinations: const [
      RawNavigationDestination(label: 'Home', icon: Text('⌂')),
      RawNavigationDestination(label: 'Mail', icon: Text('✉')),
    ],
    selectedIndex: 0,
    onDestinationSelected: (index) {},
    destinationBuilder: (context, destination, details) =>
        Text(destination.label),
    navigationBuilder: (context, details) =>
        Row(children: details.destinations),
    body: const Text('Home'),
  ),
  'RawAdaptiveShell': (context) => RawAdaptiveShell(
    destinations: const [
      RawNavigationDestination(label: 'Home', icon: Text('⌂')),
      RawNavigationDestination(label: 'Mail', icon: Text('✉')),
    ],
    selectedIndex: 0,
    onDestinationSelected: (index) {},
    destinationBuilder: (context, destination, details) =>
        Text(destination.label),
    navigationBuilder: (context, details) =>
        Row(children: details.destinations),
    body: const Text('Home'),
  ),
  'RawAdaptiveShell.branches': (context) => RawAdaptiveShell.branches(
    destinations: const [
      RawNavigationDestination(label: 'Home', icon: Text('⌂')),
      RawNavigationDestination(label: 'Mail', icon: Text('✉')),
    ],
    selectedIndex: 0,
    onDestinationSelected: (index) {},
    destinationBuilder: (context, destination, details) =>
        Text(destination.label),
    navigationBuilder: (context, details) =>
        Row(children: details.destinations),
    branches: [
      (context) => const Text('Home'),
      (context) => const Text('Mail'),
    ],
  ),
  'RawBranchTransitionBuilder': (context) => RawAdaptiveShell.branches(
    destinations: const [
      RawNavigationDestination(label: 'Home', icon: Text('⌂')),
      RawNavigationDestination(label: 'Mail', icon: Text('✉')),
    ],
    selectedIndex: 0,
    onDestinationSelected: (index) {},
    destinationBuilder: (context, destination, details) =>
        Text(destination.label),
    navigationBuilder: (context, details) =>
        Row(children: details.destinations),
    transitionBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
          opacity: animation,
          child: FadeTransition(
            opacity: ReverseAnimation(secondaryAnimation),
            child: child,
          ),
        ),
    branches: [
      (context) => const Text('Home'),
      (context) => const Text('Mail'),
    ],
  ),
  'RawListDetail': (context) => RawListDetail<String>(
    selectedItem: null,
    onSelectedItemChanged: (item) {},
    listBuilder: (context) => const Text('Inbox'),
    detailBuilder: (context, item) => Text(item),
    detailRouteBuilder: (builder) => PageRouteBuilder<void>(
      pageBuilder: (context, _, _) => builder(context),
    ),
  ),
  'RawWholeLetters': (context) => const RawWholeLetters(
    child: Text(
      'Paying by the end of July',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 14, height: 1),
    ),
  ),
  'RawBesideOrUnder': (context) => const RawBesideOrUnder(
    spacing: 12,
    underSpacing: 2,
    end: Text('alexandra.montgomery@northwind-traders.com'),
    child: Text('Email'),
  ),
  'RawListRow': (context) => RawListRow(
    control: RawButton(
      semanticLabel: 'Actions',
      onPressed: () {},
      builder: (context, states, _) => const SizedBox.square(dimension: 40),
    ),
    builder: (context, room) => RawButton(
      onPressed: () {},
      builder: (context, states, _) => ColoredBox(
        color: states.contains(WidgetState.hovered)
            ? const Color(0x14000000)
            : const Color(0x00000000),
        child: Row(
          children: [
            const Expanded(child: Text('Report.pdf')),
            room,
          ],
        ),
      ),
    ),
  ),
  'RawNamedPalette': (context) => const RawNamedPalette(
    id: 'harbour',
    label: 'Harbour',
    swatches: [Color(0xFF1F5F8B), Color(0xFFF4F1EA)],
    darkSwatches: [Color(0xFF7FB3D9), Color(0xFF14171A)],
  ),
  'RawPalette': (context) {
    const brand = Color(0xFF1F3A68);
    const page = Color(0xFF121212);
    const panel = Color(0xFF1E1E1E);
    final words = RawPalette.readableTone(brand, on: [page, panel], ratio: 3);
    final button = RawPalette.accentFill(
      brand,
      brightness: Brightness.dark,
      ratio: 3,
    );
    final foreground = RawPalette.mostReadable(
      [page, const Color(0xFF111111)],
      on: [brand],
    );
    return ColoredBox(
      color: button.fill,
      child: Text(
        'Go',
        style: TextStyle(color: words, backgroundColor: foreground),
      ),
    );
  },
  'RawPalette.seriesColor': (context) {
    const accent = Color(0xFF1F3A68);
    const blue = Color(0xFF2563EB);
    const green = Color(0xFF16803C);
    const page = Color(0xFFFFFFFF);
    final second = RawPalette.seriesColor(
      [accent, blue, green],
      1,
      on: [page],
      ratio: 3,
    );
    return ColoredBox(color: second);
  },
  'RawPalette.lerpForeground': (context) {
    const card = Color(0xFFFFFFFF), text = Color(0xFF16181D);
    const brand = Color(0xFF1F3A68), onBrand = Color(0xFFFFFFFF);
    const t = 0.4;
    final fill = Color.lerp(card, brand, t)!;
    final label = RawPalette.lerpForeground(
      text,
      onBrand,
      t,
      onA: card,
      onB: brand,
    );
    return ColoredBox(
      color: fill,
      child: Text('Save', style: TextStyle(color: label)),
    );
  },
  'RawGradient': (context) => CustomPaint(
    painter: _Paints((canvas, size) {
      final box = Offset.zero & size;
      canvas.drawRect(
        box,
        Paint()
          ..shader = RawGradient.linear(box.topCenter, box.bottomCenter, const [
            Color(0xFFF7F2E8),
            Color(0xFFE2D8C4),
          ]),
      );
    }),
    size: const Size(80, 40),
  ),
  'RawLinearGradient': (context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: RawLinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF7F2E8), Color(0xFFE2D8C4)],
      ),
    ),
    child: SizedBox(width: 120, height: 48),
  ),
  'RawRadialGradient': (context) => const DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RawRadialGradient(
        center: Alignment(-0.3, -0.4),
        colors: [Color(0xFFFFB4A8), Color(0xFFFF4A33)],
      ),
    ),
    child: SizedBox.square(dimension: 16),
  ),
  'RawSweepGradient': (context) => const DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RawSweepGradient(
        colors: [Color(0xFFE8ECF0), Color(0xFF8A94A0), Color(0xFFE8ECF0)],
      ),
    ),
    child: SizedBox.square(dimension: 40),
  ),
  'RawGradientHost': (context) => const RawGradientHost(child: Text('Today')),
  'paintSoftShadow': (context) => CustomPaint(
    painter: _Paints((canvas, size) {
      paintSoftShadow(
        canvas,
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
        color: const Color(0x33000000),
        sigma: 3,
        offset: const Offset(0, 2),
      );
    }),
    size: const Size(80, 40),
  ),
  'paintBoxShadow': (context) => CustomPaint(
    painter: _Paints((canvas, size) {
      final box = RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(8),
      );
      const shadow = BoxShadow(
        color: Color(0x33000000),
        blurRadius: 8,
        spreadRadius: 1,
        offset: Offset(0, 2),
      );
      paintBoxShadow(
        canvas,
        RawCornerBorder.outsetRRect(box, shadow.spreadRadius),
        shadow,
      );
    }),
    size: const Size(80, 40),
  ),
  'paintInnerShadow': (context) => CustomPaint(
    painter: _Paints((canvas, size) {
      final well = RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(8),
      );
      canvas
        ..save()
        ..clipRRect(well);
      paintInnerShadow(
        canvas,
        well,
        color: const Color(0x66000000),
        sigma: 2,
        offset: const Offset(0, 1),
      );
      canvas.restore();
    }),
    size: const Size(80, 40),
  ),
  'paintSoftBorder': (context) => CustomPaint(
    painter: _Paints((canvas, size) {
      paintSoftBorder(
        canvas,
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
        color: const Color(0x6637B6FF),
        width: 2,
        sigma: 3,
      );
    }),
    size: const Size(80, 40),
  ),
  'RawBoxDecoration': (context) => const DecoratedBox(
    decoration: RawBoxDecoration(
      color: Color(0xFFFFB454),
      borderRadius: BorderRadius.all(Radius.circular(2)),
      boxShadow: [BoxShadow(color: Color(0x8CFFB454), blurRadius: 6)],
    ),
    child: SizedBox(width: 4, height: 120),
  ),
  'RawShapeDecoration': (context) => const DecoratedBox(
    decoration: RawShapeDecoration(
      color: Color(0xFF1B2230),
      shape: BeveledRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      shadows: [BoxShadow(color: Color(0x8CFFB454), blurRadius: 18)],
    ),
    child: SizedBox(width: 240, height: 120),
  ),
  'RawCornerBorder.maybeRRect': (context) {
    RawCornerBorder.maybeRRect(
      const StadiumBorder(),
      const Rect.fromLTWH(0, 0, 120, 40),
    );
    return null;
  },
  'RawPalette.readableTone': (context) {
    // A navy accent for words on a dark page and its raised panel.
    final accent = RawPalette.readableTone(
      const Color(0xFF1F3A68),
      on: const [Color(0xFF121212), Color(0xFF1E1E1E)],
      ratio: 3,
    );
    return ColoredBox(color: accent);
  },
  'RawPalette.accentFill': (context) {
    final stop = RawPalette.accentFill(
      const Color(0xFFC9A227),
      brightness: Brightness.light,
      rule: RawAccentRule.named,
      ratio: 3,
    );
    // stop.fill is the gold itself and stop.foreground near black.
    return ColoredBox(
      color: stop.fill,
      child: Text('Stop', style: TextStyle(color: stop.foreground)),
    );
  },
  'RawNeutralTones': (context) {
    final cream = RawNeutralTones.of(const Color(0xFFFFF4EC));
    final darkPage = cream.tone(6);
    final darkPanel = cream.tone(12);
    return ColoredBox(
      color: darkPage,
      child: ColoredBox(color: darkPanel),
    );
  },
  'RawFocusShown': (context) => const LookPressable(child: Text('Row')),
  'RawHct': (context) {
    final brand = RawHct.fromColor(const Color(0xFF2E7D32));
    final edge = brand.withTone(brand.tone - 12).toColor();
    return ColoredBox(color: edge);
  },
  'RawCornerBorder': (context) => const DecoratedBox(
    decoration: ShapeDecoration(
      color: Color(0xFFE8E8EE),
      shape: RawCornerBorder(
        style: RawCornerStyle.bevel,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    child: SizedBox(width: 120, height: 48),
  ),
  'RawCornerBorder.inset': (context) =>
      const RawCornerBorder(full: true).inset(const EdgeInsets.all(3)),
  'RawCornerScale': (context) => const RawCornerScale(
    small: 6,
    medium: 10,
    large: 20,
  ).border(RawCorner.medium, side: const BorderSide(color: Color(0xFF8A8F99))),
  'RawShapeScheme': (context) => RawShapeScheme.lerp(
    const RawShapeScheme(stroke: 2),
    const RawShapeScheme(
      corners: RawCornerScale(style: RawCornerStyle.bevel),
      stroke: 3,
    ),
    0.5,
  ),
  'RawBand': (context) => const RawBand(10, 20).clamp(40),
  'RawShapeRanges': (context) =>
      const RawShapeRanges(
        medium: RawBand(10, 20),
        stroke: RawBand(1, 3),
      ).describe(
        const RawShapeScheme(corners: RawCornerScale(medium: 40), stroke: 2),
      ),
  'RawCornerBorder.maybeFrom': (context) => RawCornerBorder.maybeFrom(
    const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  )?.inset(const EdgeInsets.all(3)),
  'RawCorners.vertical': (context) => const RawCorners.vertical(
    top: RawCorner.extraLarge,
    bottom: RawCorner.none,
  ),
  'RawCorners.horizontal': (context) =>
      const RawCorners.horizontal(start: RawCorner.full, end: RawCorner.none),
  'rawCloseRoute': (context) => RawButton(
    onPressed: () => rawCloseRoute(context),
    builder: (context, states, _) => const Text('Close'),
  ),
  'rawShadowExtent': (context) => rawShadowExtent(const [
    BoxShadow(color: Color(0x33000000), offset: Offset(0, 4), blurRadius: 8),
  ]),
  'RawStyle.from': (context) => RawStyle.from(
    backgroundColor: const Color(0xFF2563EB),
    foregroundColor: const Color(0xFFFFFFFF),
    borderRadius: const BorderRadius.all(Radius.circular(10)),
  ),
  'RawStateTones': (context) => const RawStateTones.tone(
    hovered: 3,
    pressed: 6,
  ).fill(const Color(0xFF2563EB), {WidgetState.pressed}),
  'RawPalette.mostReadable': (context) => RawPalette.mostReadable(
    const [Color(0xFFFFFFFF), Color(0xFF111111)],
    on: const [Color(0xFF2563EB)],
  ),
  'RawGlyph': (context) => const RawGlyph('appliance.lamp'),
  'RawGlyphs': (context) =>
      RawGlyphs({RawGlyph.close: (context) => const Text('×')})
          .merge(RawGlyphs.text(const {RawGlyph.check: '✓'})),
  'RawGlyphs.icons': (context) => const RawGlyphs.icons({
    RawGlyph.close: IconData(0xe16a, fontFamily: 'MaterialIcons'),
  }),
  'RawCorners': (context) =>
      const RawCorners(topEnd: RawCorner.none, bottomStart: RawCorner.none),
  'RawCorners.only': (context) =>
      const RawCorners.only(topStart: RawCorner.large),
  'RawCornerScale.borderOf': (context) =>
      const RawCornerScale(style: RawCornerStyle.bevel).borderOf(
        const RawCorners.all(RawCorner.medium).over(
          const RawCorners(topEnd: RawCorner.none, bottomStart: RawCorner.none),
        ),
      ),
  'RawCornerStyles': (context) => const RawCornerStyles(
    topStart: RawCornerStyle.bevel,
    bottomEnd: RawCornerStyle.notch,
  ),
  'RawDashedBorder': (context) => const DecoratedBox(
    decoration: ShapeDecoration(
      shape: RawDashedBorder(
        border: RoundedRectangleBorder(
          side: BorderSide(color: Color(0xFF5B6270)),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        dashes: [6, 3],
      ),
    ),
    child: SizedBox(width: 120, height: 48),
  ),
  'RawGlyphs.text': (context) => RawGlyphs.text(const {
    RawGlyph.close: 'x',
    RawGlyph.chevronEnd: '>',
  }, style: const TextStyle(fontFamily: 'monospace')),
  'RawLitEdge': (context) => const RawLitEdge(
    highlight: Color(0x99FFFFFF),
    shade: Color(0x33000000),
    width: 2,
  ),
  'RawPattern': (context) => const RawPattern(
    kind: RawPatternKind.lines,
    color: Color(0xFF111111),
    weight: 2,
  ),
  'RawPatternDecoration': (context) => const DecoratedBox(
    decoration: RawPatternDecoration(
      pattern: RawPattern(
        kind: RawPatternKind.dots,
        color: Color(0xFF222222),
        pitch: 5,
        weight: 2,
      ),
      color: Color(0xFFFFE066),
    ),
    child: SizedBox(width: 120, height: 48),
  ),
  'clipOut': (context) => CustomPaint(
    painter: _Paints((canvas, size) {
      final line = Path()
        ..moveTo(0, size.height)
        ..lineTo(size.width, 0);
      final stroke = Paint()..style = PaintingStyle.stroke;
      final point = size.center(Offset.zero);
      final dot = Paint();
      canvas.save();
      clipOut(canvas, Offset.zero & size, [
        Path()..addOval(Rect.fromCircle(center: point, radius: 6)),
      ]);
      canvas
        ..drawPath(line, stroke)
        ..restore()
        ..drawCircle(point, 4, dot);
    }),
    size: const Size(80, 40),
  ),
  'RawLoop': (context) => const _Spinner(),
  // Standing still, so that the page settles.
  'RawLoopBuilder': (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: Builder(
      builder: (context) => RawLoopBuilder(
        time: const Duration(seconds: 1),
        running: !rawReduceMotionOf(context),
        builder: (context, turn, child) =>
            Transform.rotate(angle: turn * 2 * math.pi, child: child),
        child: const Text('*'),
      ),
    ),
  ),
  'RawMarks': (context) => CustomPaint(
    painter: _Paints((canvas, size) {
      final marks = RawMarks();
      for (var y = 3.0; y < size.height; y += 6) {
        for (var x = 3.0; x < size.width; x += 6) {
          marks.addDot(Offset(x, y), 1.2);
        }
      }
      marks
        ..addLine(Offset.zero, Offset(size.width, size.height), 2)
        ..paint(canvas, const Color(0xFF222222));
    }),
    size: const Size(80, 40),
  ),
  'paintShape': (context) => CustomPaint(
    painter: _Paints((canvas, size) {
      paintShape(
        canvas,
        const ContinuousRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
        Offset.zero & size,
        Paint()..color = const Color(0xFFF4EFE6),
      );
    }),
    size: const Size(80, 40),
  ),
  'tileShader': (context) => CustomPaint(
    painter: _Paints((canvas, size) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..colorFilter = const ColorFilter.mode(
            Color(0xFF8A6A3B),
            BlendMode.srcIn,
          )
          ..shader = tileShader(
            'dots',
            size: const Size.square(6),
            draw: (canvas) => canvas.drawCircle(
              const Offset(3, 3),
              1.2,
              Paint()..color = const Color(0xFFFFFFFF),
            ),
          ),
      );
    }),
    size: const Size(80, 40),
  ),
};

/// A look's own pressable on a bare [FocusableActionDetector], as
/// RawFocusShown's example builds it.
class LookPressable extends StatefulWidget {
  const LookPressable({super.key, required this.child});

  final Widget child;

  @override
  State<LookPressable> createState() => _LookPressableState();
}

class _LookPressableState extends State<LookPressable> {
  bool _ring = false;

  late final RawFocusShown _focus;

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((shown) => setState(() => _ring = shown));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FocusableActionDetector(
    onFocusChange: _focus.onFocusChange,
    child: DecoratedBox(
      decoration: BoxDecoration(border: _ring ? Border.all(width: 2) : null),
      child: widget.child,
    ),
  );
}

/// A look's radio, as RawRadioGroupTraversal's example names it: a
/// [RawRadioButton] on the group's registry.
class LookRadio<T> extends StatelessWidget {
  const LookRadio({super.key, required this.value});

  final T value;

  @override
  Widget build(BuildContext context) => RawRadioButton<T>(
    value: value,
    groupRegistry: RadioGroup.maybeOf<T>(context),
    builder: (context, radio, states) => Text('$value'),
  );
}

/// [RawCapCenter.capHeightFactorOf]'s example: a test of a look that bundles
/// the font (cap_height_factor_test.dart reads a font file the same way).
Future<void> _capHeightFactorOf() async {
  final font = await rootBundle.load('assets/fonts/Mine-Regular.ttf');
  expect(RawCapCenter.capHeightFactorOf(font), closeTo(0.711, 0.0005));
}

/// [RawMotion]'s example: a look's motion tokens.
Widget get revenuePlot => const Placeholder();
const press = RawMotion.spring(dampingRatio: 0.8, stiffness: 1400);
const fade = RawMotion.timed(duration: Duration(milliseconds: 150));
final fromFlutter = RawMotion.fromAnimationStyle(AnimationStyle.noAnimation);

/// [RawPlayback]'s example: a song that plays.
const playback = RawPlayback(
  position: Duration(seconds: 12),
  duration: Duration(minutes: 4),
  loaded: Duration(seconds: 40),
  isPlaying: true,
);

/// [RawStyleSlot]'s example: a look's own slot, set and read back.
const relief = RawStyleSlot<double>('demo.relief');
const raised = RawStyle(slots: {relief: WidgetStatePropertyAll(2.0)});
final depth = const RawStyleOf([raised], {}).slot(relief);

/// [RawRebuildWhenSystemFontsChangeMixin]'s example: a theme whose parts
/// measure their words again when a font arrives.
class BrandTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const BrandTheme({super.key, required this.label, required super.child});

  final TextStyle label;

  static BrandTheme of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BrandTheme>()!;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      BrandTheme(label: label, child: child);

  @override
  bool updateShouldNotify(BrandTheme oldWidget) => label != oldWidget.label;
}

/// [RawThemeExtension]'s example: a look's own token on its theme, held and
/// read back.
class BrandGlow extends RawThemeExtension<BrandGlow> {
  const BrandGlow({required this.glow});

  final Color glow;

  @override
  BrandGlow copyWith({Color? glow}) => BrandGlow(glow: glow ?? this.glow);

  @override
  BrandGlow lerp(BrandGlow? other, double t) =>
      other == null ? this : BrandGlow(glow: Color.lerp(glow, other.glow, t)!);
}

final extensions = RawThemeExtensions(const [
  BrandGlow(glow: Color(0xFF00E5FF)),
]);
final glow = extensions.get<BrandGlow>()?.glow;

/// [DefaultRawWidgetsLocalizations]'s example: an app with one text of its own.
class TaskFilterWords extends RawFilterWords {
  TaskFilterWords.of(super.context) : super.of();

  @override
  String get addFilterLabel => 'Narrow down';
}

class AppTexts extends DefaultRawWidgetsLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get searchFieldLabel => 'Find';
}

/// [RawImageCrop.toImage]'s example: a photo to upload.
Future<ByteData?> _cutToPng(RawImageCrop crop, ImageProvider photo) async {
  final cut = await crop.toImage(photo, width: 512);
  final png = await cut.toByteData(format: ui.ImageByteFormat.png);
  cut.dispose();
  return png;
}

/// [RawTypeface.fromAsset]'s example: an app that bundles its own face.
Future<RawTypeface> _fromAsset() async {
  final face = await RawTypeface.fromAsset(
    'assets/fonts/Mine-Regular.ttf',
    family: 'Mine',
  );
  return face;
}

/// [rawLoadFonts]'s example: a design system's one call for its fonts.
Future<void> acmeLoadFonts() => rawLoadFonts(const {
  'packages/acme_ui/Acme Sans': [
    'packages/acme_ui/assets/fonts/AcmeSans-Regular.ttf',
    'packages/acme_ui/assets/fonts/AcmeSans-Bold.ttf',
  ],
});

void main() {
  test("the font loader's example compiles", () {
    expect(acmeLoadFonts, isNotNull);
  });

  test("the face reader's example compiles", () {
    expect(_fromAsset, isNotNull);
  });

  test("the font reader's example compiles", () {
    expect(_capHeightFactorOf, isNotNull);
  });

  test("the cut image's example compiles", () {
    expect(_cutToPng, isNotNull);
  });

  tearDown(() {
    for (final dispose in _disposers) {
      dispose();
    }
    _disposers.clear();
  });

  testDocExamples(
    self: 'test/doc_examples_test.dart',
    examples: _examples,
    wrap: harness,
  );
}

/// The format of [RawFieldFormat]'s example.
class IbanFormat extends RawFieldFormat<String> {
  const IbanFormat();

  @override
  bool keeps(String character) => RegExp('[A-Za-z0-9]').hasMatch(character);

  @override
  String? asTyped(String kept) => kept.length > 34
      ? null
      : kept.toUpperCase().replaceAllMapped(
          RegExp('.{4}(?=.)'),
          (four) => '${four[0]} ',
        );

  @override
  String? read(String kept) => kept.length < 15 ? null : kept.toUpperCase();

  @override
  String write(String value) => value;
}

/// A look's tooltip, for the examples: [RawTooltip] saying [message].
class LookTooltip extends StatelessWidget {
  const LookTooltip({super.key, required this.message, required this.child});

  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    child: RawTooltip(
      semanticsTooltip: message,
      tooltipBuilder: (context, animation) => Text(message),
      child: child,
    ),
  );
}

/// The example of [RawLoop], and what shows it, standing still so that the page settles.
class SpinnerPainter extends CustomPainter {
  SpinnerPainter(this.loop) : super(repaint: loop);

  final RawLoop loop;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawArc(
    Offset.zero & size,
    loop.value * 2 * math.pi,
    math.pi / 2,
    false,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2,
  );

  @override
  bool shouldRepaint(SpinnerPainter old) => old.loop != loop;
}

class _Spinner extends StatefulWidget {
  const _Spinner();

  @override
  State<_Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<_Spinner>
    with SingleTickerProviderStateMixin {
  late final RawLoop _loop = RawLoop(
    vsync: this,
    time: const Duration(seconds: 1),
  );

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: SpinnerPainter(_loop), size: const Size.square(20));
}

/// A painter that draws an example.
class _Paints extends CustomPainter {
  const _Paints(this.draw);

  final void Function(Canvas canvas, Size size) draw;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas, size);

  @override
  bool shouldRepaint(_Paints old) => old.draw != draw;
}

class PlannerMenuRoute<T> extends PopupRoute<T> with RawMenuRoute<T> {
  PlannerMenuRoute(this.menu);

  final Widget menu;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => 'Close the menu';

  @override
  Duration get transitionDuration => const Duration(milliseconds: 120);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Center(child: menu);
}

class NotesPageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  NotesPageRoute({required this.builder});

  final WidgetBuilder builder;

  @override
  Duration get motionDuration => const Duration(milliseconds: 320);

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Widget buildPage(BuildContext context, _, _) => builder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    _,
    Widget child,
  ) => rawReduceMotionOf(context)
      ? FadeTransition(opacity: animation, child: child)
      : ScaleTransition(scale: animation, child: child);
}
