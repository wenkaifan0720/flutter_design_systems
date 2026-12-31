part of '../stint_gloss.dart';

/// A project's files under the names of their folders, the [chosen] one marked.
class _Folders extends StatelessWidget {
  const _Folders(this.files, {required this.chosen, required this.onChosen});

  final List<ProjectFile> files;
  final ProjectFile chosen;
  final ValueChanged<ProjectFile> onChosen;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: GlossSpacing.regular,
      children: [
        for (final folder in {for (final file in files) file.folder})
          kit.list(
            context,
            title: w.text(folder),
            rows: [
              for (final file in files)
                if (file.folder == folder)
                  kit.row(
                    context,
                    leading: kit.sign(
                      fileSign(file.kind),
                      size: 20,
                      color: context.glossTheme.colors.textSecondary,
                    ),
                    title: w.text(file.name),
                    facts: [
                      crew.shortName(file.who),
                      crew.stamp(file.at),
                    ].join(w.dot),
                    selected: file == chosen,
                    opensHere: true,
                    onPressed: () => onChosen(file),
                  ),
            ],
          ),
      ],
    );
  }
}

/// A file's thumbnail, and while it is on its way, how far it has got over it.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);

  final Attachment file;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme;
    return SizedBox(
      width: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // A file with no picture shows its kind's sign in the frame a picture
          // stands in, so the thumbnails keep one column.
          AspectRatio(
            aspectRatio: 4 / 3,
            child: GlossSurface(
              decoration: GlossSurfaceDecoration.well(
                t.colors,
                radius: t.corner(7),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(t.corner(7)),
                child: AttachmentPicture(
                  file,
                  fallback: Center(
                    child: Icon(
                      file.kind == AttachmentKind.document
                          ? LucideIcons.fileText
                          : LucideIcons.image,
                      size: 20,
                      color: t.colors.jadeText,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (file.uploading)
            GlossProgressBar(
              value: file.sent,
              height: 9,
              semanticLabel: context.words.uploading(file.sent),
            ),
        ],
      ),
    );
  }
}

/// A task's files, one at a time: a phone swipes from one to the next, the keys
/// beside them turn a desktop's.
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
    final theme = GlossTheme.of(context);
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
                color: theme.colors.textSecondary,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textTheme.secondary,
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
    final theme = GlossTheme.of(context);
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
          final removeKey = GlossButton(
            isDestructiveAction: true,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = GlossButton.filled(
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
                              GlossPageDots(
                                pageCount: controls.count,
                                page: controls.page,
                                onPageChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.secondary,
                              ),
                          ],
                        ),
                      )
                    : GlossCarousel(
                        controller: pager,
                        itemCount: files.length,
                        aspectRatio: 4 / 3,
                        semanticLabel: w.attachments,
                        itemBuilder: (_, i) => _slide(files[i]),
                      ),
              ),
              Text(
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                style: theme.textTheme.secondary,
              ),
              if (phone)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: StintPair(first: removeKey, second: closeKey),
                ),
            ],
          );
          return GlossDialog(
            style: RawStyle(
              maximumSize: WidgetStatePropertyAll(
                Size(phone ? double.infinity : width + 48, double.infinity),
              ),
            ),
            title: Text(w.text(a.name)),
            content: body,
            actions: phone
                ? const []
                : [
                    GlossDialogAction(
                      label: Text(w.removeFile),
                      isDestructiveAction: true,
                      onPressed: remove,
                    ),
                    GlossDialogAction(
                      label: Text(w.close),
                      isDefaultAction: true,
                      onPressed: shut,
                    ),
                  ],
          );
        },
      ),
    );
  }
}
