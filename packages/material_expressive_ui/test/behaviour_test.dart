// The behaviour law over Expressive. Every part that takes a callback is enumerated from the
// source, so a new one fails here until it is named in the table. Each one: Tab reaches it and its focus layer shows
// (Compose draws focus as a state layer; a menu's row shows the keys' place by the focus indicator alone, so it never
// reads as the pointer's fill: one lit row), Enter and Space press it, with no callback it takes no focus and
// its face is told it is disabled, a hover reaches its face's states, and under Reduce Motion a press settles and
// nothing loops. Each part lays out with no exception at 390, 768, 1024 and 1440, at text scale 2.0 and right to left
// (the pattern pages: behaviour_pages_test.dart).
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:material_expressive_ui/src/material_expressive/internal/flutter/ink.dart'
    show InkResponse;
import 'package:material_expressive_ui/src/material_expressive/parts/owned.dart';
import 'package:material_expressive_ui/src/material_expressive/parts/state_container.dart'
    show ExpressiveBareField;
import 'package:material_expressive_ui/src/material_expressive/internal/value_field.dart'
    show ExpressiveFieldOpener;
import 'package:material_expressive_ui/src/material_expressive/internal/tokens/behavior.g.dart';
import 'package:material_expressive_ui/src/material_expressive/internal/tokens/list_tokens.g.dart';

import 'support/tiers.dart';
import 'support/plain_page.dart';

/// One interactive part: [build] wires its main callback to `hit`, or none when `hit` is null.
class _Part {
  const _Part(
    this.build, {
    this.keys = true,
    this.focus = true,
    this.pressable = true,
    this.disables = true,
    this.ringOnly = false,
    this.crushes,
  });
  final Widget Function(VoidCallback? hit) build;

  /// Why a word of it stands crushed at 2.0 text on a phone, where Compose's own layout crushes it the same way.
  final String? crushes;

  /// Enter and Space on its first focus stop call its main callback.
  final bool keys;

  /// Tab stops on it. False for a part that takes no focus by design (an overlay's anchor, a transition).
  final bool focus;

  /// It stands on Expressive's pressable (Compose's indication on an [InkResponse]), so its face is handed the states.
  final bool pressable;

  /// With no callback it takes no focus (a text field still takes text, a picker still pages).
  final bool disables;

  /// Its focus shows as the focus indicator alone, no state layer under it: a menu's row, whose keys' place must
  /// never read as the pointer's fill (as Material's web menu item draws it).
  final bool ringOnly;
}

ValueChanged<T>? _on<T>(VoidCallback? hit) => hit == null ? null : (_) => hit();

/// A part that only lays out here: it is an overlay, a layer or a transition, and its controls are other parts.
const _layoutOnly = (
  focus: false,
  keys: false,
  pressable: false,
  disables: false,
);

final _followed = ScrollController();

