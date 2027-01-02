import 'package:material_expressive_ui/material_expressive_ui.dart';

class Work {
  const Work(this.name, this.hours, [this.parts = const []]);

  final String name;
  final double hours;
  final List<Work> parts;
}

class OpenProjects extends StatefulWidget {
  const OpenProjects({super.key});
  @override
  State<OpenProjects> createState() => _OpenProjectsState();
}

class _OpenProjectsState extends State<OpenProjects> {
  final projects = RawDataGridController<Work>.tree(
    roots: const [
      Work('Harbour Museum', 41, [
        Work('Ship room', 26.5, [
          Work('Draw the map', 18),
          Work('Write captions', 8.5),
        ]),
        Work('Tickets', 14.5),
      ]),
      Work('Café Almeida', 12.25, [Work('Menu', 9), Work('Window', 3.25)]),
      Work('City Library', 7.5),
    ],
    childrenOf: (work) => work.parts,
    columns: [
      RawDataGridColumn.text(
        id: 'name',
        label: 'Project',
        minWidth: 200,
        valueOf: (work) => work.name,
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        width: 100,
        fractionDigits: 2,
        hasTotal: true,
        valueOf: (work) => work.hours,
      ),
    ],
  );

  @override
  void dispose() {
    projects.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480, maxHeight: 340),
    child: ExpressiveDataGrid(controller: projects, semanticLabel: 'Projects'),
  );
}
