import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelBreadcrumb(
          crumbs: [
            PixelCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const PixelCrumb(label: 'Drafts'),
          ],
        ),
        const PixelGapY(6),
        if (inDrafts)
          const Text('Drafts folder')
        else
          PixelButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
