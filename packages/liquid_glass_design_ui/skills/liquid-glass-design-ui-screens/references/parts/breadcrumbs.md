# Breadcrumbs: `GlassBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`GlassTree`](tree-view.md) to show the other folders too.
- [`GlassStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`GlassBreadcrumb(…)`

- `required List<String> items`: The places, from the top to the one you are in.
- `ValueChanged<int>? onSelected`: Called with the place above that a tap or a key chooses; the places can't be chosen when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: What a screen reader calls the path.

Used with it: [`GlassButton`](icon-button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassBreadcrumb(
          items: inDrafts ? const ['Files', 'Drafts'] : const ['Files'],
          onSelected: (_) => setState(() => inDrafts = false),
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          GlassButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
