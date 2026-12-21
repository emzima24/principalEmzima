import 'package:material_ui/material_ui.dart';

import '../data/mock_faqs.dart';
import '../theme/onestate_theme.dart';

class FaqSection extends StatelessWidget {
  const FaqSection({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = mockFaqs;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Frequently asked questions',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.6,
              color: OnestatEcolors.ink,
            ),
          ),
          const SizedBox(height: 34),
          ...faqs.map(
            (f) => _FaqTile(question: f.question, answer: f.answer),
          ),
        ],
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqTile({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(vertical: 6),
        childrenPadding: const EdgeInsets.only(bottom: 22, right: 30),
        iconColor: OnestatEcolors.ink,
        collapsedIconColor: OnestatEcolors.ink,
        title: Text(
          question,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: OnestatEcolors.ink,
          ),
        ),
        children: [
          Text(
            answer,
            style: const TextStyle(
              fontSize: 16,
              color: OnestatEcolors.muted,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}