import 'package:material_ui/material_ui.dart';

import '../theme/onestate_theme.dart';

class AiAgentPanel extends StatefulWidget {
  final String? initialMessage;
  const AiAgentPanel({super.key, this.initialMessage});

  @override
  State<AiAgentPanel> createState() => _AiAgentPanelState();
}

class _AiAgentPanelState extends State<AiAgentPanel> {
  final _controller = TextEditingController();
  final _messages = <String>[
    'Hi! I am your OnEstate advisor. How can I help you today?',
  ];

  @override
  void initState() {
    super.initState();
    final msg = widget.initialMessage;
    if (msg != null && msg.isNotEmpty) {
      _messages.add(msg);
      _messages.add('Great! Let me check availability for you.');
    }
  }

  @override
  void didUpdateWidget(covariant AiAgentPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialMessage != oldWidget.initialMessage &&
        widget.initialMessage != null &&
        widget.initialMessage!.isNotEmpty) {
      setState(() {
        _messages.add(widget.initialMessage!);
        _messages.add('Great! Let me check availability for you.');
      });
    }
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(text);
      _messages.add('Thanks! An agent will follow up shortly.');
      _controller.clear();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final panelWidth = width < 400 ? width - 48 : 320.0;

    return Material(
      elevation: 12,
      borderRadius: BorderRadius.circular(20),
      color: Colors.white,
      child: SizedBox(
        width: panelWidth,
        height: 420,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: OnestatEcolors.purple,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.support_agent, color: Colors.white),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'OnEstate Advisor',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Align(
                    alignment: i.isEven
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: i.isEven
                            ? const Color(0xFFF3F1FA)
                            : OnestatEcolors.purple,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        _messages[i],
                        style: TextStyle(
                          fontSize: 13,
                          color: i.isEven ? OnestatEcolors.ink : Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Write a message...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _send,
                    icon: const Icon(Icons.send, color: OnestatEcolors.purple),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
