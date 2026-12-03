/// Shelf's form adding a book: its title and author, its pages, its format
/// and where it stands.
library;

import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, TextCapitalization, TextInputType;
import 'package:carbon_ui/carbon_ui.dart';

import 'data.dart';
import 'messages.dart';
import 'shelf.dart';

/// The form adding a book.
class ShelfAddPage extends StatefulWidget {
  /// The form; [showErrors] opens it as if saved with nothing in it.
  const ShelfAddPage({super.key, this.showErrors = false});

  /// Whether it opens showing what is missing.
  final bool showErrors;

  @override
  State<ShelfAddPage> createState() => _ShelfAddPageState();
}

class _ShelfAddPageState extends State<ShelfAddPage> {
  final _title = TextEditingController();
  final _author = TextEditingController();
  final _pages = TextEditingController();
  String _format = 'Paper';
  ShelfStatus _status = ShelfStatus.toRead;
  bool _lent = false;
  late bool _tried = widget.showErrors;
  int _made = 0;

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _pages.dispose();
    super.dispose();
  }

  ShelfLocalizations get _words => ShelfLocalizations.of(context);

  String? get _titleError =>
      _tried && _title.text.trim().isEmpty ? _words.titleMissing : null;

  String? get _pagesError {
    if (!_tried) return null;
    final n = int.tryParse(_pages.text);
    return n == null || n <= 0 ? _words.pagesMissing : null;
  }

  void _save() {
    setState(() => _tried = true);
    if (_titleError != null || _pagesError != null) return;
    final frame = ShelfFrame.of(context);
    frame.addBook(
      ShelfBook(
        id: 'new-${++_made}-${_title.text.hashCode}',
        title: _title.text.trim(),
        author: _author.text.trim().isEmpty
            ? _words.unknownAuthor
            : _author.text.trim(),
        status: _status,
        pages: int.parse(_pages.text),
        format: _format,
      ),
    );
    final added = _words.addedToShelf;
    Navigator.of(context).maybePop();
    showCarbonToast(frame.context, added);
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: CarbonSpacing.spacing06);
    final l10n = _words;
    return ShelfPage(
      title: l10n.addBook,
      maxWidth: 560,
      footer: Wrap(
        alignment: WrapAlignment.end,
        spacing: CarbonSpacing.spacing04,
        runSpacing: CarbonSpacing.spacing03,
        children: [
          CarbonButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(l10n.cancel),
          ),
          CarbonButton.primary(onPressed: _save, child: Text(l10n.saveBook)),
        ],
      ),
      children: [
        CarbonTextField(
          labelText: l10n.title,
          controller: _title,
          errorText: _titleError,
          // An example, never mistaken for a title typed in.
          hintText: l10n.titleHint,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
        ),
        gap,
        CarbonTextField(
          labelText: l10n.author,
          controller: _author,
          helperText: l10n.authorNote,
          textCapitalization: TextCapitalization.words,
        ),
        gap,
        CarbonTextField(
          labelText: l10n.pages,
          controller: _pages,
          errorText: _pagesError,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() {}),
        ),
        gap,
        CarbonField(
          labelText: l10n.formatLabel,
          child: CarbonRadioGroup<String>(
            semanticLabel: l10n.formatLabel,
            direction: Axis.horizontal,
            options: const ['Paper', 'Ebook', 'Audio'],
            groupValue: _format,
            labelOf: l10n.format,
            onChanged: (v) => setState(() => _format = v),
          ),
        ),
        gap,
        CarbonField(
          labelText: l10n.whereItStands,
          child: CarbonSegmentedButton<ShelfStatus>(
            semanticLabel: l10n.whereItStands,
            segments: [
              for (final s in [
                ShelfStatus.toRead,
                ShelfStatus.reading,
                ShelfStatus.finished,
              ])
                CarbonSegment(value: s, label: l10n.status(s)),
            ],
            selected: {_status},
            onSelectionChanged: (s) => setState(() => _status = s.first),
          ),
        ),
        gap,
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: CarbonCheckbox(
            value: _lent,
            onChanged: (v) => setState(() => _lent = v!),
            label: Text(l10n.lentToAFriend),
          ),
        ),
      ],
    );
  }
}
