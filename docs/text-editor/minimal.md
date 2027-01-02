# Text editor in Minimal

A text editor lets people write text with headings, lists and links.

**Use it** for notes, descriptions and articles that others read.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/minimal.md) for text without formats.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/minimal.md) for a comment that only names people.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Write a note

```dart
// quill may still change how it takes keys.
// ignore_for_file: experimental_member_use
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TextSelectionThemeData;
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_parts.dart' show MinimalEdgeFade;
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart';

class WriteNote extends StatefulWidget {
  const WriteNote({super.key});

  @override
  State<WriteNote> createState() => _WriteNoteState();
}

class _WriteNoteState extends State<WriteNote> {
  static const team = ['Ada Moss', 'Ben Okafor', 'Chloe Park'];

  static const letters = [
    ('Bold', LucideIcons.bold, Attribute.bold),
    ('Italic', LucideIcons.italic, Attribute.italic),
    ('Strikethrough', LucideIcons.strikethrough, Attribute.strikeThrough),
  ];
  static const lines = [
    ('Heading', LucideIcons.heading1, Attribute.h1),
    ('Subheading', LucideIcons.heading2, Attribute.h2),
    ('Bulleted list', LucideIcons.list, Attribute.ul),
    ('Numbered list', LucideIcons.listOrdered, Attribute.ol),
    ('Quote', LucideIcons.textQuote, Attribute.blockQuote),
  ];

  // Save it as jsonEncode(note.document.toDelta().toJson()).
  final note = QuillController(
    document: Document.fromJson([
      {'insert': 'Call with the printer'},
      {
        'insert': '\n',
        'attributes': {'header': 1},
      },
      {'insert': 'The cover is '},
      {
        'insert': 'two days late',
        'attributes': {'bold': true},
      },
      {'insert': '. They print the inside first.\nAsk '},
      {
        'insert': {'mention': 'Ada Moss'},
      },
      {'insert': ' for the new date'},
      {
        'insert': '\n',
        'attributes': {'list': 'bullet'},
      },
      {'insert': 'Send the corrected cover'},
      {
        'insert': '\n',
        'attributes': {'list': 'bullet'},
      },
    ]),
    selection: const TextSelection.collapsed(offset: 0),
  );
  final focusNode = FocusNode();
  final scrollController = ScrollController();
  final editorKey = GlobalKey<EditorState>();
  bool tabLeaves = false;

  @override
  void dispose() {
    note.dispose();
    focusNode.dispose();
    scrollController.dispose();
    super.dispose();
  }

  bool isOn(Attribute<Object?> format) =>
      note.getSelectionStyle().attributes[format.key]?.value == format.value;

  void toggle(Attribute<Object?> format) => note.formatSelection(
    isOn(format) ? Attribute.clone(format, null) : format,
  );

  Future<void> editLink() async {
    final link = note.getSelectionStyle().attributes[Attribute.link.key];
    var range = TextRange(start: note.selection.start, end: note.selection.end);
    if (link != null && range.isCollapsed) {
      range = getLinkRange(
        note.document.querySegmentLeafNode(range.start).leaf!,
      );
    }
    var address = '${link?.value ?? ''}';
    void save() => Navigator.of(context, rootNavigator: true).pop(true);
    final saved = await showMinimalBottomSheet<bool>(
      context,
      title: const Text('Link'),
      leading: const MinimalSheetAction.cancel(Text('Cancel')),
      trailing: MinimalSheetAction(
        const Text('Save'),
        isDefaultAction: true,
        onPressed: save,
      ),
      builder: (context) => MinimalTextFormField(
        labelText: 'Address',
        hintText: 'https://',
        helperText: 'Leave it empty for no link.',
        initialValue: address,
        autofocus: true,
        keyboardType: TextInputType.url,
        onChanged: (value) => address = value.trim(),
        onFieldSubmitted: (_) => save(),
      ),
    );
    focusNode.requestFocus();
    if (saved != true) return;
    if (range.isCollapsed) {
      range = TextRange(start: range.start, end: range.start + address.length);
      note.replaceText(
        range.start,
        0,
        address,
        TextSelection.collapsed(offset: range.end),
      );
    }
    note.formatText(
      range.start,
      range.end - range.start,
      LinkAttribute(address.isEmpty ? null : address),
    );
  }

  // In the text Tab writes a tab. Escape lets the next one leave.
  KeyEventResult? onKey(KeyEvent event, Node? node) {
    if (event is! KeyDownEvent) return null;
    final keys = HardwareKeyboard.instance;
    final isCommand = switch (defaultTargetPlatform) {
      TargetPlatform.macOS || TargetPlatform.iOS => keys.isMetaPressed,
      _ => keys.isControlPressed,
    };
    switch (event.logicalKey) {
      case LogicalKeyboardKey.escape:
        tabLeaves = true;
      case LogicalKeyboardKey.tab when tabLeaves:
        tabLeaves = false;
        keys.isShiftPressed ? focusNode.previousFocus() : focusNode.nextFocus();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.keyK when isCommand:
        editLink();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.keyF when isCommand:
        // Not quill's own search.
        return KeyEventResult.skipRemainingHandlers;
      case LogicalKeyboardKey.shiftLeft || LogicalKeyboardKey.shiftRight:
        break;
      default:
        tabLeaves = false;
    }
    return null;
  }

  // Where a part of the text is on the screen.
  Rect? rectOf(TextRange range) {
    final editor = editorKey.currentState?.renderEditor;
    if (editor == null) return null;
    final [start, end] = [
      for (final offset in [range.start, range.end])
        editor.getLocalRectForCaret(TextPosition(offset: offset)),
    ];
    return start.expandToInclude(end).shift(editor.localToGlobal(Offset.zero));
  }

  void replace(TextRange range, RawMention? mention) {
    final length = range.end - range.start;
    TextSelection cursor(int at) => TextSelection.collapsed(offset: at);
    if (mention == null) {
      note.replaceText(range.start, length, '', cursor(range.start));
      return;
    }
    final name = Embeddable('mention', mention.value);
    note
      ..replaceText(range.start, length, name, cursor(range.start + 1))
      ..replaceText(range.start + 1, 0, ' ', cursor(range.start + 2));
  }

  Widget button(String name, IconData icon, bool? on, VoidCallback onPressed) =>
      MinimalTooltip(
        message: name,
        child: MinimalIconButton(
          Icon(icon),
          semanticLabel: name,
          selected: on,
          onPressed: onPressed,
        ),
      );

  Widget toolbar({required bool onPhone}) => ListenableBuilder(
    listenable: note,
    builder: (context, _) => TextFieldTapRegion(
      child: RawToolbar(
        semanticLabel: 'Format',
        child: Row(
          children: [
            Flexible(
              child: MinimalEdgeFade(
                axis: Axis.horizontal,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    spacing: 2,
                    children: [
                      for (final (name, icon, format) in letters)
                        button(name, icon, isOn(format), () => toggle(format)),
                      button(
                        'Link',
                        LucideIcons.link,
                        QuillTextLink.isSelected(note),
                        editLink,
                      ),
                      const SizedBox(
                        height: 20,
                        child: MinimalDivider.vertical(),
                      ),
                      for (final (name, icon, format) in lines)
                        button(name, icon, isOn(format), () => toggle(format)),
                    ],
                  ),
                ),
              ),
            ),
            if (onPhone)
              button(
                'Hide the keyboard',
                LucideIcons.keyboardOff,
                null,
                focusNode.unfocus,
              ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = context.minimalTheme;
    final onPhone = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    return ListenableBuilder(
      listenable: focusNode,
      builder: (context, child) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 360),
        child: MinimalCard(
          padding: EdgeInsets.zero,
          style: focusNode.hasFocus
              ? MinimalStyle(sideColor: WidgetStatePropertyAll(theme.primary))
              : null,
          child: child!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!onPhone) ...[
            toolbar(onPhone: false),
            const MinimalDivider(space: 1),
          ],
          Expanded(child: editor(theme)),
          // Where the note fills the screen, this is right above the keyboard.
          if (onPhone) ...[
            const MinimalDivider(space: 1),
            toolbar(onPhone: true),
          ],
        ],
      ),
    );
  }

  Widget editor(MinimalThemeData theme) => MinimalMentions(
    triggers: [
      RawMentionTrigger(
        '@',
        label: 'People',
        options: [
          for (final name in team)
            RawMentionOption('@$name', title: name, value: name),
        ],
      ),
      RawMentionTrigger(
        '/',
        label: 'Insert',
        options: [
          for (final (name, _, format) in lines)
            RawMentionOption.action(
              name,
              onSelected: () => note.formatSelection(format),
            ),
        ],
      ),
    ],
    editor: RawMentionsEditor(
      changes: note,
      focusNode: focusNode,
      value: () => note.plainTextEditingValue.copyWith(
        composing: editorKey.currentState?.textEditingValue.composing,
      ),
      rectOf: rectOf,
      replace: replace,
    ),
    // quill tells a screen reader nothing, and in a browser it would get no
    // letters while one is on.
    child: ListenableBuilder(
      listenable: Listenable.merge([note, focusNode]),
      builder: (context, child) => Semantics(
        container: true,
        textField: true,
        multiline: true,
        enabled: true,
        label: 'Note',
        hint: 'Escape, then Tab leaves the text',
        value: [
          for (final part in note.document.toDelta().toList())
            switch (part.data) {
              final String text => text,
              {'mention': final String name} => '@$name',
              _ => '',
            },
        ].join().trim(),
        focused: focusNode.hasFocus,
        onFocus: focusNode.requestFocus,
        excludeSemantics: true,
        child: child,
      ),
      child: DefaultTextStyle(
        style: theme.bodyLarge.copyWith(color: theme.foreground),
        child: QuillEditor(
          controller: note,
          focusNode: focusNode,
          scrollController: scrollController,
          config: config(theme),
        ),
      ),
    ),
  );

  QuillEditorConfig config(MinimalThemeData theme) {
    final text = theme.bodyLarge.copyWith(color: theme.foreground);
    DefaultTextBlockStyle block(
      TextStyle style,
      double above, {
      BoxDecoration? decoration,
    }) => DefaultTextBlockStyle(
      style,
      HorizontalSpacing(decoration == null ? 0 : 12, 0),
      VerticalSpacing(above, 0),
      const VerticalSpacing(0, 0),
      decoration,
    );

    return QuillEditorConfig(
      editorKey: editorKey,
      placeholder: 'Write, or press / for more',
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      expands: true,
      // "- " and "1. " begin a list, and "# " a heading.
      spaceShortcutEvents: standardSpaceShorcutEvents,
      onKeyPressed: onKey,
      embedBuilders: const [_Mention()],
      linkActionPickerDelegate: (context, link, node) async =>
          LinkMenuAction.launch,
      textSelectionThemeData: TextSelectionThemeData(
        cursorColor: theme.primary,
        // quill draws it over the text.
        selectionColor: theme.primary.withValues(alpha: .2),
        selectionHandleColor: theme.primary,
      ),
      textSelectionControls: MinimalTextSelectionControls.forPlatform(
        defaultTargetPlatform,
      ),
      contextMenuBuilder: (context, editor) => MinimalTextSelectionMenu(
        anchors: editor.contextMenuAnchors,
        buttonItems: editor.contextMenuButtonItems,
      ),
      customStyles: DefaultStyles(
        paragraph: block(text, 6),
        placeHolder: block(text.copyWith(color: theme.mutedForeground), 6),
        h1: block(theme.h1, 12),
        h2: block(theme.h2, 12),
        lists: DefaultListBlockStyle(
          text,
          const HorizontalSpacing(0, 0),
          const VerticalSpacing(6, 0),
          const VerticalSpacing(0, 4),
          null,
          null,
        ),
        leading: block(text, 0),
        quote: block(
          text.copyWith(color: theme.mutedForeground),
          6,
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: theme.border, width: 2),
            ),
          ),
        ),
        link: TextStyle(
          color: theme.primaryText,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}

// A name in the text, which one Backspace deletes.
class _Mention extends EmbedBuilder {
  const _Mention();

  @override
  String get key => 'mention';

  @override
  bool get expanded => false;

  @override
  WidgetSpan buildWidgetSpan(Widget widget) => WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: widget,
  );

  @override
  String toPlainText(Embed node) => '@${node.value.data}';

  @override
  Widget build(BuildContext context, EmbedContext embed) {
    final theme = context.minimalTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.primarySubtle,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        toPlainText(embed.node),
        // It grows with the text round it.
        textScaler: TextScaler.noScaling,
        style: embed.textStyle.copyWith(color: theme.primaryText),
      ),
    );
  }
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: WriteNote()),
  ),
);
```

