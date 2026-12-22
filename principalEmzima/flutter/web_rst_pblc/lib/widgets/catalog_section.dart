import 'package:material_ui/material_ui.dart';

import '../models/property_model.dart';
import '../services/property_service.dart';
import '../theme/onestate_theme.dart';
import 'property_card.dart';

class CatalogSection extends StatelessWidget {
  final void Function(Property property)? onAskAgent;

  const CatalogSection({
    super.key,
    this.onAskAgent,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width > 1000 ? 4 : (width > 700 ? 3 : 2);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Our selection',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w700,
                letterSpacing: -1.6,
                color: OnestatEcolors.ink,
              ),
            ),
            const SizedBox(height: 34),
            FutureBuilder<List<Property>>(
              future: PropertyService.getProperties(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'No se pudieron cargar las propiedades.',
                        style: TextStyle(color: OnestatEcolors.muted),
                      ),
                    ),
                  );
                }
                final properties = snapshot.data ?? const <Property>[];
                if (properties.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'No hay propiedades disponibles.',
                        style: TextStyle(color: OnestatEcolors.muted),
                      ),
                    ),
                  );
                }
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: properties.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: width <= 600 ? 12 : 20,
                    mainAxisSpacing: width <= 600 ? 12 : 20,
                    mainAxisExtent: 360, // altura fija de la tarjeta
                    // childAspectRatio: 0.52,
                  ),
                  itemBuilder: (_, i) => PropertyCard(
                    property: properties[i],
                    onAskAgent: onAskAgent,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}