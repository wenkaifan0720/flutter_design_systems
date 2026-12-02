/// What the owner sets and types: the range chips ([LedgerSegmentedControl]),
/// the register's filters ([LedgerFilters]), the switch ([LedgerSwitch]) and
/// the rows it ends ([LedgerToggleRow]), a setting's row ([LedgerSettingRow]),
/// the search ([LedgerSearchField]) as a link and live, a form's field
/// ([LedgerField]), the transfer's cheque lines ([LedgerPickLine]) and amount
/// ([LedgerChequeAmount]), and the budget's stepper ([LedgerStepper]). The
/// first section is live: every control keeps its value. Every word and figure
/// is the sample bank's (wren.dart).
library;

import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit_format.dart';
import '../kit.dart';

Widget kitInputsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Inputs',
  sections: [
    kitSection('Live', children: [const _Live()]),
    kitSection(
      'Range chips',
      children: [kitSpan(KitSpan.main, kitSpecimenChips())],
    ),
    kitSection(
      'Filters',
      children: [kitSpan(KitSpan.full, kitSpecimenFilters())],
    ),
    kitSection('Switches', children: [kitSpecimenSwitches()]),
    // Rows that end on a control span the column, as the live rows do: the
    // switch, the value and the chevron on the column's end.
    kitSection(
      'Switch rows',
      children: [kitSpan(KitSpan.full, kitSpecimenToggles())],
    ),
    kitSection(
      'A setting',
      children: [kitSpan(KitSpan.full, kitSpecimenSettingRow())],
    ),
    kitSection(
      'Disabled, the card frozen',
      children: [
        kitSpan(
          KitSpan.full,
          LedgerRows(
            children: [
              for (final c in kitCardControls)
                LedgerToggleRow(
                  icon: Icon(c.icon),
                  title: Text(c.label),
                  subtitle: Text(c.sub),
                  value: c.on,
                ),
              const LedgerSettingRow(
                icon: Icon(LucideIcons.gauge),
                title: Text('Monthly spending limit'),
                value: Text(kitMonthlyLimit),
                subtitle: Text('Resets on the 1st'),
                enabled: false,
              ),
            ],
          ),
        ),
      ],
    ),
    kitSection(
      'Settings that open nothing',
      children: [kitSpan(KitSpan.full, kitSpecimenSettingPlain())],
    ),
    kitSection(
      'Search, a link',
      children: [kitSpan(KitSpan.full, kitSpecimenSearchLink())],
    ),
    kitSection(
      'Search, typed',
      children: [kitSpan(KitSpan.full, kitSpecimenSearchTyped())],
    ),
    kitSection(
      'A field',
      children: [kitSpan(KitSpan.main, kitSpecimenField())],
    ),
    kitSection(
      'A field shown',
      children: [kitSpan(KitSpan.main, kitSpecimenFieldShown())],
    ),
    kitSection('The stepper', children: [kitSpecimenStepper()]),
    kitSection(
      "The add sheet's amount, without its rings",
      children: [kitSpecimenStepperAlone()],
    ),
  ],
);

/// Every control holding its own value, as a page holds it.
class _Live extends StatefulWidget {
  const _Live();

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  String _range = kitRange;
  String? _direction = 'All';
  String? _account;
  late final List<bool> _alerts = [for (final a in kitAlerts) a.on];
  num _budget = kitDiningBudget;
  num _copies = 2;
  final _amount = TextEditingController(
    text: kitTransferAmount.toStringAsFixed(2),
  );
  final _note = TextEditingController(text: kitTransferNote);
  final _query = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: LedgerSpacing.s16,
    children: [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: LedgerSegmentedControl(
          options: kitRanges,
          value: _range,
          onChanged: (r) => setState(() => _range = r),
        ),
      ),
      Wrap(
        spacing: LedgerSpacing.s16,
        runSpacing: LedgerSpacing.s8,
        children: [
          LedgerFilters(
            semanticLabel: 'Direction',
            options: const ['All', 'Money in', 'Money out'],
            value: _direction,
            onChanged: (d) => setState(() => _direction = d),
          ),
          LedgerFilters(
            semanticLabel: 'Account',
            options: const ['Wren Card', 'Everyday'],
            value: _account,
            onChanged: (a) => setState(() => _account = a),
          ),
        ],
      ),
      LedgerSearchField(
        hintText: 'Search merchants and categories',
        semanticLabel: 'Search activity',
        controller: _query,
        onChanged: (_) => setState(() {}),
        onCleared: () => setState(_query.clear),
      ),
      LedgerRows(
        children: [
          for (var i = 0; i < kitAlerts.length; i++)
            LedgerToggleRow(
              icon: Icon(kitAlerts[i].icon),
              title: Text(kitAlerts[i].label),
              subtitle: Text(kitAlerts[i].sub),
              value: _alerts[i],
              onChanged: (on) => setState(() => _alerts[i] = on),
            ),
        ],
      ),
      LedgerField(labelText: 'Note', controller: _note),
      LedgerStepper(
        size: LedgerStepperSize.field,
        labelText: 'Copies',
        value: _copies,
        min: 1,
        max: 20,
        step: 1,
        format: (n) => n == 1 ? '1 copy' : '$n copies',
        onChanged: (v) => setState(() => _copies = v),
      ),
      LedgerStepper(
        value: _budget,
        labelText: 'Monthly budget',
        format: (v) => KitFormat.money(v, showCents: false),
        lowerLabel: 'Lower the budget',
        raiseLabel: 'Raise the budget',
        onChanged: (v) => setState(() => _budget = v),
      ),
    ],
  );
}

