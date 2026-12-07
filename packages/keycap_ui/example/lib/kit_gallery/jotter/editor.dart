/// Jotter's editor: the note on the floor of a well, a row of formatting
/// keys over it (at a phone's foot, under the thumb), its word count.
library;

import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'data.dart';
import 'jotter.dart';
import 'share.dart';

/// The editor pushed over a place, below 1024 wide.
class JotterEditorPage extends StatelessWidget {
  /// The editor for note [noteId].
  const JotterEditorPage({super.key, required this.noteId});

  /// The note.
  final String noteId;

  @override
  Widget build(BuildContext context) => _Editor(noteId: noteId, pane: false);
}

/// The editor beside the notes list, from 1024 wide.
class JotterEditorPane extends StatelessWidget {
  /// The editor for note [noteId].
  const JotterEditorPane({super.key, required this.noteId});

  /// The note.
  final String noteId;

  @override
  Widget build(BuildContext context) => _Editor(noteId: noteId, pane: true);
}

class _Editor extends StatefulWidget {
  const _Editor({required this.noteId, required this.pane});

  final String noteId;
  final bool pane;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final JotterNote _start = JotterFrame.of(context).note(widget.noteId);
  late final _title = TextEditingController(text: _start.title);
  late final _body = TextEditingController(text: _start.body);
  final _focus = FocusNode(debugLabel: 'note');
  final _on = <String>{};

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _save() {
    JotterFrame.of(context)
        .rewrite(widget.noteId, title: _title.text, body: _body.text);
    setState(() {});
  }

  int get _words => '${_title.text} ${_body.text}'
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .length;

  @override
  Widget build(BuildContext context) {
    final theme = context.keycapTheme;
    final c = theme.colors;
    final frame = JotterFrame.of(context);
    final note = frame.notes.where((n) => n.id == widget.noteId).firstOrNull;
    if (note == null) return const SizedBox();
    final folder = jotterFolder(note.folder);
    final width = MediaQuery.sizeOf(context).width;
    final phone = width < 600;
    const bar = WidgetStatePropertyAll(Size.square(KeycapAppBar.keySide));
    final actions = [
      KeycapIconButton(
        icon: const Icon(LucideIcons.share2),
        semanticLabel: 'Share and export',
        onPressed: () => showJotterShare(context, note.id),
        style: const KeycapStyle(minimumSize: bar),
      ),
      KeycapIconButton(
        icon: const Icon(LucideIcons.folderInput),
        semanticLabel: 'Move to folder',
        onPressed: () => frame.askMove(context, note.id),
        style: const KeycapStyle(minimumSize: bar),
      ),
      KeycapIconButton(
        icon: const Icon(LucideIcons.trash2),
        semanticLabel: 'Delete note',
        onPressed: () => frame.askDelete(context, note.id),
        style: KeycapStyle(
          minimumSize: bar,
          foregroundColor: WidgetStatePropertyAll(c.dangerText),
        ),
      ),
    ];
    final keys = <({String id, IconData icon, String label})>[
      (id: 'bold', icon: LucideIcons.bold, label: 'Bold'),
      (id: 'italic', icon: LucideIcons.italic, label: 'Italic'),
      (id: 'heading', icon: LucideIcons.heading, label: 'Heading'),
      (id: 'list', icon: LucideIcons.list, label: 'Bulleted list'),
      (id: 'checklist', icon: LucideIcons.listChecks, label: 'Checklist'),
      (id: 'quote', icon: LucideIcons.quote, label: 'Quote'),
    ];
    Widget key(({String id, IconData icon, String label}) k) =>
        KeycapIconButton(
          icon: Icon(k.icon),
          semanticLabel: k.label,
          isSelected: _on.contains(k.id),
          onPressed: () => setState(() {
            if (!_on.remove(k.id)) _on.add(k.id);
          }),
        );
    final count = Text('$_words words · Saved', style: theme.textTheme.figure);
    final formatRow = KeycapToolbar(
      semanticLabel: 'Formatting',
      trailing: count,
      children: [for (final k in keys) key(k)],
    );
    final size = switch (JotterPrefs.of(context).textSize) {
      'Small' => 15.0,
      'Large' => 18.0,
      _ => 16.0,
    };
    final words = theme.textTheme.body.copyWith(fontSize: size, height: 1.6);
    final well = Focus(
      focusNode: _focus,
      skipTraversal: true,
      canRequestFocus: false,
      child: KeycapWell(
        page: true,
        borderColor: _focus.hasFocus ? c.focus.withValues(alpha: 0.6) : null,
        borderWidth: 1,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The title's line takes a finger's 44 high.
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: _PlainText(
                controller: _title,
                onChanged: (_) => _save(),
                style: theme.textTheme.title,
                hint: 'Title',
                textInputAction: TextInputAction.next,
              ),
            ),
            const SizedBox(height: KeycapSpacing.tight),
            // The page of the notebook reaches the foot of the window and
            // scrolls its own words.
            Expanded(
              child: _PlainText(
                controller: _body,
                onChanged: (_) => _save(),
                style: words,
                hint: 'Start writing',
                expands: true,
              ),
            ),
          ],
        ),
      ),
    );

    final meta = Text(
      '${folder.name} · ${note.edited}',
      style: theme.textTheme.secondary,
    );
    return KeycapScreen(
      topBar: KeycapAppBar(
        title: Text(note.title.isEmpty ? 'New note' : folder.name),
        onBack: widget.pane ? null : () => Navigator.of(context).maybePop(),
        actions: actions,
      ),
      maxWidth: KeycapMetrics.readingWidth + 80,
      scroll: false,
      footer: phone ? formatRow : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!phone) ...[
            formatRow,
            const SizedBox(height: KeycapSpacing.regular),
          ],
          Expanded(child: well),
          const SizedBox(height: KeycapSpacing.medium),
          // The count stands at the line's end, or under the folder and
          // time when both don't fit (a large text size).
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: KeycapSpacing.medium,
            runSpacing: KeycapSpacing.tight,
            children: [meta, if (phone) count],
          ),
        ],
      ),
    );
  }
}

