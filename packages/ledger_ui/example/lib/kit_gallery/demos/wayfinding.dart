/// The ways about the book: a breadcrumb, a register's pages, a form's
/// steps, a welcome's page marks and the command palette. Every one is
/// live.
library;

import 'package:ledger_ui/ledger_ui.dart';

import '../kit.dart';

const List<LedgerCommand> _commands = [
  LedgerCommand(label: 'New entry', group: 'Entries', shortcut: 'N'),
  LedgerCommand(label: 'Split the last entry', group: 'Entries'),
  LedgerCommand(label: 'Export October', group: 'Entries', shortcut: 'Cmd+E'),
  LedgerCommand(label: 'Go to Budgets', group: 'Places', shortcut: 'G+B'),
  LedgerCommand(label: 'Go to the Register', group: 'Places', shortcut: 'G+R'),
  LedgerCommand(label: 'Settings', group: 'Places'),
];

/// A page of a register, held while the page stands.
class _Pages extends StatefulWidget {
  const _Pages({required this.count});

  final int count;

  @override
  State<_Pages> createState() => _PagesState();
}

class _PagesState extends State<_Pages> {
  int _page = 2;

  @override
  Widget build(BuildContext context) => LedgerPagination(
    page: _page,
    pageCount: widget.count,
    onChanged: (p) => setState(() => _page = p),
  );
}

/// A form's steps, walked by its buttons.
class _Steps extends StatefulWidget {
  const _Steps();

  @override
  State<_Steps> createState() => _StepsState();
}

class _StepsState extends State<_Steps> {
  int _at = 1;
  static const _names = ['Payee', 'Amount', 'Category', 'Review'];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: LedgerSpacing.s16,
    children: [
      LedgerStepProgress(
        steps: [for (final n in _names) Text(n)],
        currentStep: _at,
      ),
      Row(
        spacing: LedgerSpacing.s12,
        children: [
          LedgerButton(
            Text('Back'),
            size: LedgerButtonSize.medium,
            onPressed: _at == 0 ? null : () => setState(() => _at--),
          ),
          LedgerButton.filled(
            Text('Next'),
            size: LedgerButtonSize.medium,
            onPressed: _at == _names.length - 1
                ? null
                : () => setState(() => _at++),
          ),
        ],
      ),
    ],
  );
}

/// A welcome's page marks, held while the page stands.
class _Dots extends StatefulWidget {
  const _Dots();

  @override
  State<_Dots> createState() => _DotsState();
}

class _DotsState extends State<_Dots> {
  int _at = 1;

  @override
  Widget build(BuildContext context) => LedgerPageDots(
    pageCount: 4,
    page: _at,
    onChanged: (i) => setState(() => _at = i),
  );
}

Widget kitWayfindingDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Ways about',
  sections: [
    kitSection(
      'Breadcrumb',
      children: [
        LedgerBreadcrumb([
          LedgerCrumb('Accounts', onTap: () {}),
          LedgerCrumb('Everyday', onTap: () {}),
          const LedgerCrumb('October'),
        ]),
        LedgerBreadcrumb([
          LedgerCrumb('Budgets', onTap: () {}),
          LedgerCrumb('Household', onTap: () {}),
          LedgerCrumb('Groceries and the corner market', onTap: () {}),
          const LedgerCrumb('Week of October 26'),
        ]),
      ],
    ),
    kitSection(
      "A register's pages",
      children: const [_Pages(count: 9), _Pages(count: 4)],
    ),
    kitSection("A form's steps", children: const [_Steps()]),
    kitSection(
      'Page marks',
      children: const [_Dots(), LedgerPageDots(pageCount: 3, page: 0)],
    ),
    kitSection('On this page', children: const [_Contents()]),
    kitSection(
      'The palette',
      children: [
        const LedgerCommandPalette(commands: _commands),
        Builder(
          builder: (context) => Align(
            alignment: AlignmentDirectional.centerStart,
            child: LedgerButton(
              Text('Open the palette'),
              size: LedgerButtonSize.medium,
              onPressed: () =>
                  LedgerCommandPalette.show(context, commands: _commands),
            ),
          ),
        ),
      ],
    ),
  ],
);

const _guide = [
  (
    'Entries',
    'Each line has a day, a name and a figure. What you have written in ink stays.',
  ),
  ('Budgets', 'Set one for what you want to see, and none for the rest.'),
  (
    'Close a month',
    'Compare the last line with your bank\'s. Then draw the double rule.',
  ),
  ('Carry over', 'What is left moves to the next page, with its sign.'),
];

/// The headings of a long page, and which of them is read.
class _Contents extends StatelessWidget {
  const _Contents();

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return SizedBox(
      height: 300,
      child: LedgerContents(
        maxPageWidth: double.infinity,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              for (final (title, text) in _guide) ...[
                RawContentsHeading(
                  label: title,
                  child: Text(title, style: t.rowTitle),
                ),
                Text(text, style: t.body),
                const SizedBox(height: 40),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
