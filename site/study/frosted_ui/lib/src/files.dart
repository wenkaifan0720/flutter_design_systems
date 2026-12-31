part of '../stint_frosted.dart';

/// A project's files in their folders.
class _FileTree extends StatefulWidget {
  const _FileTree(this.files, {required this.onChosen});

  final List<ProjectFile> files;
  final ValueChanged<ProjectFile> onChosen;

  @override
  State<_FileTree> createState() => _FileTreeState();
}

class _FileTreeState extends State<_FileTree> {
  late final files = {
    for (final file in widget.files) '${file.folder.$1}/${file.name.$1}': file,
  };
  late final folders = {for (final file in files.values) file.folder};
  late final tree = RawTreeController<String>(
    roots: [for (final folder in folders) folder.$1],
    childrenOf: (node) => [
      for (final MapEntry(key: path, value: file) in files.entries)
        if (file.folder.$1 == node) path,
    ],
    expanded: [for (final folder in folders) folder.$1],
  );

  @override
  void dispose() {
    tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return FrostedCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: FrostedTreeView<String>(
        controller: tree,
        semanticLabel: w.files,
        labelOf: (node) => w.text(
          files[node]?.name ?? folders.firstWhere((f) => f.$1 == node),
        ),
        leadingOf: (node) => context.kit.sign(switch (files[node]) {
          final file? => fileSign(file.kind),
          null => StudioSign.folder,
        }),
        onActivate: (node) {
          if (files[node] case final file?) widget.onChosen(file);
        },
      ),
    );
  }
}

/// A file's thumbnail, and while it is on its way, how far it has got over it.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);
  final Attachment file;

  @override
  Widget build(BuildContext context) {
    final name = context.words.text(file.name);
    return SizedBox(
      width: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // A file with no picture shows its kind's glyph in the frame a
          // picture stands in, so the thumbnails keep one column.
          if (file.picture == null)
            FrostedMedia(
              seed: name,
              aspect: 4 / 3,
              radius: context.corners.extraSmall,
              label: name,
              // The glyph in dark mode's colour the media slot sets: the page's
              // own grey was dark on the media's dark ground in light mode.
              child: Center(
                child: Builder(
                  builder: (context) => Icon(
                    file.kind == AttachmentKind.document
                        ? LucideIcons.fileText
                        : LucideIcons.image,
                    size: 20,
                    color: context.frostedTheme.colorScheme.textSecondary,
                  ),
                ),
              ),
            )
          else
            FrostedMedia(
              image: file.picture,
              aspect: 4 / 3,
              radius: context.corners.extraSmall,
              label: name,
            ),
          if (file.uploading)
            FrostedCircularProgressIndicator(value: file.sent, size: 24),
        ],
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.minute,
    required this.words,
    required this.changed,
  });
  final String label;
  final int minute;
  final StintWords words;
  final ValueChanged<int> changed;
  @override
  Widget build(BuildContext context) => FrostedValueRow(
    title: Text(label),
    subtitle: largeText(context) ? Text(words.clock(minute)) : null,
    value: largeText(context) ? null : Text(words.clock(minute)),
    onPressed: () async {
      final chosen = await showFrostedTimePicker(
        context,
        initialTime: FrostedTime(hour: minute ~/ 60, minute: minute % 60),
        title: label,
      );
      if (context.mounted && chosen != null) {
        changed(chosen.hour * 60 + chosen.minute);
      }
    },
  );
}

/// A task's files, one at a time: a swipe, the arrow keys or the keys
/// beside them turn to the next, and the marks under them say where it is.
/// A file there is no picture of shows what it is.
class _Viewer extends StatefulWidget {
  const _Viewer({
    required this.c,
    required this.files,
    required this.start,
    required this.onRemove,
  });
  final StintController c;
  final List<Attachment> files;
  final int start;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final pager = RawCarouselController(initialPage: widget.start);

  @override
  void dispose() {
    pager.dispose();
    super.dispose();
  }

  Widget _slide(Attachment a) {
    final theme = context.frostedTheme;
    final w = widget.c.words;
    return Semantics(
      label: w.text(a.name),
      image: a.picture != null,
      child: AttachmentPicture(
        a,
        fit: BoxFit.contain,
        fallback: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Icon(
                a.kind == AttachmentKind.document
                    ? LucideIcons.fileText
                    : LucideIcons.image,
                size: 40,
                color: theme.colorScheme.textSecondary,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textTheme.labelSmall.copyWith(
                  color: theme.colorScheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final w = c.words;
    final files = widget.files;
    final phone = MediaQuery.sizeOf(context).width < 600;
    // The picture as large as the window leaves room for; a desktop's
    // keeps room for its keys under it, scrolling when it must.
    final width = phone
        ? viewerWidth(context, chrome: 360, inset: 96, widest: 720)
        : math.max(
            viewerWidth(context, chrome: 360, inset: 96, widest: 720),
            math.min(480.0, MediaQuery.sizeOf(context).width - 96),
          );
    final theme = context.frostedTheme;
    return ViewerKeys(
      pager: pager,
      count: widget.files.length,
      child: ListenableBuilder(
        listenable: pager,
        builder: (ctx, _) {
          final a = files[pager.page.clamp(0, files.length - 1)];
          void remove() {
            Navigator.pop(ctx);
            widget.onRemove(a);
          }

          void shut() => Navigator.pop(ctx);
          final removeKey = FrostedButton.destructive(
            expand: phone,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = FrostedButton(
            expand: phone,
            onPressed: shut,
            child: Text(w.close),
          );
          final body = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              LayoutBuilder(
                builder: (_, box) => phone
                    ? RawCarousel(
                        controller: pager,
                        itemCount: files.length,
                        semanticLabel: w.attachments,
                        itemBuilder: (_, i) => _slide(files[i]),
                        // A phone swipes; the look's dots say where it is, or, when
                        // they cannot all fit, the words do.
                        layoutBuilder: (_, viewport, controls) => Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8,
                          children: [
                            SizedBox(
                              height: math.min(box.maxWidth, width) * 3 / 4,
                              child: viewport,
                            ),
                            if (controls.count * 48 <= box.maxWidth)
                              FrostedPageDots(
                                semanticLabel: w.attachments,
                                pageCount: controls.count,
                                selectedIndex: controls.page,
                                onChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall.copyWith(
                                  color: theme.colorScheme.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      )
                    : FrostedCarouselView(
                        controller: pager,
                        // The keys beside the dots, off the picture.
                        stepsBesideDots: true,
                        height: math.min(box.maxWidth, width) * 3 / 4,
                        semanticLabel: w.attachments,
                        children: [for (final f in files) _slide(f)],
                      ),
              ),
              Text(
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                style: theme.textTheme.labelSmall.copyWith(
                  color: theme.colorScheme.textSecondary,
                ),
              ),
              if (phone)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: StintPair(first: removeKey, second: closeKey),
                ),
            ],
          );
          return FrostedDialog(
            style: FrostedStyle(
              maximumSize: WidgetStatePropertyAll(
                Size(phone ? double.infinity : width + 48, double.infinity),
              ),
            ),
            title: Text(w.text(a.name)),
            content: body,
            actions: phone ? const [] : [removeKey, closeKey],
          );
        },
      ),
    );
  }
}