final _parts = <String, _Part>{
  'ExpressivePressable': _Part(
    (hit) => Builder(
      builder: (context) {
        final t = context.expressiveTheme;
        return ExpressivePressable(
          shapes: ExpressivePressShapes.all(
            t.shapes.of(ExpressiveListTokens.itemContainerShape),
          ),
          motion: ExpressiveListItemBehavior.shapeMotion,
          color: t.colors.surfaceContainer,
          contentColor: t.colors.onSurface,
          semanticLabel: 'A tile',
          onPressed: hit,
          child: const Padding(
            padding: EdgeInsets.all(ExpressiveSpacing.s16),
            child: Text('A tile'),
          ),
        );
      },
    ),
  ),
  'ExpressiveButton': _Part(
    (hit) => ExpressiveFilledButton(onPressed: hit, child: const Text('Book')),
  ),
  'ExpressiveToggleButton': _Part(
    (hit) => ExpressiveToggleButton(
      value: false,
      onChanged: _on(hit),
      label: const Text('Mute'),
    ),
  ),
  // With no segment chosen, Tab enters on the first, so its press is a
  // change. Choosing the chosen segment again reports nothing.
  'ExpressiveSegmentedButton': _Part(
    (hit) => ExpressiveSegmentedButton<String>(
      segments: const [
        ExpressiveButtonSegment('day', Text('Day')),
        ExpressiveButtonSegment('week', Text('Week')),
      ],
      value: null,
      onChanged: _on(hit),
    ),
  ),
  'ExpressiveMultiChoiceSegmentedButton': _Part(
    (hit) => ExpressiveMultiChoiceSegmentedButton<String>(
      segments: const [
        ExpressiveButtonSegment('wifi', Text('Wi-Fi')),
        ExpressiveButtonSegment('pool', Text('Pool')),
      ],
      value: const {'pool'},
      onChanged: _on(hit),
    ),
  ),
  'ExpressiveLink': _Part(
    (hit) => ExpressiveLink(const Text('The menu'), onPressed: hit),
  ),
  'ExpressiveBreadcrumbItem': _Part(
    (hit) => ExpressiveBreadcrumb(
      items: [
        ExpressiveBreadcrumbItem(const Text('Orders'), onPressed: hit),
        const ExpressiveBreadcrumbItem(Text('#1042')),
      ],
    ),
  ),
  'ExpressiveFileUpload': _Part(
    (hit) =>
        ExpressiveFileUpload(labelText: 'Drop a receipt here', onBrowse: hit),
  ),
  'ExpressiveIconButton': _Part(
    (hit) => ExpressiveIconButton(
      const Icon(ExpressiveSymbols.favorite),
      onPressed: hit,
      semanticLabel: 'Keep',
    ),
  ),
  'ExpressiveIconToggleButton': _Part(
    (hit) => ExpressiveIconToggleButton(
      const Icon(ExpressiveSymbols.favorite),
      value: false,
      onChanged: _on(hit),
      semanticLabel: 'Keep',
    ),
  ),
  // With no callback the leading half is disabled; the trailing half still opens its menu (Compose's SplitButton).
  'ExpressiveSplitButton': _Part(
    (hit) => ExpressiveSplitButton(const Text('Send'), onPressed: hit),
    disables: false,
  ),
  'ExpressiveSplitLeadingButton': _Part(
    (hit) =>
        ExpressiveSplitLeadingButton(onPressed: hit, child: const Text('Send')),
  ),
  'ExpressiveSplitTrailingButton': _Part(
    (hit) => ExpressiveSplitTrailingButton(
      onPressed: hit,
      semanticLabel: 'More',
      child: const Icon(ExpressiveSymbols.keyboardArrowDown),
    ),
  ),
  'ExpressiveAppBarAction': _Part(
    (hit) => ExpressiveAppBarAction(
      const Icon(ExpressiveSymbols.share),
      label: 'Share',
      onPressed: hit,
    ),
  ),
  // A floating toolbar sizes its FAB; here a 56 square stands in.
  'ExpressiveToolbarFab': _Part(
    (hit) => SizedBox.square(
      dimension: 56,
      child: ExpressiveToolbarFab(
        icon: const Icon(ExpressiveSymbols.add),
        onPressed: hit,
        semanticLabel: 'Add',
      ),
    ),
  ),
  'ExpressiveFloatingActionButton': _Part(
    (hit) => ExpressiveFloatingActionButton(
      icon: const Icon(ExpressiveSymbols.add),
      onPressed: hit,
      semanticLabel: 'Add',
    ),
  ),
  'ExpressiveFloatingActionButton.extended': _Part(
    (hit) => ExpressiveFloatingActionButton.extended(
      icon: const Icon(ExpressiveSymbols.edit),
      label: const Text('Compose'),
      onPressed: hit,
    ),
  ),
  // With no callback the menu still opens and closes itself, as Material's MenuAnchor.
  'ExpressiveFabMenu': _Part(
    (hit) => ExpressiveFabMenu(
      icon: const Icon(ExpressiveSymbols.add),
      semanticLabel: 'Create',
      items: [
        ExpressiveFabMenuItem(
          icon: const Icon(ExpressiveSymbols.edit),
          label: const Text('Note'),
          onPressed: (_) {},
        ),
        ExpressiveFabMenuItem(
          icon: const Icon(ExpressiveSymbols.share),
          label: const Text('Share'),
          onPressed: (_) {},
        ),
      ],
      onExpandedChanged: _on(hit),
    ),
    disables: false,
  ),
  'ExpressiveCard': _Part(
    (hit) => ExpressiveCard(onPressed: hit, child: const Text('Ridge trail')),
  ),
  'ExpressiveCarouselView': _Part(
    (hit) => SizedBox(
      width: 360,
      child: ExpressiveCarouselView.multiBrowse(
        itemCount: 4,
        height: 200,
        itemBuilder: (context, i) => ColoredBox(
          color: context.expressiveTheme.colors.secondaryContainer,
          child: Center(child: Text('Trip $i')),
        ),
        onItemTap: _on(hit),
      ),
    ),
  ),
  // The dots are one adjustable node (increase, decrease) and one Tab stop: a tap on a dot or an arrow key moves
  // the page (no Enter or Space: there is nothing to press but a page), and the focus ring goes round the dots.
  'ExpressivePageDots': _Part(
    (hit) => ExpressivePageDots(pageCount: 5, page: 1, onChanged: _on(hit)),
    keys: false,
    pressable: false,
  ),
  // On a phone its first stop is the button that opens the list: the callback
  // tells the section that is read, which opening the list doesn't change.
  'ExpressiveContents': _Part(
    (hit) => SizedBox(
      height: 480,
      child: ExpressiveContents(
        onChanged: _on(hit),
        child: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RawContentsHeading(label: 'Arrive', child: Text('Arrive')),
              SizedBox(height: 600),
              RawContentsHeading(label: 'Leave', child: Text('Leave')),
              SizedBox(height: 600),
            ],
          ),
        ),
      ),
    ),
    keys: false,
    disables: false,
  ),
  'ExpressiveChip': _Part(
    (hit) => ExpressiveChip.assist(const Text('Directions'), onPressed: hit),
  ),
  // Its onChanged is required: a group of choices always chooses.
  'ExpressiveChoiceGroup': _Part(
    (hit) => ExpressiveChoiceGroup<String>.single(
      options: const [
        ExpressiveChoiceOption(value: 'cuff', title: Text('Arm cuff')),
        ExpressiveChoiceOption(value: 'hand', title: Text('By hand')),
      ],
      value: null,
      onChanged: (_) => hit?.call(),
    ),
    disables: false,
  ),
  'ExpressiveChoiceTile': _Part(
    (hit) =>
        ExpressiveChoiceTile(title: const Text('Arm cuff'), onPressed: hit),
  ),
  'ExpressiveRating': _Part(
    (hit) => ExpressiveRating(value: 3, onChanged: _on(hit)),
  ),
  'ExpressiveBannerAction': _Part(
    (hit) => ExpressiveBanner(
      message: const Text('You are offline'),
      actions: [ExpressiveBannerAction(const Text('Retry'), onPressed: hit)],
    ),
  ),
  'ExpressiveErrorState': _Part(
    (hit) =>
        ExpressiveErrorState(title: const Text('Could not load'), onRetry: hit),
  ),
  'ExpressiveEmptyState': _Part(
    (hit) => ExpressiveEmptyState(
      icon: const Icon(ExpressiveSymbols.inbox),
      title: const Text('Nothing here yet'),
      actionLabel: const Text('Add one'),
      onAction: hit,
    ),
  ),
  'ExpressiveSuccessState': _Part(
    (hit) => ExpressiveSuccessState(
      title: const Text('Table booked'),
      actionLabel: const Text('Done'),
      onAction: hit,
    ),
  ),
  'ExpressiveSnackBar': _Part(
    (hit) => ExpressiveSnackBar(
      const Text('Saved'),
      actionLabel: const Text('Undo'),
      onAction: hit,
    ),
  ),
  'ExpressiveListTile': _Part(
    (hit) => ExpressiveListTile(title: const Text('Wi-Fi'), onTap: hit),
  ),
  // With no callback it still opens and closes itself, as Material's ExpansionTile.
  'ExpressiveDisclosure': _Part(
    (hit) => ExpressiveDisclosure(
      title: const Text('Shipping'),
      onExpansionChanged: _on(hit),
      child: const Text('Ships in two days.'),
    ),
    disables: false,
  ),
  // Its sections open and close themselves with no callback, as the disclosure.
  'ExpressiveAccordion': _Part(
    (hit) => ExpressiveAccordion<String>(
      onExpansionChanged: _on(hit),
      children: const [
        ExpressiveDisclosure(
          value: 'shipping',
          title: Text('Shipping'),
          child: Text('Ships in two days.'),
        ),
      ],
    ),
    disables: false,
  ),
  'ExpressiveTableRow': _Part(
    (hit) => ExpressiveTable(
      columns: const [
        ExpressiveTableColumn(Text('Plant'), flex: 2),
        ExpressiveTableColumn(Text('Water'), numeric: true),
      ],
      rows: [
        ExpressiveTableRow(const ['Fern', '200 ml'], onPressed: hit),
      ],
    ),
  ),
  'ExpressiveMenuItem': _Part(
    (hit) => ExpressiveMenuSurface(
      groups: [
        ExpressiveMenuGroup([
          ExpressiveMenuItem(const Text('Edit'), onPressed: hit),
        ]),
      ],
    ),
    ringOnly: true,
  ),
  'ExpressiveMenuCheckItem': _Part(
    (hit) => ExpressiveMenuSurface(
      groups: [
        ExpressiveMenuGroup([
          ExpressiveMenuCheckItem(
            const Text('Bold'),
            value: false,
            onChanged: _on(hit),
          ),
        ]),
      ],
    ),
    ringOnly: true,
  ),
  'ExpressiveMenuRadioItem': _Part(
    (hit) => ExpressiveMenuSurface(
      groups: [
        ExpressiveMenuGroup([
          ExpressiveMenuRadioItem(
            const Text('Small'),
            selected: false,
            onSelected: hit,
          ),
        ]),
      ],
    ),
    ringOnly: true,
  ),
  // A dialog's or a sheet's action is enabled by `enabled`: with no callback it still closes with its value.
  'ExpressiveDialogAction': _Part(
    (hit) => ExpressiveDialog(
      title: const Text('Delete the draft?'),
      actions: [
        ExpressiveDialogAction(
          const Text('Delete'),
          onPressed: hit,
          closesDialog: false,
        ),
      ],
    ),
    disables: false,
  ),
  'ExpressiveRichTooltip': _Part(
    (hit) => ExpressiveRichTooltip(
      text: const Text('Saved trips live here.'),
      actionLabel: const Text('Learn more'),
      onAction: hit,
    ),
  ),
  'ExpressiveTooltip': _Part(
    (hit) => ExpressiveTooltip.rich(
      text: const Text('Saved trips live here.'),
      actionLabel: const Text('Learn more'),
      onAction: hit,
      child: const Icon(ExpressiveSymbols.info),
    ),
    focus: _layoutOnly.focus,
    keys: _layoutOnly.keys,
    pressable: _layoutOnly.pressable,
    disables: _layoutOnly.disables,
  ),
  'ExpressiveCoachMark': _Part(
    (hit) => ExpressiveCoachMark(
      visible: true,
      text: const Text('Your trips are here now.'),
      actionLabel: const Text('Got it'),
      onAction: hit,
      child: const Text('Trips'),
    ),
    focus: _layoutOnly.focus,
    keys: _layoutOnly.keys,
    pressable: _layoutOnly.pressable,
    disables: _layoutOnly.disables,
  ),
  // The pickers' first stop pages or switches mode; with no callback the days are inert but the months still page.
  'ExpressiveDatePicker': _Part(
    (hit) => ExpressiveDatePicker(currentDate: _today, onChanged: _on(hit)),
    keys: false,
    disables: false,
  ),
  'ExpressiveDateRangePicker': _Part(
    (hit) => SizedBox(
      height: 640,
      child: ExpressiveDateRangePicker(
        currentDate: _today,
        onChanged: hit == null ? null : (_, _) => hit(),
      ),
    ),
    keys: false,
    pressable: false,
    disables: false,
    crushes:
        "Compose's DateRangePickerHeadline sets the end after the start in a Row with no weight, so at 2.0 text on a "
        'phone "End date" gets what is left (call for the lead in DECISIONS.md)',
  ),
  'ExpressiveDockedDatePicker': _Part(
    (hit) => ExpressiveDockedDatePicker(
      label: 'Date',
      currentDate: _today,
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveScrollField': _Part(
    (hit) => ExpressiveScrollField(
      itemCount: 24,
      value: 7,
      label: 'Hour',
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'ExpressiveCheckbox': _Part(
    (hit) => ExpressiveCheckbox(
      value: false,
      onChanged: _on(hit),
      semanticLabel: 'Done',
    ),
  ),
  'ExpressiveCheckboxRow': _Part(
    (hit) => ExpressiveCheckboxRow(
      label: const Text('Email me receipts'),
      value: false,
      onChanged: _on(hit),
    ),
  ),
  'ExpressiveCheckboxGroup': _Part(
    (hit) => ExpressiveCheckboxGroup<String>(
      labelText: 'Toppings',
      options: const ['Basil', 'Olives'],
      labelOf: (o) => o,
      onChanged: _on(hit),
    ),
  ),
  'ExpressiveRadio': _Part(
    (hit) => ExpressiveRadio(
      selected: false,
      onPressed: hit,
      semanticLabel: 'Monthly',
    ),
  ),
  'ExpressiveRadioRow': _Part(
    (hit) => ExpressiveRadioRow(
      label: const Text('Monthly'),
      selected: false,
      onPressed: hit,
    ),
  ),
  'ExpressiveRadioGroup': _Part(
    (hit) => ExpressiveRadioGroup<String>(
      options: const [
        ExpressiveRadioOption(value: 'month', label: Text('Monthly')),
        ExpressiveRadioOption(value: 'year', label: Text('Yearly')),
      ],
      value: 'year',
      onChanged: _on(hit),
    ),
  ),
  'ExpressiveSwitch': _Part(
    (hit) => ExpressiveSwitch(
      value: false,
      onChanged: _on(hit),
      semanticLabel: 'Alerts',
    ),
  ),
  'ExpressiveSwitchRow': _Part(
    (hit) => ExpressiveSwitchRow(
      label: const Text('Wi-Fi calling'),
      value: false,
      onChanged: _on(hit),
    ),
  ),
  'ExpressiveSlider': _Part(
    (hit) => ExpressiveSlider(
      value: 0.5,
      onChanged: _on(hit),
      semanticLabel: 'Volume',
    ),
    keys: false,
    pressable: false,
  ),
  // The value pickers step by the arrows (ui_core's RawRulerPicker and
  // RawDialPicker), as the slider does.
  'ExpressiveRulerPicker': _Part(
    (hit) => ExpressiveRulerPicker(
      value: 72,
      min: 40,
      max: 120,
      label: 'Weight',
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'ExpressiveDialPicker': _Part(
    (hit) => ExpressiveDialPicker(
      value: 21,
      min: 10,
      max: 30,
      label: 'Thermostat',
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  // Its first stop is the field's month, which the arrows step and figures
  // type; the calendar opens from its button.
  'ExpressiveDateTimePicker': _Part(
    (hit) => ExpressiveDateTimePicker(
      label: 'Call at',
      value: DateTime(2026, 12, 14, 9, 30),
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'ExpressiveTimeRangePicker': _Part(
    (hit) => ExpressiveTimeRangePicker(
      label: 'Opening hours',
      value: const RawTimeRange(
        RawTimeOfDay(hour: 9, minute: 0),
        RawTimeOfDay(hour: 17, minute: 30),
      ),
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'ExpressiveFieldOpener': _Part(
    (hit) => ExpressiveFieldOpener(
      'GB +44',
      semanticLabel: 'Country, United Kingdom, +44',
      rounded: false,
      isOpen: false,
      onPressed: hit,
    ),
    pressable: false,
  ),
  'ExpressivePhoneField': _Part(
    (hit) => ExpressivePhoneField(
      labelText: 'Phone',
      value: const RawPhoneNumber('+442079460018'),
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'ExpressivePhoneFormField': _Part(
    (hit) => ExpressivePhoneFormField(
      labelText: 'Phone',
      enabled: hit != null,
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'ExpressiveMoneyField': _Part(
    (hit) => ExpressiveMoneyField(
      labelText: 'Rate',
      value: const RawMoney(8500, 'EUR'),
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'ExpressiveMoneyFormField': _Part(
    (hit) => ExpressiveMoneyFormField(
      labelText: 'Rate',
      enabled: hit != null,
      currencies: const ['EUR'],
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  // An overlay over its child: its card's buttons are Expressive's buttons,
  // held here as they are; tour_test walks it by the keys.
  'ExpressiveTour': _Part(
    (hit) => ExpressiveTour(
      steps: const [
        ExpressiveTourStep(
          title: 'Welcome',
          description: Text('A short look round.'),
        ),
      ],
      step: null,
      onStepChanged: (_) => hit?.call(),
      child: const SizedBox(width: 200, height: 40),
    ),
    keys: false,
    focus: false,
    pressable: false,
    disables: false,
  ),
  // A failed message offers its retry as a text button.
  'ExpressiveMessageBubble': _Part(
    (hit) => ExpressiveMessageBubble(
      text: const Text('Not sent'),
      side: ExpressiveMessageSide.outgoing,
      status: ExpressiveMessageStatus.failed,
      onRetry: hit,
    ),
  ),
  // A chart is one stop whose arrows walk the data, with or without a
  // listener for the picked cell or point.
  'ExpressiveHeatmap': _Part(
    (hit) => ExpressiveHeatmap(
      semanticLabel: 'Commits',
      values: const [
        [1, 0, 4],
        [2, 6, null],
      ],
      rowLabels: const ['Mon', 'Tue'],
      columnLabels: const ['9 AM', '10 AM', '11 AM'],
      onActiveCellChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveScatterChart': _Part(
    (hit) => ExpressiveScatterChart(
      semanticLabel: 'Height and weight',
      series: const [
        RawChartSeries(
          label: 'Cats',
          points: [RawChartPoint(4.0, 4.1), RawChartPoint(2.1, 3.9)],
        ),
      ],
      onActivePointChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveVerticalSlider': _Part(
    (hit) => SizedBox(
      height: 240,
      child: ExpressiveVerticalSlider(
        value: 0.5,
        onChanged: _on(hit),
        semanticLabel: 'Level',
      ),
    ),
    keys: false,
    pressable: false,
  ),
  'ExpressiveRangeSlider': _Part(
    (hit) => ExpressiveRangeSlider(
      start: 0.2,
      end: 0.8,
      onChanged: hit == null ? null : (_, _) => hit(),
    ),
    keys: false,
    pressable: false,
  ),
  'ExpressiveNumberField': _Part(
    (hit) => ExpressiveNumberField(
      value: 2,
      max: 8,
      labelText: 'Guests',
      onChanged: _on(hit),
    ),
  ),
  'ExpressiveBottomSheet': _Part(
    (hit) => SizedBox(
      height: 480,
      child: ExpressiveBottomSheet(
        initialValue: ExpressiveSheetValue.expanded,
        onDismissRequest: hit,
        child: const Padding(
          padding: EdgeInsets.all(ExpressiveSpacing.s16),
          child: Text('Filters'),
        ),
      ),
    ),
    focus: _layoutOnly.focus,
    keys: _layoutOnly.keys,
    pressable: _layoutOnly.pressable,
    disables: _layoutOnly.disables,
  ),
  'ExpressiveSnackBarTransition': _Part(
    (hit) =>
        ExpressiveSnackBarTransition(onExited: hit, child: const Text('Saved')),
    focus: _layoutOnly.focus,
    keys: _layoutOnly.keys,
    pressable: _layoutOnly.pressable,
    disables: _layoutOnly.disables,
  ),
  // The fields take text with or without a callback; Enter is a newline or a submit, not a press.
  'ExpressiveTextField': _Part(
    (hit) => ExpressiveTextField(labelText: 'Name', onChanged: _on(hit)),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveTextArea': _Part(
    (hit) => ExpressiveTextArea(labelText: 'Note', onChanged: _on(hit)),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveInputOtp': _Part(
    (hit) => ExpressiveInputOtp(length: 4, onChanged: _on(hit)),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveSearchField': _Part(
    (hit) => ExpressiveSearchField(hintText: 'Search', onChanged: _on(hit)),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveSearchBar': _Part(
    (hit) => ExpressiveSearchBar(hintText: 'Search', onOpen: hit),
    keys: false,
    disables: false,
  ),
  'ExpressiveSelect': _Part(
    (hit) => ExpressiveSelect<String>(
      labelText: 'Fruit',
      options: const [
        ExpressiveSelectOption('apple', 'Apple'),
        ExpressiveSelectOption('pear', 'Pear'),
      ],
      value: null,
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveCombobox': _Part(
    (hit) => ExpressiveCombobox<String>(
      labelText: 'Fruit',
      options: const [
        ExpressiveSelectOption('apple', 'Apple'),
        ExpressiveSelectOption('pear', 'Pear'),
      ],
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  // Composite controls draw the states supplied by ui_core. Check that the
  // fields can be reached by Tab and lay out across sizes.
  'ExpressiveBareField': _Part(
    (hit) => _OwnedBareField(onChanged: _on(hit)),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressivePasswordField': _Part(
    (hit) =>
        ExpressivePasswordField(labelText: 'Password', onChanged: _on(hit)),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveInputGroup': _Part(
    (hit) => ExpressiveInputGroup(
      hintText: 'example.com',
      semanticLabel: 'Website',
      leading: <Widget>[ExpressiveInputGroup.text('https://')],
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveMultiSelect': _Part(
    (hit) => ExpressiveMultiSelect<String>(
      labelText: 'Sizes',
      options: const [
        ExpressiveSelectOption('s', 'Small'),
        ExpressiveSelectOption('m', 'Medium'),
      ],
      values: const <String>['s'],
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveToggleGroup': _Part(
    (hit) => ExpressiveToggleGroup<String>(
      label: 'Alignment',
      value: null,
      onChanged: _on(hit),
      segments: const [
        ExpressiveButtonSegment('start', Text('Start')),
        ExpressiveButtonSegment('end', Text('End')),
      ],
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveMenuBarEntry': _Part(
    (hit) => ExpressiveMenuBar(
      menus: [
        ExpressiveMenuBarEntry(
          'File',
          children: [ExpressiveMenuBarEntry('New', onPressed: hit)],
        ),
      ],
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveCalendar': _Part(
    (hit) => ExpressiveCalendar(
      firstDate: DateTime(2026),
      lastDate: DateTime(2027, 12, 31),
      currentDate: _today,
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveColorPicker': _Part(
    (hit) => ExpressiveColorPicker(
      value: const Color(0xFF6750A4),
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveDataTable': _Part(
    (hit) => ExpressiveOwned(
      create: _orders,
      builder: (context, orders) => ExpressiveDataTable<List<String>>(
        controller: orders,
        onActivate: _on(hit),
        cellBuilder: (context, row, column) => Text(row[int.parse(column.id)]),
      ),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveFilterEditor': _Part(
    (hit) => ExpressiveFilterEditor(
      fields: const [RawFilterField.number('hours', label: 'Hours')],
      filter: const RawFilterGroup.all([
        RawFilterCondition('hours', RawFilterOperator.greaterThan, 2),
      ]),
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveDataGrid': _Part(
    (hit) => SizedBox(
      height: 360,
      child: ExpressiveOwned(
        create: () => RawDataGridController<String>(
          rows: const ['Ink', 'Pen'],
          rowKey: (name) => name,
          columns: [
            RawDataGridColumn.text(
              id: 'name',
              label: 'Name',
              valueOf: (name) => name,
              withValue: (_, name) => name,
            ),
          ],
        ),
        builder: (context, supplies) => ExpressiveDataGrid<String>(
          controller: supplies,
          semanticLabel: 'Supplies',
          onRowsChanged: _on(hit),
        ),
      ),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveMeter': _Part(
    (hit) => ExpressiveMeter.parts(
      const [RawMeterPart('Photos', 84), RawMeterPart('Videos', 61)],
      label: const Text('Storage'),
      onActivePartChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveBoard': _Part(
    (hit) => SizedBox(
      height: 240,
      child: ExpressiveBoard<String>(
        columns: const [
          RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']),
          RawBoardColumn(id: 'done', label: 'Done', items: []),
        ],
        labelOf: (card) => card,
        itemBuilder: (context, card) => Text(card),
        onMove: _on(hit),
      ),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveSchedule': _Part(
    (hit) => SizedBox(
      height: 480,
      child: ExpressiveSchedule<String>(
        events: const ['Interview'],
        slotOf: (_) =>
            RawScheduleSlot(DateTime(2027, 1, 5, 9), DateTime(2027, 1, 5, 10)),
        labelOf: (event) => event,
        onEventPressed: _on(hit),
      ),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ExpressiveThumbnail': _Part(
    (hit) => SizedBox.square(
      dimension: 96,
      child: ExpressiveThumbnail(
        images: [
          RawViewerImage.builder(
            (context) => const SizedBox.expand(),
            size: const Size(1200, 800),
            title: 'Bridge',
          ),
        ],
        index: 0,
        onPressed: hit,
      ),
    ),
    pressable: false,
    disables: false,
  ),
  'ExpressiveResizable': _Part(
    (hit) => SizedBox(
      height: 200,
      child: ExpressiveResizable(
        initialFraction: 0.4,
        onChanged: _on(hit),
        first: const Center(child: Text('Folders')),
        second: const Center(child: Text('Messages')),
      ),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  // Drawn whole: the sheet's close and the status view's action are
  // Expressive's own buttons.
  'ExpressiveSheet': _Part(
    (hit) => SizedBox(
      width: 360,
      height: 480,
      child: ExpressiveSheet(
        title: const Text('Filters'),
        onClose: hit,
        child: const Text('Open orders only'),
      ),
    ),
  ),
  'ExpressiveStatusView': _Part(
    (hit) => ExpressiveStatusView.error(
      title: const Text('Could not load'),
      message: const Text('Check your connection'),
      onRetry: hit,
    ),
  ),
  // Its copy button; without one it takes no focus.
  'ExpressiveCodeBlock': _Part(
    (hit) => ExpressiveCodeBlock(
      'dart fix --apply',
      label: 'Terminal',
      copyable: hit != null,
      onCopy: hit,
    ),
  ),
  // The arrows move through the sound, as they do on the slider.
  'ExpressiveSoundBars': _Part(
    (hit) => SizedBox(
      width: 240,
      child: ExpressiveSoundBars(
        levels: const [.2, .6, 1, .4, .8, .3],
        position: const Duration(seconds: 2),
        duration: const Duration(seconds: 6),
        onSeek: _on(hit),
        semanticLabel: 'Voice message',
      ),
    ),
    keys: false,
    pressable: false,
  ),
  // The way back is an ExpressiveIconButton that stands there once the reader
  // has scrolled away (small_parts_test.dart presses it).
  'ExpressiveFollowEnd': _Part(
    (hit) => SizedBox(
      height: 200,
      child: ExpressiveFollowEnd(
        controller: _followed,
        onFollowingChanged: _on(hit),
        child: ListView(
          controller: _followed,
          children: const [Text('Packed the tent'), Text('Left at nine')],
        ),
      ),
    ),
    focus: _layoutOnly.focus,
    keys: _layoutOnly.keys,
    pressable: _layoutOnly.pressable,
    disables: _layoutOnly.disables,
  ),
};

/// A bare field owning its controller and focus, as the parts that hold one
/// do.
class _OwnedBareField extends StatefulWidget {
  const _OwnedBareField({this.onChanged});

  final ValueChanged<String>? onChanged;

  @override
  State<_OwnedBareField> createState() => _OwnedBareFieldState();
}

class _OwnedBareFieldState extends State<_OwnedBareField> {
  final _controller = TextEditingController();
  final _node = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 240,
    child: ExpressiveBareField(
      controller: _controller,
      focusNode: _node,
      hintText: 'Type a tag',
      semanticLabel: 'Tags',
      onChanged: widget.onChanged,
    ),
  );
}

RawDataTableController<List<String>> _orders() =>
    RawDataTableController<List<String>>(
      rows: const [
        ['#4821', 'Ada Okafor', '128.40'],
        ['#4822', 'Ben Ito', '42.00'],
      ],
      rowKey: (row) => row.first,
      columns: [
        RawDataColumn<List<String>>(
          id: '0',
          label: 'Order',
          sortKey: (row) => row[0],
        ),
        const RawDataColumn<List<String>>(id: '1', label: 'Customer'),
      ],
    );

final _today = DateTime(2026, 11, 4);

Set<String> _interactive() {
  final found = <String>{};
  final cls = RegExp(
    r'^(?:(?:abstract|base|final|sealed|interface) )*class (Expressive\w+)[^{]*\{(.*?)^\}',
    multiLine: true,
    dotAll: true,
  );
  final cb = RegExp(
    r'final (?:VoidCallback|ValueChanged<(?:[^<>]|<[^<>]*>)+>|void Function\([^)]*\))\? \w+',
  );
  // The look's parts, and in its package the shell's, which its example
  // carries (example/lib/shell/).
  for (final dir in ['lib/src/material_expressive', 'example/lib/shell']) {
    if (!Directory(dir).existsSync()) continue;
    for (final file in Directory(
      dir,
    ).listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      for (final m in cls.allMatches(file.readAsStringSync())) {
        // Not a control: what a part that opens is closed with.
        if (m[1] == 'ExpressiveBackHandle') continue;
        if (cb.hasMatch(m[2]!)) found.add(m[1]!);
      }
    }
  }
  return found;
}

final ExpressiveThemeData _light = ExpressiveThemeData.baseline(
  Brightness.light,
);

Widget _host(
  Widget child, {
  bool still = false,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  debugShowCheckedModeBanner: false,
  localizationsDelegates: const [
    DefaultRawWidgetsLocalizations.delegate,
    DefaultWidgetsLocalizations.delegate,
  ],
  builder: (context, page) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(disableAnimations: still, textScaler: TextScaler.linear(scale)),
    child: ExpressiveHost(
      theme: _light,
      brightness: Brightness.light,
      child: Directionality(textDirection: direction, child: page!),
    ),
  ),
  home: SingleChildScrollView(
    child: Padding(
      padding: const EdgeInsets.all(ExpressiveSpacing.s16),
      child: Center(
        child: KeyedSubtree(key: _part, child: child),
      ),
    ),
  ),
);

Future<void> _size(
  WidgetTester tester,
  double width, [
  double height = 1000,
]) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const _part = ValueKey('part');

bool _focusInPart(WidgetTester tester) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  final part = find.byKey(_part).evaluate().single;
  var inside = false;
  focused.visitAncestorElements((e) {
    if (e == part) inside = true;
    return !inside;
  });
  return inside;
}

/// Every error a build reports, each with the library line of the widget that raised it, so a failure names its
/// place rather than only the first of several.
Future<List<String>> _faults(Future<void> Function() body) async {
  final seen = <String>[];
  final before = FlutterError.onError;
  FlutterError.onError = (d) {
    final at = RegExp(r'lib/src/[\w/]+\.dart:\d+')
        .firstMatch(d.toString())
        ?.group(0);
    seen.add(
      '${d.exceptionAsString().split('\n').first} (${at ?? 'no place'})',
    );
  };
  try {
    await body();
  } finally {
    FlutterError.onError = before;
  }
  return seen;
}

/// A word's column: narrow, a word broken over three lines or more (one line clipped under a mask is not one).
List<String> _crushed(WidgetTester tester) => [
  for (final p in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText, skipOffstage: false),
  ))
    if (p.text.toPlainText().trim().length >= 8 &&
        p.size.width < 72 &&
        p.size.height >= 2.5 * p.getMinIntrinsicHeight(double.infinity))
      '"${p.text.toPlainText().trim()}" ${p.size.width.toStringAsFixed(0)}x${p.size.height.toStringAsFixed(0)}',
];

/// The ink responses in the part: Expressive's pressable hands its states to one.
List<InkResponse> _inks(WidgetTester tester) => tester
    .widgetList<InkResponse>(
      find.descendant(
        of: find.byKey(_part),
        matching: find.byWidgetPredicate((w) => w is InkResponse),
      ),
    )
    .toList();

Set<WidgetState> _statesOf(InkResponse ink) =>
    ink.statesController?.value ?? const <WidgetState>{};

/// The part's first ink that takes a press (a closed menu's items stand disabled behind its button).
Finder _live() => find
    .descendant(
      of: find.byKey(_part),
      matching: find.byWidgetPredicate(
        (w) => w is InkResponse && !_statesOf(w).contains(WidgetState.disabled),
      ),
    )
    .first;

void main() {
  tearDownAll(_followed.dispose);
  test('every part that takes a callback is named in the table', () {
    final found = _interactive();
    // A key names a class, or a class's named constructor (`.extended`).
    final classes = _parts.keys.map((key) => key.split('.').first).toSet();
    expect(
      found.difference(classes),
      isEmpty,
      reason: 'a new control: add it to the table',
    );
    expect(
      classes.difference(found),
      isEmpty,
      reason: 'gone from the library: take it out',
    );
  });

  test('no part keeps a press of its own: every tap stands on Expressive\'s pressable', () {
    // The gesture detectors left are drags (sliders, the sheet, the carousel, a list item's swipe, the pickers'
    // wheels), the tooltip's long press and the barriers a tap outside dismisses, none of them a press. A new one is
    // a part pressing on its own: put it on ExpressivePressable.
    const allowed = {
      'app_bar.dart': 1,
      'carousel.dart': 2,
      'chips.dart': 1,
      // A row or a group that opens: the grid has the focus and the keys.
      'data_grid.dart': 1,
      // The arrow of a row that opens: the row is the pressable.
      'data_table.dart': 1,
      'fab.dart': 1,
      'lists.dart': 2,
      'menus.dart': 2,
      'overlays.dart': 1,
      'pickers.dart': 3,
      'select.dart': 1,
      'selection.dart': 1,
      'split_button.dart': 1,
      'sheet.dart': 2,
      'sliders.dart': 2,
      // The second takes a suggestion, inside the field's own text.
      'text_fields.dart': 2,
      // The ripple's InkResponse: Flutter's own, under the pressable.
      'ink.dart': 1,
    };
    for (final file in Directory(
      'lib/src/material_expressive',
    ).listSync(recursive: true).whereType<File>()) {
      final name = file.uri.pathSegments.last;
      // Flutter's widget, not a class named after it (the predictive back's).
      final n = RegExp(r'\bGestureDetector\(')
          .allMatches(file.readAsStringSync())
          .length;
      expect(
        n,
        lessThanOrEqualTo(allowed[name] ?? 0),
        reason: '$name has $n GestureDetector(s)',
      );
    }
  });

  for (final (row, MapEntry(key: name, value: part))
      in _parts.entries.indexed) {
    group(name, () {
      // Every part through every check; the everyday tier gives each part
      // one of the three in turn (Reduce Motion; Tab and the disabled face;
      // the hover) and lays one part out at each width (support/tiers).
      if (part.focus) {
        testWidgets(
          'Tab reaches it and its focus layer shows; Enter and Space press it',
          tags: sweepUnless(everydayTurn(row, 1, 3)),
          (tester) async {
            await _size(tester, 390);
            // A clipboard that answers: a copy is done once it has.
            final messenger = tester.binding.defaultBinaryMessenger;
            messenger.setMockMethodCallHandler(
              SystemChannels.platform,
              (_) async => null,
            );
            addTearDown(
              () => messenger.setMockMethodCallHandler(
                SystemChannels.platform,
                null,
              ),
            );
            var hits = 0;
            await tester.pumpWidget(
              _host(part.build(() => hits++), still: true),
            );
            await tester.pump();
            FocusManager.instance.highlightStrategy =
                FocusHighlightStrategy.alwaysTraditional;
            addTearDown(
              () => FocusManager.instance.highlightStrategy =
                  FocusHighlightStrategy.automatic,
            );
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump();
            expect(
              _focusInPart(tester),
              isTrue,
              reason: 'Tab did not reach $name',
            );
            if (part.pressable) {
              final focused = _inks(tester)
                  .where((i) => _statesOf(i).contains(WidgetState.focused));
              expect(
                focused,
                isNotEmpty,
                reason: 'the focused press was not told',
              );
              if (part.ringOnly) {
                final rings = tester
                    .widgetList<ExpressivePressable>(
                      find.byType(ExpressivePressable),
                    )
                    .where((p) => p.focusRing);
                expect(rings, hasLength(1), reason: 'no focus indicator');
              } else {
                final layer = focused.first.overlayColor?.resolve(const {
                  WidgetState.focused,
                });
                expect(layer?.a ?? 0, greaterThan(0), reason: 'no focus layer');
              }
            }
            if (part.keys) {
              await tester.sendKeyEvent(LogicalKeyboardKey.enter);
              await tester.pump();
              final afterEnter = hits;
              expect(afterEnter, greaterThan(0), reason: 'Enter did nothing');
              if (_focusInPart(tester)) {
                await tester.sendKeyEvent(LogicalKeyboardKey.space);
                await tester.pump();
                expect(
                  hits,
                  greaterThan(afterEnter),
                  reason: 'Space did nothing',
                );
              }
            }
            await tester.pumpWidget(const SizedBox());
          },
        );
      }

      if (part.disables) {
        testWidgets(
          'with no callback it takes no focus and its face is told',
          tags: sweepUnless(everydayTurn(row, 1, 3)),
          (tester) async {
            await _size(tester, 390);
            await tester.pumpWidget(_host(part.build(null), still: true));
            await tester.pump();
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump();
            expect(
              _focusInPart(tester),
              isFalse,
              reason: 'a disabled $name took focus',
            );
            for (final ink in _inks(tester)) {
              if (ink.statesController == null) continue;
              expect(_statesOf(ink), contains(WidgetState.disabled));
            }
          },
        );
      }

      if (part.pressable) {
        testWidgets(
          'a hover reaches its face',
          tags: sweepUnless(everydayTurn(row, 2, 3)),
          (tester) async {
            await _size(tester, 390);
            await tester.pumpWidget(_host(part.build(() {}), still: true));
            await tester.pump();
            final first = _live();
            final mouse = await tester.createGesture(
              kind: PointerDeviceKind.mouse,
            );
            await mouse.addPointer(location: Offset.zero);
            addTearDown(mouse.removePointer);
            await mouse.moveTo(tester.getCenter(first));
            await tester.pump();
            expect(
              _statesOf(tester.widget<InkResponse>(first)),
              contains(WidgetState.hovered),
            );
          },
        );
      }

      // Reduced motion critically damps the springs, so a press can still
      // move briefly before it settles.
      testWidgets(
        'under Reduce Motion a press settles and nothing loops',
        tags: sweepUnless(everydayTurn(row, 0, 3)),
        (tester) async {
          await _size(tester, 390);
          await tester.pumpWidget(_host(part.build(() {}), still: true));
          await tester.pump();
          if (part.pressable) {
            await tester.tap(_live(), warnIfMissed: false);
          }
          await tester.pumpAndSettle();
          // Not hasRunningAnimations: an open overlay keeps a callback for the
          // next frame, whenever that is, and asks for none.
          expect(tester.binding.hasScheduledFrame, isFalse);
          expect(tester.takeException(), isNull);
        },
      );

      for (final (column, width) in const [
        390.0,
        768.0,
        1024.0,
        1440.0,
      ].indexed) {
        testWidgets(
          'lays out at $width, at 2.0 text, and right to left',
          tags: sweepUnless(everydayOnce(row, column, _parts.length, 4)),
          (tester) async {
            await _size(tester, width, 1400);
            expect(
              await _faults(() async {
                await tester.pumpWidget(_host(part.build(() {}), still: true));
                await tester.pump();
              }),
              isEmpty,
            );
            expect(
              await _faults(() async {
                await tester.pumpWidget(
                  _host(part.build(() {}), still: true, scale: 2),
                );
                await tester.pump();
              }),
              isEmpty,
              reason: 'at 2.0 text',
            );
            if (part.crushes == null) {
              expect(_crushed(tester), isEmpty, reason: 'at 2.0 text');
            }
            expect(
              await _faults(() async {
                await tester.pumpWidget(
                  _host(
                    part.build(() {}),
                    still: true,
                    direction: TextDirection.rtl,
                  ),
                );
                await tester.pump();
              }),
              isEmpty,
              reason: 'right to left',
            );
          },
        );
      }
    });
  }

  group('the continuous indicators hold still under Reduce Motion', () {
    final loops = <String, Widget>{
      'loading indicator': const ExpressiveLoadingIndicator(),
      'linear indeterminate': const ExpressiveLinearProgressIndicator(),
      'circular indeterminate': const ExpressiveCircularProgressIndicator(),
      'skeleton': const ExpressiveSkeleton.circle(size: 48),
    };
    for (final MapEntry(key: name, value: widget) in loops.entries) {
      testWidgets(name, (tester) async {
        await _size(tester, 390);
        await tester.pumpWidget(_host(widget, still: true));
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.hasRunningAnimations, isFalse, reason: 'it loops');
        await tester.pumpWidget(_host(widget));
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          tester.hasRunningAnimations,
          isTrue,
          reason: 'with motion on it moves',
        );
        await tester.pumpWidget(const SizedBox());
      });
    }
  });
}
