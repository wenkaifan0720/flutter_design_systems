import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class NameProject extends StatefulWidget {
  const NameProject({super.key});

  @override
  State<NameProject> createState() => _NameProjectState();
}

class _NameProjectState extends State<NameProject> {
  bool tooShort = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SizedBox(
      height: 170,
      child: GlassList(
        children: [
          GlassListSection(
            header: const Text('Project name'),
            footer: Text(
              tooShort
                  ? 'Use at least two letters.'
                  : 'For example, Field notes.',
              style: tooShort
                  ? const TextStyle(color: Color(0xFFFF3B30))
                  : null,
            ),
            children: [
              GlassTextField(
                fieldStyle: GlassTextFieldStyle.plain,
                semanticLabel: 'Project name',
                hintText: 'Name',
                onChanged: (value) =>
                    setState(() => tooShort = value.trim().length == 1),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
