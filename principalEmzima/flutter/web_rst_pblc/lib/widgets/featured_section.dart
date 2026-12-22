import 'package:material_ui/material_ui.dart';

import '../theme/onestate_theme.dart';

class FeaturedSection extends StatelessWidget {
  final VoidCallback? onListingsTap;
  const FeaturedSection({super.key, this.onListingsTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 700;
          final image = ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              'assets/images/featured_property.webp',
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Container(
                height: 320,
                color: const Color(0xFFE5DDEB),
                child: const Center(
                  child: Icon(
                    Icons.image,
                    size: 64,
                    color: OnestatEcolors.purple,
                  ),
                ),
              ),
            ),
          );
          final copy = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '2nd Main message',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.6,
                  color: OnestatEcolors.ink,
                ),
              ),
              const SizedBox(height: 23),
              const Text(
                '2nd Secondary message',
                style: TextStyle(
                  fontSize: 17,
                  color: OnestatEcolors.muted,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: const [
                  Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: OnestatEcolors.purple,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'Guaranteed quality',
                    style: TextStyle(
                      fontSize: 13,
                      color: OnestatEcolors.purple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const Text(
                '',
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w700,
                  color: OnestatEcolors.ink,
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: onListingsTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: OnestatEcolors.purple,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 52),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
                child: const Text(
                  'Listings',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          );
          return isMobile
              ? Column(children: [copy, const SizedBox(height: 30), image])
              : Row(
                  children: [
                    Expanded(child: image),
                    const SizedBox(width: 80),
                    Expanded(child: copy),
                  ],
                );
        },
      ),
    );
  }
}
