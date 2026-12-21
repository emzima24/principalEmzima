import 'package:material_ui/material_ui.dart';

import '../models/property_model.dart';
import '../theme/onestate_theme.dart';

class PropertyCard extends StatelessWidget {
  final Property property;
  final void Function(Property property)? onAskAgent;

  const PropertyCard({super.key, required this.property, this.onAskAgent});

  String _formatPrice(num price) {
    final whole = price.round().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < whole.length; i++) {
      final remaining = whole.length - i;
      buffer.write(whole[i]);
      if (remaining > 1 && remaining % 3 == 1) buffer.write(',');
    }
    return '\$${buffer.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onAskAgent == null ? null : () => onAskAgent!(property),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE7E3EF)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  property.imageAsset,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (_, _, _) => Container(
                    color: const Color(0xFFF3F1FA),
                    child: const Center(
                      child: Icon(
                        Icons.home_work_outlined,
                        size: 48,
                        color: OnestatEcolors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.displayTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: OnestatEcolors.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${property.area} sq ft · ${property.bedrooms} bed · ${property.bathrooms} bath',
                    style: const TextStyle(
                      fontSize: 13,
                      color: OnestatEcolors.muted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _formatPrice(property.price),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: OnestatEcolors.ink,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEBF6),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Text(
                      'More info →',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF494579),
                      ),
                    ),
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
