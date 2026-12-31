# Navigation drawer in Ant Design

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/ant.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/ant.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/ant.md) for folders within folders.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Choose from a sidebar

Give it to the `sider` of an `AntLayout`, which shows it in a wide window.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  String selected = 'Home';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AntSider(
          child: AntMenu<String>(
            value: selected,
            onChanged: (next) => setState(() => selected = next),
            items: const [
              AntMenuItem(
                value: 'Home',
                label: 'Home',
                icon: AntIcon(AntIcons.homeOutlined),
              ),
              AntMenuItem(
                value: 'Search',
                label: 'Search',
                icon: AntIcon(AntIcons.searchOutlined),
              ),
            ],
          ),
        ),
        Expanded(child: Center(child: Text('$selected page'))),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `child`: The menu.
- `collapsed`: Whether it has the `collapsedWidth`.
- `onCollapsed`: Called with the new value for `collapsed` when the button at the bottom is pressed; null shows no button.
- `width`: The width.
- `dark`: Whether it has white text on `AntColors.sider`, also in light mode, or with false dark text on `AntColors.container`.
- `header`: What is above the menu and doesn't scroll, such as the logo.
- `footer`: What is below the menu and doesn't scroll.

API: [AntSider](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSider-class.html)

## Parameters of AntMenu

- `items`: The items, in order.
- `value`: The value of the selected item; null for none.
- `onChanged`: Called with the value of the pressed item; null disables the items.
- `mode`: Whether it is at the side or at the top.
- `collapsed`: Whether only the icons are shown, in a column 80 wide.
- `dark`: Whether it has white text on a dark background.
- `initiallyOpen`: The values of the submenus that are open at first; when null, those with `value` in them.

API: [AntMenu](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** A drawer that opens over the page takes the focus, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The drawer stands at the reading start, on the right in right-to-left text.
