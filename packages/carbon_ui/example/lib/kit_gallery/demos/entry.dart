import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// Search, password, select and number fields.
Widget kitEntryDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Search, select and numbers',
  sections: const [_Search(), _Select()],
);

class _Search extends StatelessWidget {
  const _Search();

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Search and password',
    note: "Carbon's search with its magnifier and clear key, and the password field with its show key.",
    children: [
      CarbonSearchField(hintText: 'Search your shelf', onChanged: (_) {}),
      const CarbonPasswordField(labelText: 'Password'),
    ],
  );
}

class _Select extends StatefulWidget {
  const _Select();

  @override
  State<_Select> createState() => _SelectState();
}

class _SelectState extends State<_Select> {
  String _shelf = 'home';
  double? _copies = 1;

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Select and number input',
    note: "Carbon's select with its chevron, and the number input with its minus and plus keys.",
    children: [
      CarbonSelect<String>(
        labelText: 'Shelf',
        items: const [
          CarbonSelectItem(value: 'home', label: 'Home'),
          CarbonSelectItem(value: 'work', label: 'Work'),
          CarbonSelectItem(value: 'lent', label: 'Lent out'),
        ],
        value: _shelf,
        onChanged: (v) => setState(() => _shelf = v),
      ),
      CarbonNumberField(
        labelText: 'Copies',
        value: _copies,
        min: 1,
        max: 9,
        onChanged: (v) => setState(() => _copies = v),
      ),
    ],
  );
}
