import 'package:material_ui/material_ui.dart';

import '../theme/onestate_theme.dart';

class AiAgentFab extends StatelessWidget {
  final bool isOpen;
  final VoidCallback onToggle;
  const AiAgentFab({super.key, required this.isOpen, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onToggle,
      backgroundColor: OnestatEcolors.purple,
      tooltip: 'Open AI agent',
      child: Icon(
        isOpen ? Icons.close : Icons.support_agent,
        color: Colors.white,
      ),
    );
  }
}