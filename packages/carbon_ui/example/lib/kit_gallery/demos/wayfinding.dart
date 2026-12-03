import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// Breadcrumbs, pagination and the progress indicator.
Widget kitWayfindingDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Breadcrumbs, pagination and steps',
  sections: const [_Crumbs(), _Pages(), _Steps()],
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
