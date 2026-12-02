/// Forms: [FrostedSettingsGroup]s of [FrostedSwitchRow]s and [FrostedValueRow]s
/// (one row off), [FrostedFormRow]s with a leading glyph, a value and a
/// control, and a [FrostedFormSection] of fields with a [FrostedFieldPair],
/// in its tile and bare on a sheet.
library;

import 'package:frosted_ui/frosted_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The notifications a page keeps, flipped by their rows.
/// Switches that keep the values their rows hand back, as a settings page
/// does; [builder] draws the group from them.
class _Toggles extends StatefulWidget {
  const _Toggles({required this.initial, required this.builder});

  final List<bool> initial;
  final Widget Function(List<bool> values, void Function(int, bool) flip)
  builder;

  @override
  State<_Toggles> createState() => _TogglesState();
}

class _TogglesState extends State<_Toggles> {
  late var _values = List<bool>.of(widget.initial);

  @override
  Widget build(BuildContext context) => widget.builder(
    _values,
    (i, v) => setState(() => _values = List<bool>.of(_values)..[i] = v),
  );
}

Widget kitFormsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  measured: true,
  title: kitSay('Forms'),
  sections: [
    kitSection(
      kitSay(
        'A switch row on and one with no callback; a way in and a row off',
      ),
      children: [kitSpecimenSwitchRow(), kitSpecimenValueRow()],
    ),
    kitSection(
      kitSay('Settings: switches in rows, flipped by their words'),
      children: [kitSpecimenSwitchRows()],
    ),
    kitSection(
      kitSay(
        'Settings: a switch, a way in, and a limit the frozen card cannot change',
      ),
      children: [kitSpecimenValueRows()],
    ),
    kitSection(
      kitSay('Form rows: a value, a control, a way in, each with its glyph'),
      children: [
        kitSpecimenFormRowValue(),
        kitSpecimenFormRowControl(),
        kitSpecimenFormRowChevron(),
      ],
    ),
    kitSection(
      kitSay('A form in its tile: a field, a pair, the icons'),
      children: [kitSpecimenFormSection()],
    ),
    kitSection(
      "A form bare on a sheet's body",
      children: [kitSpecimenFormBare()],
    ),
  ],
);

// --- Specimens ---

Widget kitSpecimenSwitchRows() => _Toggles(
  initial: const [true, true, true, false],
  builder: (values, flip) => FrostedSettingsGroup(
    title: Text(kitSay('Notifications')),
    children: [
      FrostedSwitchRow(
        label: Text(kitSay('Bills')),
        note: Text(kitSay('A few days before each is due')),
        value: values[0],
        onChanged: (v) => flip(0, v),
      ),
      FrostedSwitchRow(
        label: Text(kitSay('Budgets')),
        note: Text(kitSay('When a category goes over')),
        value: values[1],
        onChanged: (v) => flip(1, v),
      ),
      FrostedSwitchRow(
        label: Text(kitSay(r'Large purchases over $200')),
        value: values[2],
        onChanged: (v) => flip(2, v),
      ),
      FrostedSwitchRow(
        label: Text(kitSay('Weekly summary')),
        note: Text(kitSay('Every Sunday evening')),
        value: values[3],
        onChanged: (v) => flip(3, v),
      ),
    ],
  ),
);

Widget kitSpecimenSwitchRow() => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    FrostedSwitchRow(
      label: Text(kitSay('Bills')),
      note: Text(kitSay('A few days before each is due')),
      value: true,
      onChanged: (_) {},
    ),
    FrostedSwitchRow(
      label: Text(kitSay('Weekly summary')),
      note: Text(kitSay('Every Sunday evening')),
      value: false,
      onChanged: null,
    ),
  ],
);

Widget kitSpecimenValueRow() => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    FrostedValueRow(title: Text(kitSay('Change passcode')), onPressed: () {}),
    FrostedValueRow(
      title: Text(kitSay('Monthly spending limit')),
      subtitle: Text(kitSay(r'$1,259.82 spent in October')),
      value: Text(r'$2,000'),
      enabled: false,
      onPressed: () {},
    ),
  ],
);