// --- Specimens --------------------------------------------------------------
// One builder per specimen in metadata.yaml. The stage (kitSpecimenStage)
// styles them; a builder never names a style.

/// The net worth's range, a year shown.
Widget kitSpecimenChips() => Align(
  alignment: AlignmentDirectional.centerStart,
  child: KitChosen<String>(
    kitRange,
    (range, choose) => LedgerSegmentedControl(
      options: kitRanges,
      value: range,
      onChanged: choose,
    ),
  ),
);

/// Activity's filters: every direction shown, no account picked; each set
/// answers a press and the keys.
Widget kitSpecimenFilters() {
  String? direction = 'All';
  String? account;
  return StatefulBuilder(
    builder: (context, setState) => Wrap(
      spacing: LedgerSpacing.s16,
      runSpacing: LedgerSpacing.s8,
      children: [
        LedgerFilters(
          semanticLabel: 'Direction',
          options: const ['All', 'Money in', 'Money out'],
          value: direction,
          onChanged: (d) => setState(() => direction = d),
        ),
        LedgerFilters(
          semanticLabel: 'Account',
          options: const ['Wren Card', 'Everyday'],
          value: account,
          onChanged: (a) => setState(() => account = a),
        ),
      ],
    ),
  );
}

/// On, off, and held while the card is frozen.
Widget kitSpecimenSwitches() => kitRow([
  LedgerSwitch(value: true, semanticLabel: 'Bills', onChanged: (_) {}),
  LedgerSwitch(
    value: false,
    semanticLabel: 'Weekly summary',
    onChanged: (_) {},
  ),
  const LedgerSwitch(
    value: true,
    semanticLabel: 'Contactless',
    onChanged: null,
  ),
]);

/// The alerts, each with its switch at the end.
Widget kitSpecimenToggles() => LedgerRows(
  children: [
    for (final a in kitAlerts)
      LedgerToggleRow(
        icon: Icon(a.icon),
        title: Text(a.label),
        subtitle: Text(a.sub),
        value: a.on,
        onChanged: (_) {},
      ),
  ],
);

/// The Wren Card's monthly spending limit, on its leader to its value.
Widget kitSpecimenSettingRow() => LedgerRows(
  children: [
    LedgerSettingRow(
      icon: const Icon(LucideIcons.gauge),
      title: Text('Monthly spending limit'),
      value: Text(kitMonthlyLimit),
      subtitle: Text('Resets on the 1st'),
      onTap: () {},
    ),
  ],
);

/// Activity's search, a link to the search page.
Widget kitSpecimenSearchLink() => LedgerSearchField(
  hintText: 'Search merchants and categories',
  semanticLabel: "Search October's activity",
  onTap: () {},
);

/// The search typed: the café's name begun, with its clear.
Widget kitSpecimenSearchTyped() => KitTyped(
  kitInsightMerchant.substring(0, kitInsightMerchant.lastIndexOf(' ')),
  (controller) => LedgerSearchField(
    hintText: 'Search merchants and categories',
    semanticLabel: 'Search activity',
    controller: controller,
    onCleared: controller.clear,
  ),
);

/// The transfer's note.
Widget kitSpecimenField() => KitTyped(
  kitTransferNote,
  (controller) => LedgerField(labelText: 'Note', controller: controller),
);

/// The profile's preferences that open nothing: the month's start and the
/// currency, in the full ink.
Widget kitSpecimenSettingPlain() => const LedgerRows(
  children: [
    LedgerSettingRow(
      icon: Icon(LucideIcons.calendar1),
      title: Text('Month starts on'),
      value: Text('the 1st'),
      subtitle: Text('Budgets and Spending follow it'),
    ),
    LedgerSettingRow(
      icon: Icon(LucideIcons.circleDollarSign),
      title: Text('Currency'),
      value: Text('USD'),
      subtitle: Text('US dollar'),
    ),
  ],
);

/// The transfer's note, shown on its line, read only.
Widget kitSpecimenFieldShown() =>
    const LedgerField(labelText: 'Note', value: kitTransferNote);

/// The add sheet's amount to add, the sum alone over its chips.
Widget kitSpecimenStepperAlone() => LedgerStepper(
  value: kitAddAmount,
  labelText: 'Amount to add',
  showRings: false,
  format: (v) => KitFormat.money(v, showCents: false),
  onChanged: (_) {},
);

/// A form's estimate: typed or stepped on the field's rule.
Widget kitSpecimenStepperField() => LedgerStepper(
  size: LedgerStepperSize.field,
  labelText: 'Estimate (minutes)',
  value: 45,
  min: 5,
  max: 480,
  format: (minutes) => '$minutes minutes',
  onChanged: (_) {},
);

/// Dining out's monthly budget in the edit sheet.
Widget kitSpecimenStepper() => LedgerStepper(
  value: kitDiningBudget,
  labelText: 'Monthly budget',
  format: (v) => KitFormat.money(v, showCents: false),
  lowerLabel: 'Lower the budget',
  raiseLabel: 'Raise the budget',
  onChanged: (_) {},
);
