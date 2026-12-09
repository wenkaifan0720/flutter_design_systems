import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class AddADay extends StatefulWidget {
  const AddADay({super.key});

  @override
  State<AddADay> createState() => _AddADayState();
}

class _AddADayState extends State<AddADay> {
  int days = 7;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopIconButton(
          Icon(RetroDesktopGlyphs.plus),
          semanticLabel: 'Add a day',
          onPressed: () => setState(() => days++),
        ),
        const SizedBox(height: 12),
        Text('Loan period: $days days'),
      ],
    ),
  );
}