Widget kitSpecimenValueRows() => FrostedSettingsGroup(
  title: Text(kitSay('Security')),
  children: [
    FrostedSwitchRow(
      label: Text('Face ID'),
      note: Text(kitSay('To open the app and approve payments')),
      value: true,
      onChanged: (_) {},
    ),
    FrostedValueRow(title: Text(kitSay('Change passcode')), onPressed: () {}),
    FrostedValueRow(
      title: Text(kitSay('Monthly spending limit')),
      subtitle: Text(kitSay(r'$1,259.82 spent in October')),
      value: Text(r'$2,000'),
      enabled: false,
      onPressed: () {},
    ),
  ],
);

Widget kitSpecimenFormRowValue() => FrostedSettingsGroup(
  title: Text(kitSay('Account')),
  children: [
    FrostedFormRow(
      label: Text(kitSay('Currency')),
      leading: Icon(LucideIcons.coins),
      value: Text(kitSay('USD')),
      onPressed: () {},
    ),
    FrostedFormRow(
      label: Text(kitSay('Member since')),
      leading: Icon(LucideIcons.calendar),
      // The profile's own year (controls.dart): one person, one date.
      value: Text(kitSay('October 2023')),
    ),
  ],
);

Widget kitSpecimenFormRowControl() => FrostedSettingsGroup(
  title: Text(kitSay('Harbor Card')),
  children: [
    FrostedFormRow(
      label: Text(kitSay('Round-ups')),
      detail: Text(kitSay('Save the change from Harbor Card')),
      leading: Icon(LucideIcons.piggyBank),
      trailing: FrostedSwitch(
        value: true,
        onChanged: (_) {},
        semanticLabel: kitSay('Round-ups'),
      ),
    ),
    FrostedFormRow(
      label: Text(kitSay('Card freeze')),
      leading: Icon(LucideIcons.snowflake),
      trailing: FrostedSwitch(
        value: false,
        onChanged: (_) {},
        semanticLabel: kitSay('Card freeze'),
      ),
    ),
  ],
);

Widget kitSpecimenFormRowChevron() => FrostedSettingsGroup(
  title: Text(kitSay('Data')),
  children: [
    FrostedFormRow(
      label: Text(kitSay('Linked accounts')),
      leading: Icon(LucideIcons.link),
      onPressed: () {},
    ),
    FrostedFormRow(
      label: Text(kitSay('Export statements')),
      leading: Icon(LucideIcons.download),
      onPressed: () {},
    ),
  ],
);

Widget kitSpecimenFormSection() => FrostedFormSection(
  title: Text(kitSay('New goal')),
  children: [
    FrostedTextField(
      labelText: kitSay('Name'),
      hintText: kitSay('What are you saving for?'),
      value: kitSay('Lisbon'),
    ),
    FrostedFieldPair(
      FrostedAmountField(
        labelText: kitSay('Target'),
        value: '4200',
        size: FrostedAmountFieldSize.small,
      ),
      FrostedTextField(labelText: kitSay('Date'), value: kitSay('May 2027')),
    ),
    FrostedIconPicker(
      icons: [
        FrostedIconChoice(Icon(LucideIcons.plane), kitSay('Plane')),
        FrostedIconChoice(Icon(LucideIcons.shield), kitSay('Shield')),
        FrostedIconChoice(Icon(LucideIcons.bike), kitSay('Bike')),
        FrostedIconChoice(Icon(LucideIcons.house), kitSay('Home')),
        FrostedIconChoice(Icon(LucideIcons.car), kitSay('Car')),
        FrostedIconChoice(Icon(LucideIcons.gift), kitSay('Gift')),
      ],
      value: kitSay('Plane'),
      onChanged: (_) {},
      labelled: true,
    ),
  ],
);

Widget kitSpecimenFormBare() => FrostedFormSection(
  bare: true,
  children: [
    FrostedAmountField(labelText: kitSay('Amount'), value: '500.00'),
    FrostedTextField(
      labelText: kitSay('Note'),
      value: kitSay('November top-up'),
    ),
    FrostedSegmentedButton(
      segments: [
        FrostedButtonSegment('today', Text(kitSay('Today'))),
        FrostedButtonSegment('tomorrow', Text(kitSay('Tomorrow'))),
        FrostedButtonSegment('date', Text(kitSay('Choose a date'))),
      ],
      value: 'today',
      onChanged: (_) {},
      label: kitSay('When'),
      fill: true,
      labelled: true,
    ),
  ],
);
