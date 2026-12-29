# Breadcrumbs in Retro Desktop

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/retro_desktop.md) to show the other folders too.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/retro_desktop.md) for the steps of a task.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Go up to a parent folder

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopBreadcrumb(
            items: [
              RetroDesktopBreadcrumbItem(
                'Files',
                onPressed: inDrafts
                    ? () => setState(() => inDrafts = false)
                    : null,
              ),
              if (inDrafts) const RetroDesktopBreadcrumbItem('Drafts'),
            ],
          ),
          const SizedBox(height: 12),
          if (inDrafts)
            const Text('Drafts folder')
          else
            RetroDesktopButton(
              Text('Open Drafts'),
              onPressed: () => setState(() => inDrafts = true),
            ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: VisitParent()),
  ),
);
```

## Parameters

- `items`: Path from the outermost folder to the current location.

API: [RetroDesktopBreadcrumb](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopBreadcrumb-class.html)

## Shared behaviour

- **Keyboard and focus.** Each crumb that leads somewhere is a Tab stop, and Enter follows it. The page you are on is no link.
- **Screen readers.** The crumbs are read in order, from the top of the site to the page you are on.
- **Direction and type.** The trail runs from the reading start, and its separators turn with it. Where the whole trail doesn’t fit, some design systems leave out its middle or show the page above alone.
