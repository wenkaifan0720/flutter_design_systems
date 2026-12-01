/// Add book: a form whose fields say what is missing, a shelf to choose,
/// a loan and a reminder. Keeps a readable single form column across all
/// widths with its action keys at the column's end on wider screens.
library;

import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import 'shelf.dart';

/// The form for a new book.
class AddBookPage extends StatefulWidget {
  /// The form.
  const AddBookPage({super.key});

  @override
  State<AddBookPage> createState() => _AddBookPageState();
}

class _AddBookPageState extends State<AddBookPage> {
  final title = TextEditingController();
  final author = TextEditingController(text: 'Ursula K. Le Guin');
  bool _authorEdited = false;
  DateTime? started = DateTime(2026, 11, 26);
  DateTime? due = DateTime(2026, 12, 10);
  late bool showErrors = ShelfFrame.of(context).addShowsErrors;
  String shelf = 'fiction';
  bool borrowed = true;
  bool remind = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_authorEdited) {
      final wanted = ShelfLocalizations.of(context).defaultAuthor;
      if (author.text != wanted) author.text = wanted;
    }
  }

  @override
  void dispose() {
    title.dispose();
    author.dispose();
    super.dispose();
  }

  void _save() {
    if (title.text.trim().isEmpty) {
      setState(() => showErrors = true);
      return;
    }
    final l10n = ShelfLocalizations.of(context);
    showCyberdeckToast(context, Text(l10n.savedToast(title.text.trim())));
    setState(() {
      showErrors = false;
      title.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ShelfLocalizations.of(context);
    final wide =
        MediaQuery.sizeOf(context).width >= CyberdeckMetrics.tabletWidth;
    final cancel = CyberdeckButton(
      onPressed: () => setState(() {
        showErrors = false;
        title.clear();
      }),
      child: Text(l10n.cancel),
    );
    final save = CyberdeckButton.primary(
      onPressed: _save,
      child: Text(l10n.saveBook),
    );
    return ShelfPage(
      title: l10n.addBookTitle,
      // On a phone the two share the foot's width; wider, they stand at its
      // end.
      footer: wide
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                cancel,
                const SizedBox(width: CyberdeckSpacing.small),
                save,
              ],
            )
          : Row(
              children: [
                Expanded(child: cancel),
                const SizedBox(width: CyberdeckSpacing.small),
                Expanded(child: save),
              ],
            ),
      children: [
        CyberdeckTextField(
          labelText: l10n.fieldTitle,
          controller: title,
          errorText: showErrors && title.text.trim().isEmpty
              ? l10n.errorTitleRequired
              : null,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: CyberdeckSpacing.regular),
        CyberdeckTextField(
          labelText: l10n.fieldAuthor,
          controller: author,
          onChanged: (_) => _authorEdited = true,
        ),
        const SizedBox(height: CyberdeckSpacing.regular),
        CyberdeckFieldLabel(Text(l10n.specShelf)),
        CyberdeckSegmentedButton<String>(
          segments: [
            CyberdeckSegment(
              value: 'fiction',
              label: Text(l10n.shelfName('fiction')),
            ),
            CyberdeckSegment(
              value: 'essays',
              label: Text(l10n.shelfName('essays')),
            ),
            CyberdeckSegment(
              value: 'poetry',
              label: Text(l10n.shelfName('poetry')),
            ),
          ],
          value: shelf,
          semanticLabel: l10n.specShelf,
          onChanged: (v) => setState(() => shelf = v),
        ),
        const SizedBox(height: CyberdeckSpacing.regular),
        CyberdeckDatePicker(
          labelText: l10n.specStarted,
          value: started,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onChanged: (d) => setState(() => started = d),
        ),
        const SizedBox(height: CyberdeckSpacing.small),
        CyberdeckCheckboxListTile(
          title: Text(l10n.borrowedFromLibrary),
          value: borrowed,
          onChanged: (v) => setState(() => borrowed = v!),
        ),
        CyberdeckSwitchListTile(
          title: Text(l10n.remindBeforeDue),
          value: remind && borrowed,
          onChanged: borrowed ? (v) => setState(() => remind = v) : null,
        ),
        const SizedBox(height: CyberdeckSpacing.small),
        CyberdeckDatePicker(
          labelText: l10n.fieldDueBack,
          value: due,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onChanged: borrowed ? (d) => setState(() => due = d) : null,
        ),
      ],
    );
  }
}
