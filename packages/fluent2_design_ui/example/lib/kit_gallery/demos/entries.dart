/// The entries past a plain field: a password with its reveal, a field with
/// its fixed words on each side, a range of prices, files
/// to attach, a stay picked on the month, a meeting's start time, filters, a
/// size on the wheel and a colour.
library;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import '../kit.dart';

Widget kitEntriesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Passwords, ranges & times',
  sections: [
    kitSection('Password', children: [kitSpecimenPasswordField()]),
    kitSection(
      'Fixed words beside the field',
      children: [kitSpecimenInputGroup()],
    ),
    kitSection('Phone and money', children: [kitSpecimenPhoneAndMoney()]),
    kitSection('A range', children: [kitSpecimenRangeSlider()]),
    kitSection('Files to attach', children: [kitSpecimenFileUpload()]),
    kitSection('A stay', children: [kitSpecimenDateRangePicker()]),
    kitSection('A time', children: [kitSpecimenTimePicker()]),
    kitSection(
      'From a time to a time',
      children: [kitSpecimenTimeRangePicker()],
    ),
    kitSection('Filters', children: [kitSpecimenFilterEditor()]),
    kitSection('On the wheel', children: [kitSpecimenWheelPicker()]),
    kitSection('A colour', children: [kitSpecimenColorPicker()]),
  ],
);

Widget kitSpecimenPasswordField() => const Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: Fluent2Spacing.m,
  children: [
    Fluent2PasswordField(
      semanticLabel: 'Password',
      value: 'harbor-light-42',
      onChanged: _typed,
    ),
    Fluent2PasswordField(
      semanticLabel: 'New password',
      value: 'abc',
      onChanged: _typed,
      validationMessage: 'Use at least 8 characters',
    ),
  ],
);

Widget kitSpecimenInputGroup() => const Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: Fluent2Spacing.m,
  children: [
    Directionality(
      textDirection: TextDirection.ltr,
      child: Fluent2InputGroup(
        semanticLabel: 'Website',
        prefix: Text('https://'),
        suffix: Text('.com'),
        hintText: 'northwind',
      ),
    ),
    Fluent2InputGroup(
      semanticLabel: 'Budget',
      prefix: Text(r'$'),
      suffix: Text('per month'),
      hintText: '0',
    ),
  ],
);

Widget kitSpecimenRangeSlider() {
  var price = const RawRangeValues(40, 160);
  return StatefulBuilder(
    builder: (context, set) => Fluent2RangeSlider(
      semanticLabel: 'Price per night',
      min: 0,
      max: 300,
      divisions: 30,
      values: price,
      valueLabel: (v) => '\$${v.round()}',
      onChanged: (v) => set(() => price = v),
    ),
  );
}

Widget kitSpecimenFileUpload() => const Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: Fluent2Spacing.m,
  children: [
    Fluent2FileUpload(
      label: Text('Attachments'),
      hint: Text('PDF or images, up to 25 MB'),
      onPressed: _choose,
    ),
    Fluent2FormField(
      validationMessage: 'Add the receipt to send the claim',
      child: Fluent2FileUpload(
        label: Text('Receipt'),
        onPressed: _choose,
        invalid: true,
      ),
    ),
  ],
);

void _choose() {}

void _typed(String _) {}

Widget kitSpecimenDateRangePicker() => KitOwned(
  () => RawCalendarController(
    firstDate: DateTime(2026, 6),
    lastDate: DateTime(2026, 9, 30),
    mode: RawCalendarMode.range,
    selectedRange: RawDateRange(DateTime(2026, 6, 14), DateTime(2026, 6, 18)),
    currentDate: DateTime(2026, 6, 10),
  ),
  (context, stay) => Fluent2DateRangePicker(controller: stay),
);

Widget kitSpecimenTimePicker() {
  Fluent2Time? start = const Fluent2Time(9, 30);
  return StatefulBuilder(
    builder: (context, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Fluent2Spacing.m,
      children: [
        Fluent2TimePicker(
          semanticLabel: 'Starts',
          value: start,
          minuteStep: 15,
          onChanged: (v) => set(() => start = v),
        ),
        const Fluent2TimePicker(semanticLabel: 'Ends', onChanged: null),
      ],
    ),
  );
}

