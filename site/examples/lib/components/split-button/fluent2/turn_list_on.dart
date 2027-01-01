import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class TurnListOn extends StatefulWidget {
  const TurnListOn({super.key});

  @override
  State<TurnListOn> createState() => _TurnListOnState();
}

class _TurnListOnState extends State<TurnListOn> {
  static const kinds = {
    'Bullets': Fluent2Icons.textBulletListLtr,
    'Tasks': Fluent2Icons.taskListLtr,
  };

  String kind = 'Bullets';
  bool isOn = true;

  @override
  Widget build(BuildContext context) => Fluent2SplitButton(
    icon: Fluent2Icon(kinds[kind]!),
    selected: isOn,
    onPressed: () => setState(() => isOn = !isOn),
    menuLabel: 'Kind of list',
    actions: [
      for (final MapEntry(key: name, value: icon) in kinds.entries)
        Fluent2SplitAction(
          name,
          icon: Fluent2Icon(icon),
          onPressed: () => setState(() {
            kind = name;
            isOn = true;
          }),
        ),
    ],
    child: Text(kind),
  );
}
