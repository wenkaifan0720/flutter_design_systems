import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class LoadFolders extends StatefulWidget {
  const LoadFolders({super.key});
  @override
  State<LoadFolders> createState() => _LoadFoldersState();
}

class _LoadFoldersState extends State<LoadFolders> {
  final files = <String, List<String>>{};
  String? shown;

  // Here your app asks its server.
  Future<void> load(String folder) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => files[folder] = ['$folder 1.pdf', '$folder 2.pdf']);
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Fluent2Tree<String>(
        semanticLabel: 'Folders on the server',
        value: shown,
        onChanged: (file) => setState(() => shown = file),
        onLoad: load,
        items: [
          for (final folder in ['Invoices', 'Letters'])
            Fluent2TreeItem(
              folder,
              folder,
              icon: const Icon(Fluent2Icons.folder),
              loadsChildren: true,
              children: [
                for (final name in files[folder] ?? const <String>[])
                  Fluent2TreeItem(
                    name,
                    name,
                    icon: const Icon(Fluent2Icons.document),
                  ),
              ],
            ),
        ],
      ),
    ),
  );
}
