# Breadcrumbs in Windows 95

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/windows_95.md) to show the other folders too.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/windows_95.md) for the steps of a task.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Go up to a parent folder

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class VisitParent extends StatefulWidget {
  const VisitParent({super.key});
  @override
  State<VisitParent> createState() => _VisitParentState();
}

class _VisitParentState extends State<VisitParent> {
  bool inDrafts = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 460),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Win95Breadcrumbs(
          crumbs: [
            Win95Crumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const Win95Crumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          Win95Button(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: VisitParent()),
  ),
);
```

## Parameters

- `crumbs`: The pages, the outermost first.
- `semanticLabel`: What a screen reader calls the row.

API: [Win95Breadcrumbs](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Breadcrumbs-class.html)

## Parameters of Win95Crumb

- `label`: The page's name.
- `onPressed`: Goes there.

API: [Win95Crumb](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Crumb-class.html)

## Shared behaviour

- **Keyboard and focus.** Each crumb that leads somewhere is a Tab stop, and Enter follows it. The page you are on is no link.
- **Screen readers.** The crumbs are read in order, from the top of the site to the page you are on.
- **Direction and type.** The trail runs from the reading start, and its separators turn with it. Where the whole trail doesn’t fit, some design systems leave out its middle or show the page above alone.