Widget kitSpecimenFilterEditor() {
  var filter = const RawFilterGroup.all([
    RawFilterCondition(
      'due',
      RawFilterOperator.before,
      RawFilterDate.weekday(DateTime.friday),
    ),
    RawFilterCondition('hours', RawFilterOperator.greaterThan, 2),
  ]);
  const fields = <RawFilterField<Object?>>[
    RawFilterField.date('due', label: 'Due date'),
    RawFilterField.number('hours', label: 'Hours'),
    RawFilterField.yesNo('done', label: 'Done'),
  ];
  return StatefulBuilder(
    builder: (context, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Fluent2Spacing.l,
      children: [
        Fluent2FilterEditor(
          fields: fields,
          filter: filter,
          onChanged: (next) => set(() => filter = next),
        ),
        Fluent2FilterEditor.panel(
          fields: fields,
          filter: filter,
          onChanged: (next) => set(() => filter = next),
        ),
      ],
    ),
  );
}

Widget kitSpecimenPhoneAndMoney() {
  RawPhoneNumber? phone = const RawPhoneNumber('+442079460018');
  RawMoney? rate = const RawMoney(8500, 'EUR');
  RawMoney? budget = const RawMoney(125000, 'EUR');
  return StatefulBuilder(
    builder: (context, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Fluent2Spacing.m,
      children: [
        Fluent2FormField(
          labelText: 'Phone',
          child: Fluent2PhoneField(
            value: phone,
            onChanged: (v) => set(() => phone = v),
          ),
        ),
        Fluent2FormField(
          labelText: 'Hourly rate',
          child: Fluent2MoneyField(
            value: rate,
            currencies: const ['EUR', 'GBP', 'USD'],
            onChanged: (v) => set(() => rate = v),
          ),
        ),
        Fluent2FormField(
          labelText: 'Budget',
          helperText: 'Up to 1,000 euros.',
          child: Fluent2MoneyField(
            value: budget,
            max: const RawMoney(100000, 'EUR'),
            onChanged: (v) => set(() => budget = v),
          ),
        ),
      ],
    ),
  );
}

Widget kitSpecimenTimeRangePicker() {
  RawTimeRange? hours = const RawTimeRange(
    RawTimeOfDay(hour: 22, minute: 0),
    RawTimeOfDay(hour: 6, minute: 0),
  );
  return StatefulBuilder(
    builder: (context, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Fluent2Spacing.m,
      children: [
        Fluent2TimeRangePicker(
          semanticLabel: 'Night shift',
          value: hours,
          onChanged: (v) => set(() => hours = v),
        ),
        const Fluent2TimeRangePicker(
          semanticLabel: 'Day off',
          value: null,
          onChanged: null,
        ),
      ],
    ),
  );
}

Widget kitSpecimenWheelPicker() {
  var size = 'Medium';
  return StatefulBuilder(
    builder: (context, set) => Fluent2WheelPicker<String>(
      semanticLabel: 'Size',
      items: const ['Extra small', 'Small', 'Medium', 'Large', 'Extra large'],
      value: size,
      onChanged: (v) => set(() => size = v),
    ),
  );
}

Widget kitSpecimenColorPicker() => _OwnColour(
  builder: (colour) => Fluent2ColorPicker(controller: colour, showRgb: true),
);

/// A colour controller of its own for [builder], started on the theme's
/// brand colour: one per mount, so a page in another theme starts on its
/// own.
class _OwnColour extends StatefulWidget {
  const _OwnColour({required this.builder});

  final Widget Function(RawColorController colour) builder;

  @override
  State<_OwnColour> createState() => _OwnColourState();
}

class _OwnColourState extends State<_OwnColour> {
  RawColorController? _colour;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colour ??= RawColorController(
      context.fluent2Theme.colors.compoundBrandForeground1,
    );
  }

  @override
  void dispose() {
    _colour?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_colour!);
}