## Save the note

```dart
final json = jsonEncode(note.document.toDelta().toJson());
final document = Document.fromJson(jsonDecode(json) as List<Object?>);
```

## Parameters

- `triggers`: The characters that open a list, such as @, and what each list offers.
- `editor`: The text editor in `child`, such as one for formatted text; null for a field of this package.
- `child`: The text field, or a widget around it.

API: [MinimalMentions](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalMentions-class.html)

## Parameters of RawMentionsEditor

- `changes`: Notifies when the text or the cursor changes.
- `focusNode`: The focus node of the editor.
- `value`: The text without its formats, and the cursor.
- `rectOf`: Where a part of the text is, in global coordinates; null before it is laid out.
- `replace`: Puts a mention in place of a part of the text, or nothing if it is null.

API: [RawMentionsEditor](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/RawMentionsEditor-class.html)

## Shared behaviour

- **Keyboard and focus.** The buttons are one Tab stop, and the text is the next. In the text Tab writes a tab or indents a list. Escape, then Tab goes on to the next control.
- **Mentions.** A name is one piece: one Backspace deletes it.
- **On a phone.** The buttons are below the text. Where the note fills the screen, they are right above the keyboard. The last one hides the keyboard.
- **Screen readers.** They read the note, but don't say which lines are headings. flutter_quill doesn't tell them yet.
- **Japanese on a Mac.** Phrases can come twice, which is [a known fault of flutter_quill](https://github.com/singerdmx/flutter-quill/issues/2178).
- **Direction and type.** The note begins at the reading start, and grows with larger text.
