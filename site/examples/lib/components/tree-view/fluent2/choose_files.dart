import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ChooseFiles extends StatefulWidget {
  const ChooseFiles({super.key});
  @override
  State<ChooseFiles> createState() => _ChooseFilesState();
}

class _ChooseFilesState extends State<ChooseFiles> {
  Set<String> chosen = {'hut'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Fluent2Tree<String>(
        semanticLabel: 'Files to copy',
        initiallyExpanded: const {'photos'},
        selected: chosen,
        onSelectionChanged: (values) => setState(() => chosen = values),
        items: const [
          Fluent2TreeItem(
            'photos',
            'Photos',
            icon: Icon(Fluent2Icons.folder),
            children: [
              Fluent2TreeItem(
                'hut',
                'The hut.jpg',
                icon: Icon(Fluent2Icons.image),
              ),
              Fluent2TreeItem(
                'pass',
                'Over the pass.jpg',
                icon: Icon(Fluent2Icons.image),
              ),
            ],
          ),
          Fluent2TreeItem(
            'route',
            'Route.pdf',
            icon: Icon(Fluent2Icons.document),
          ),
        ],
      ),
    ),
  );
}
