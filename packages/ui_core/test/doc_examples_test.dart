// Every doc example in lib, compiled and run. Each `/// Example:` (a fenced
// dart block in the package) is written out below as the body of an entry,
// so an example that stops compiling fails analysis; the first test fails
// when lib has an example this file lacks; the rest build each widget
// example (and push each route, run each call) in a bare app.
//
// An example may name `controller` or `focusNode`: the caller's own, which
// its entry makes first, as the docs say the caller does.
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart' show LogicalKeyboardKey, rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';
import 'doc_examples.dart';

/// What the caller made for an example, disposed once its tree is gone.
final List<VoidCallback> _disposers = [];

T _own<T extends ChangeNotifier>(T value) {
  _disposers.add(value.dispose);
  return value;
}

final Map<String, DocExample> _examples = {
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
      const DefaultRawWidgetsLocalizations().carouselSlideLabel(0, 3),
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
        lastDate: DateTime(2027),
      ),
    );
    return RawCalendarDatePicker(
      controller: controller,
      dayBuilder: (context, day, states) => Text(day.label),
    );
  },
  'RawCalendarController': (context) => _own(
    RawCalendarController(firstDate: DateTime(2026), lastDate: DateTime(2027)),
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
  'RawInputDecorator': (context) => RawInputDecorator(
    labelText: 'Email',
    builder: (context, parts) =>
        Column(children: [?parts.label, parts.control]),
    child: const Text('field'),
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
        const ColoredBox(color: Color(0xFFDDDDDD)),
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
  'RawTooltipFocusTrigger': (context) => RawTooltip(
    semanticsTooltip: 'Save the report',
    tooltipBuilder: (context, animation) => const Text('Save the report'),
    child: const RawTooltipFocusTrigger(child: Focus(child: Text('Save'))),
  ),
  'RawTooltipPlacement': (context) => RawTooltipPlacement(
    builder: (context, positionDelegate) => RawTooltip(
      semanticsTooltip: 'Save the report',
      positionDelegate: positionDelegate,
      tooltipBuilder: (context, animation) =>
          Text('Save the report, ${RawTooltipPlacement.sideOf(context)}'),
      child: const Text('Save'),
    ),
  ),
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
  'RawRadioGroupTraversal, a look\'s radio': (context) {
    final focusNode = _own(FocusNode());
    Widget radioBox(Set<WidgetState> states, bool chosen) =>
        Text(chosen ? 'Day, chosen' : 'Day');
    return RadioGroup<String>(
      groupValue: 'Day',
      onChanged: (value) {},
      child: RawRadioGroupTraversal<String>(
        // Inside the group, where RadioGroup.maybeOf finds it.
        child: Builder(
          builder: (context) => MergeSemantics(
            child: RawRadio<String>(
              value: 'Day',
              mouseCursor: WidgetStateMouseCursor.clickable,
              toggleable: false,
              focusNode: focusNode, // the caller's, else one its State owns
              autofocus: false,
              groupRegistry: RadioGroup.maybeOf<String>(context),
              enabled: true,
              builder: (context, radio) => Semantics(
                label: 'Day',
                child: ExcludeSemantics(
                  child: radioBox({
                    ...radio.states,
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
  'RawTypefaceScope': (context) => const RawTypefaceScope(
    typefaces: [RawTypeface(family: 'Mine', capHeight: 0.7)],
    child: Text('Save', style: TextStyle(fontFamily: 'Mine')),
  ),
  'RawTypefaceScope.merge': (context) => RawTypefaceScope.merge(
    typefaces: const [RawTypeface(family: 'Mine', capHeight: 0.7)],
    child: const Text('Save'),
  ),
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
  'RawStatusBarScrollToTop': (context) => RawStatusBarScrollToTop(
    child: ListView.builder(
      primary: true,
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
    lastDate: DateTime(2027),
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
      child: Semantics(
        namesRoute: true,
        header: true,
        child: const Text('Lemon tart'),
      ),
    ),
  ),
  'RawModalRoute.closeOnEscape': (context) => RawModalRoute<void>(
    closeOnEscape: false,
    builder: (context, details) => const Text('Unsaved changes'),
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
  'RawPalette.readableTone': (context) {
    // A navy accent for words on a night page and its raised panel.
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
    final nightPage = cream.tone(6);
    final nightPanel = cream.tone(12);
    return ColoredBox(
      color: nightPage,
      child: ColoredBox(color: nightPanel),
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

/// A look's radio, as RawRadioGroupTraversal's example names it: a [RawRadio]
/// on the group's registry, its face drawn in its builder.
class LookRadio<T> extends StatefulWidget {
  const LookRadio({super.key, required this.value});

  final T value;

  @override
  State<LookRadio<T>> createState() => _LookRadioState<T>();
}

class _LookRadioState<T> extends State<LookRadio<T>> {
  final _node = FocusNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawRadio<T>(
    value: widget.value,
    mouseCursor: WidgetStateMouseCursor.clickable,
    toggleable: false,
    focusNode: _node,
    autofocus: false,
    groupRegistry: RadioGroup.maybeOf<T>(context),
    enabled: true,
    builder: (context, state) => Text('${widget.value}'),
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
