import 'package:streamline_ui/streamline_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});

  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  static const options = ['Work', 'Home', 'Travel'];
  Set<String> labels = {'Work'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StreamlineMultiSelect<String>(
          label: 'Labels',
          hintText: 'No labels',
          items: [
            for (final o in options) StreamlineSelectItem(value: o, label: o),
          ],
          values: labels,
          onChanged: (next) => setState(() => labels = next),
        ),
        const SizedBox(height: 12),
        Text(
          labels.isEmpty
              ? 'No labels'
              : 'Draft labels: ${options.where(labels.contains).join(', ')}',
        ),
      ],
    ),
  );
}
