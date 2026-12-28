# Breadcrumbs in Adobe Spectrum

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/spectrum.md) to show the other folders too.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/spectrum.md) for the steps of a task.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Go up to a parent folder

Where the path has no room, the first steps go into a menu behind a folder.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumBreadcrumbs(
          crumbs: [
            SpectrumCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const SpectrumCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          SpectrumButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: VisitParent()),
  ),
);
```

## Parameters

- `crumbs`: The path from the top level to the current page. Each `SpectrumCrumb` has a label; a parent also has `onPressed`.
- `semanticLabel`: The name of the path, for a screen reader.
- `size`: Medium or large.

API: [SpectrumBreadcrumbs](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumBreadcrumbs-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to an ancestor and activate it. Once at Files, use Open Drafts to return.
- **Screen readers.** Read the path in order, then inspect which crumbs are links and which identify the current location.
- **Direction and type.** Compare the order and separators in RTL. At 200% text, try both the full trail and its shorter parent view.
