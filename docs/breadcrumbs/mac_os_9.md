# Breadcrumbs in Mac OS 9

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/mac_os_9.md) to show the other folders too.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/mac_os_9.md) for the steps of a task.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Go up to a parent folder

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9Breadcrumbs(
          crumbs: [
            MacOs9Crumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const MacOs9Crumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          MacOs9Button(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: VisitParent()),
  ),
);
```

## Parameters

- `crumbs`: The pages, the outermost first.
- `semanticLabel`: What a screen reader calls the row.

API: [MacOs9Breadcrumbs](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Breadcrumbs-class.html)

## Parameters of MacOs9Crumb

- `label`: The page's name.
- `onPressed`: Goes there.

API: [MacOs9Crumb](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Crumb-class.html)

## Shared behaviour

- **Keyboard and focus.** Each crumb that leads somewhere is a Tab stop, and Enter follows it. The page you are on is no link.
- **Screen readers.** The crumbs are read in order, from the top of the site to the page you are on.
- **Direction and type.** The trail runs from the reading start, and its separators turn with it. Where the whole trail doesn’t fit, some design systems leave out its middle or show the page above alone.
