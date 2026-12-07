import 'package:civic_ui/civic_ui.dart';

class UpdateBoard extends StatefulWidget {
  const UpdateBoard({super.key});
  @override
  State<UpdateBoard> createState() => _UpdateBoardState();
}

class _UpdateBoardState extends State<UpdateBoard> {
  int issue = 1;
  Future<void> refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (mounted) setState(() => issue++);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      SizedBox(
        height: 150,
        child: CivicPullToRefresh(
          onRefresh: refresh,
          child: ListView(
            children: [
              CivicListRow(title: Text('Issue $issue')),
              const CivicListRow(title: Text('Board notes')),
            ],
          ),
        ),
      ),
      Align(
        child: CivicButton.secondary(
          expand: false,
          onPressed: refresh,
          child: const Text('Refresh'),
        ),
      ),
    ],
  );
}
