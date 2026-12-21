import 'package:material_ui/material_ui.dart';

import '../theme/onestate_theme.dart';

class NavBar extends StatelessWidget {
  final VoidCallback onCatalogTap;
  final VoidCallback onDeliveryTap;
  final VoidCallback onFaqTap;
  final VoidCallback onAboutTap;

  const NavBar({
    super.key,
    required this.onCatalogTap,
    required this.onDeliveryTap,
    required this.onFaqTap,
    required this.onAboutTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;
        return Container(
          height: isMobile ? 70 : 88,
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: OnestatEcolors.line)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3.3,
                    color: OnestatEcolors.ink,
                  ),
                  children: [
                    TextSpan(text: 'ON'),
                    TextSpan(text: 'ESTATE', style: TextStyle(color: OnestatEcolors.purple)),
                  ],
                ),
              ),
              if (!isMobile)
                Row(
                  children: [
                    _NavLink(text: 'Listings', onTap: onCatalogTap),
                    const SizedBox(width: 32),
                    _NavLink(text: 'FAQ', onTap: onFaqTap),
                    const SizedBox(width: 32),
                    _NavLink(text: 'About Us', onTap: onAboutTap),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _NavLink extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  
  const _NavLink({
    required this.text, 
    required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(text, style: const TextStyle(fontSize: 14, color: OnestatEcolors.ink)),
    );
  }
}