import 'package:windows_95_ui/windows_95_ui.dart';

class DraftSections extends StatefulWidget {
  const DraftSections({super.key});
  @override
  State<DraftSections> createState() => _DraftSectionsState();
}

class _DraftSectionsState extends State<DraftSections> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Win95Tabs(
      tabs: const [
        Win95Tab(label: 'Overview'),
        Win95Tab(label: 'Activity'),
      ],
      selectedIndex: selected,
      onChanged: (index) => setState(() => selected = index),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(selected == 0 ? 'Private draft' : 'Created today'),
      ),
    ),
  );
}
