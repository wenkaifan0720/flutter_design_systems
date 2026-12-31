part of '../stint_minimal.dart';

/// A project's files in their folders.
class _FileTree extends StatelessWidget {
  const _FileTree(this.files, {required this.chosen, required this.onChosen});

  final List<ProjectFile> files;
  final ProjectFile chosen;
  final ValueChanged<ProjectFile> onChosen;

  static String _pathOf(ProjectFile file) =>
      '${file.folder.$1}/${file.name.$1}';

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final byPath = {for (final file in files) _pathOf(file): file};
    final folders = {for (final file in files) file.folder.$1: file.folder};
    return _Group(
      child: MinimalTreeView<String>(
        semanticLabel: w.files,
        roots: [...folders.keys],
        initiallyExpanded: [...folders.keys],
        childrenOf: (node) => [
          for (final MapEntry(key: path, value: file) in byPath.entries)
            if (file.folder.$1 == node) path,
        ],
        labelOf: (node) => w.text(byPath[node]?.name ?? folders[node]!),
        iconBuilder: (context, node, _) =>
            context.kit.sign(switch (byPath[node]) {
              final file? => fileSign(file.kind),
              null => StudioSign.folder,
            }),
        selected: _pathOf(chosen),
        onActivate: (node) {
          if (byPath[node] case final file?) onChosen(file);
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
    final t = context.minimalTheme;
    final corner = t.shapeScheme.corners.extraSmall;
    return SizedBox(
      width: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // A file with no picture shows its kind's glyph in the frame a picture
          // stands in, so the thumbnails keep one column.
          if (file.picture == null)
            AspectRatio(
              aspectRatio: 4 / 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.muted,
                  borderRadius: BorderRadius.circular(corner),
                  border: Border.all(color: t.border),
                ),
                child: Center(
                  child: Icon(
                    file.kind == AttachmentKind.document
                        ? LucideIcons.fileText
                        : LucideIcons.image,
                    size: 20,
                    color: t.mutedForeground,
                  ),
                ),
              ),
            )
          else
            MinimalMedia.photo(
              file.picture!,
              radius: corner,
              semanticLabel: context.words.text(file.name),
            ),
          if (file.uploading)
            MinimalCircularProgressIndicator(value: file.sent, size: 24),
        ],
      ),
    );
  }
}

/// A sheet: on a phone Minimal's bottom sheet; on a wider window a dialog
/// [width] wide in the middle of it.
Future<T?> _raise<T>(
  BuildContext context, {
  required Widget title,
  required WidgetBuilder builder,
  double width = MinimalLayout.controlMax + 2 * MinimalChromeMetrics.sheetPad,
}) => context.isPhone
    ? showMinimalBottomSheet<T>(context, title: title, builder: builder)
    : showMinimalDialog<T>(
        context,
        builder: (context) => SizedBox(
          width: width,
          child: MinimalBottomSheet(
            title: title,
            floating: true,
            child: builder(context),
          ),
        ),
      );

/// A task's files, one at a time: a swipe, the arrow keys or the keys
/// beside them turn to the next, and the marks under them say where it is.
/// A file there is no picture of shows what it is.
class _Viewer extends StatefulWidget {
  const _Viewer({
    required this.c,
    required this.files,
    required this.pager,
    required this.onRemove,
  });
  final StintController c;
  final List<Attachment> files;

  /// The file in view; the sheet's title follows it. The viewer disposes it.
  final RawCarouselController pager;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  RawCarouselController get pager => widget.pager;

  @override
  void dispose() {
    pager.dispose();
    super.dispose();
  }

  Widget _slide(Attachment a) {
    final theme = context.minimalTheme;
    final w = widget.c.words;
    final corner = math.min(6.0, theme.shapeScheme.corners.small);
    // The picture whole, on a frame as wide as the column, as a thumbnail
    // stands on its own: a picture of another shape leaves no strips of the
    // sheet beside it.
    return Semantics(
      label: w.text(a.name),
      image: a.picture != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.muted,
          borderRadius: BorderRadius.circular(corner),
          border: Border.all(color: theme.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(math.max(0, corner - 1)),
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
                      color: theme.mutedForeground,
                    ),
                    Text(
                      '${fileType(a)}${w.dot}${w.noPreview}',
                      style: theme.caption.copyWith(
                        color: theme.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
    final theme = context.minimalTheme;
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
          // One filled key, Close; removing is the quiet key beside it, its
          // words in the destructive colour.
          final removeKey = MinimalButton(
            variant: MinimalButtonVariant.secondary,
            style: MinimalStyle(
              foregroundColor: WidgetStatePropertyAll(theme.destructiveText),
            ),
            expand: phone,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = MinimalButton(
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
                              MinimalPageDots(
                                pageCount: controls.count,
                                page: controls.page,
                                onPageChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.caption.copyWith(
                                  color: theme.mutedForeground,
                                ),
                              ),
                          ],
                        ),
                      )
                    : MinimalCarouselView(
                        controller: pager,
                        height: math.min(box.maxWidth, width) * 3 / 4,
                        semanticLabel: w.attachments,
                        children: [for (final f in files) _slide(f)],
                      ),
              ),
              Text(
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                style: theme.caption.copyWith(color: theme.mutedForeground),
              ),
              if (phone)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: StintPair(first: removeKey, second: closeKey),
                ),
            ],
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              body,
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 8,
                children: phone ? const [] : [removeKey, closeKey],
              ),
            ],
          );
        },
      ),
    );
  }
}
