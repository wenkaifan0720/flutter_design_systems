# Icon button in Appliance

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/appliance.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/appliance.md) for a whole set of tools.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Add a day

```dart
import 'package:appliance_ui/appliance_ui.dart';

class AddADay extends StatefulWidget {
  const AddADay({super.key});

  @override
  State<AddADay> createState() => _AddADayState();
}

class _AddADayState extends State<AddADay> {
  int days = 7;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ApplianceIconButton(
        icon: const Icon(LucideIcons.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: Plus symbol for extending the loan.
- `semanticLabel`: Accessible name for the icon-only action.
- `onPressed`: Adds one day to the current loan period.

API: [ApplianceIconButton](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Enter or Space presses it.
- **Screen readers.** Give it a name: the name is read, never the icon.
- **Direction and type.** An icon that points along the text, such as Back, has to point the other way in right-to-left text. A plus or a bin stays as it is.
