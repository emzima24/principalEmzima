import 'package:material_ui/material_ui.dart';

import '../theme/onestate_theme.dart';

class FooterSection extends StatelessWidget {
  final VoidCallback onCatalogTap;
  final VoidCallback onFaqTap;
  final VoidCallback onAboutTap;
  
  const FooterSection({
    super.key,
    required this.onCatalogTap,
    required this.onFaqTap,
    required this.onAboutTap,
    });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 700;
              final links = Wrap(
                spacing: 28,
                children: [
                  _FooterLink(text: 'Listings', onTap: onCatalogTap),
                  _FooterLink(text: 'FAQ', onTap: onFaqTap),
                  _FooterLink(text: 'About Us', onTap: onAboutTap),
                ],
              );
              final brand = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                        TextSpan(
                          text: 'ESTATE',
                          style: TextStyle(color: OnestatEcolors.purple),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Main message. Tertiary message.',
                    style: TextStyle(fontSize: 14, color: OnestatEcolors.muted),
                  ),
                ],
              );
              return isMobile
                  ? Column(children: [brand, const SizedBox(height: 22), links])
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [brand, links],
                    );
            },
          ),
          const SizedBox(height: 34),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 20),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: OnestatEcolors.line)),
            ),
            child: const Text(
              '© 2026 OnEstate. All rights reserved.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: OnestatEcolors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const _FooterLink({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: OnestatEcolors.ink),
      ),
    );
  }
}