/// Words written straight on the floor of the page's well, which is their
/// frame: a caret in the accent, a selection (a tap puts the caret, a double
/// tap takes a word, a drag takes a run, the keys do the rest), and [hint]
/// while it is empty.
class _PlainText extends StatefulWidget {
  const _PlainText({
    required this.controller,
    required this.onChanged,
    required this.style,
    required this.hint,
    this.textInputAction,
    this.expands = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final TextStyle style;
  final String hint;
  final TextInputAction? textInputAction;

  /// Whether it fills its height, scrolling its words.
  final bool expands;

  @override
  State<_PlainText> createState() => _PlainTextState();
}

class _PlainTextState extends State<_PlainText>
    implements TextSelectionGestureDetectorBuilderDelegate {
  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => true;

  late final _gestures = TextSelectionGestureDetectorBuilder(delegate: this);
  final _node = FocusNode(debugLabel: 'words');

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.keycapTheme.colors;
    final editable = EditableText(
      key: editableTextKey,
      controller: widget.controller,
      focusNode: _node,
      style: widget.style,
      cursorColor: c.accent.top,
      cursorWidth: 2,
      backgroundCursorColor: c.textMuted,
      selectionColor: c.accent.top.withValues(alpha: 0.28),
      maxLines: null,
      expands: widget.expands,
      keyboardType: TextInputType.multiline,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      rendererIgnoresPointer: true,
    );
    return Semantics(
      hint: widget.hint,
      child: MouseRegion(
        cursor: SystemMouseCursors.text,
        child: _gestures.buildGestureDetector(
          behavior: HitTestBehavior.translucent,
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.controller,
            builder: (context, value, editable) => Stack(
              fit: widget.expands ? StackFit.expand : StackFit.loose,
              children: [
                if (value.text.isEmpty)
                  ExcludeSemantics(
                    child: Text(
                      widget.hint,
                      style: widget.style.copyWith(color: c.textMuted),
                    ),
                  ),
                editable!,
              ],
            ),
            child: editable,
          ),
        ),
      ),
    );
  }
}
