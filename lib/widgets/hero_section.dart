import 'package:material_ui/material_ui.dart';
import '../theme/onestate_theme.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Main message', // \n salto
              style: TextStyle(
                fontSize: isMobile ? 48 : 72,
                fontWeight: FontWeight.w700,
                letterSpacing: -2.5,
                height: 1.01,
                color: OnestatEcolors.ink,
              ),
            ),
            const SizedBox(height: 26),
            const Text(
              'Secondary message',
              style: TextStyle(fontSize: 18, color: OnestatEcolors.muted, height: 1.55),
            ),
            const SizedBox(height: 26),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: OnestatEcolors.purple,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 52),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                shape: const StadiumBorder(),
                elevation: 0,
              ),
              child: const Text('Listings', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        );

        final image = ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Image.asset(
            'assets/images/hero_property.webp',
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Container(
              height: 300,
              color: const Color(0xFFD7C8EB),
              child: const Center(child: Icon(Icons.image, size: 64, color: OnestatEcolors.purple)),
            ),
          ),
        );

        return isMobile
            ? Column(children: [content, const SizedBox(height: 30), image])
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: content),
                  const SizedBox(width: 60),
                  Expanded(child: image),
                ],
              );
      },
    );
  }
}