import 'package:material_ui/material_ui.dart';
import '../theme/onestate_theme.dart';

class BenefitsBar extends StatelessWidget {
  const BenefitsBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: OnestatEcolors.line),
          bottom: BorderSide(color: OnestatEcolors.line),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final items = [
            (Icons.local_shipping_outlined, 'Advantages 1'),
            (Icons.payments_outlined, 'Advantages 2'),
            (Icons.verified_outlined, 'Advantages 3'),
          ];
          if (constraints.maxWidth < 700) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: items
                  .map((e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: _BenefitItem(icon: e.$1, text: e.$2),
                      ))
                  .toList(),
            );
          }
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: items.map((e) => _BenefitItem(icon: e.$1, text: e.$2)).toList(),
          );
        },
      ),
    );
  }
}

class _BenefitItem extends StatelessWidget {
  final IconData icon;
  final String text;
  const _BenefitItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 22, color: OnestatEcolors.purple),
        const SizedBox(width: 12),
        Text(text, style: const TextStyle(fontSize: 14, color: OnestatEcolors.ink)),
      ],
    );
  }
}