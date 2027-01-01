import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// Breadcrumbs, pagination, the progress indicator and the contents of a page.
Widget kitWayfindingDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Breadcrumbs, pagination and steps',
  sections: const [_Crumbs(), _Pages(), _Steps(), _Contents()],
);

class _Crumbs extends StatelessWidget {
  const _Crumbs();

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Breadcrumb',
    children: [
      CarbonBreadcrumb(
        crumbs: [
          CarbonCrumb(label: 'Library', onPressed: () {}),
          CarbonCrumb(label: 'Fiction', onPressed: () {}),
          const CarbonCrumb(label: 'The Salt Orchard'),
        ],
      ),
    ],
  );
}

class _Pages extends StatefulWidget {
  const _Pages();

  @override
  State<_Pages> createState() => _PagesState();
}

class _PagesState extends State<_Pages> {
  int _page = 2;

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Pagination',
    children: [
      CarbonPagination(
        page: _page,
        pageCount: 12,
        onPageChanged: (p) => setState(() => _page = p),
      ),
    ],
  );
}

class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Progress indicator',
    note: "Carbon's progress indicator: done steps ticked, the current one in the interactive blue.",
    children: [
      CarbonStepProgress(
        steps: [Text('Book'), Text('Pace'), Text('Reminders')],
        currentStep: 1,
      ),
    ],
  );
}

const _rules = [
  (
    'Opening hours',
    'From nine to seven, and on Saturdays to one. The box by the door takes '
        'books at night too.',
  ),
  (
    'Loans',
    'Eight books for four weeks. A film or a game is yours for one. You can '
        'keep a book for longer as long as nobody waits for it.',
  ),
  (
    'Late books',
    'We write two days before a book is due. After that it is ten cents a day, '
        'and never more than the price of the book.',
  ),
  (
    'Rooms',
    'The two rooms under the roof are free for groups of up to eight. Ask at '
        'the desk, or book one from your account.',
  ),
];

class _Contents extends StatelessWidget {
  const _Contents();

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Table of contents',
    note: 'Where you are on a long page, and the way to the rest of it.',
    children: [
      SizedBox(
        height: 300,
        child: CarbonTableOfContents(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (final (title, text) in _rules) ...[
                  RawContentsHeading(
                    label: title,
                    child: Text(
                      title,
                      style: context.carbonTheme.textTheme.heading02,
                    ),
                  ),
                  Text(text),
                  const SizedBox(height: 40),
                ],
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
