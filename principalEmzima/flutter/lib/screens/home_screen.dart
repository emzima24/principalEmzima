import 'package:material_ui/material_ui.dart';

import '../widgets/nav_bar.dart';
import '../widgets/hero_section.dart';
import '../widgets/benefits_bar.dart';
import '../widgets/catalog_section.dart';
import '../widgets/featured_section.dart';
import '../widgets/process_section.dart';
import '../widgets/faq_section.dart';
import '../widgets/footer_section.dart';
import '../widgets/ai_agent_fab.dart';
import '../widgets/ai_agent_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollController = ScrollController();
  final _catalogKey = GlobalKey();
  final _deliveryKey = GlobalKey();
  final _faqKey = GlobalKey();

  bool _isAgentOpen = false;
  // bool _agentAutoOpened = false;
  String? _agentContext;

  @override
  void initState() {
    super.initState();
    // _scrollController.addListener(_onScroll);
  }

  // void _onScroll() {
  //   if (_agentAutoOpened || _isAgentOpen) return;
  //   if (_scrollController.offset > 600) {
  //     _agentAutoOpened = true;
  //     setState(() => _isAgentOpen = true);
  //   }
  // }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null) return;
    final offset =
        box.localToGlobal(Offset.zero).dy + _scrollController.offset - 88;
    _scrollController.animateTo(
      offset.clamp(0.0, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _openAgentWithContext(String context) {
    setState(() {
      _agentContext = context;
      _isAgentOpen = true;
    });
  }

  void _openAboutAgent() {
    setState(() {
      _agentContext = 'Hi! I want to know more about OnEstate.';
      _isAgentOpen = true;
    });
  }

  @override
  void dispose() {
    // _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      NavBar(
                        onDeliveryTap: () => _scrollTo(_deliveryKey),
                        onCatalogTap: () => _scrollTo(_catalogKey),
                        onFaqTap: () => _scrollTo(_faqKey),
                        onAboutTap: _openAboutAgent,
                      ),
                      const HeroSection(),
                      const BenefitsBar(),
                      const SizedBox(height: 80),
                      CatalogSection(
                        key: _catalogKey,
                        onAskAgent: (property) => _openAgentWithContext(
                          'Hi, I am interested in ${property.displayTitle}.',
                        ),
                      ),
                      const SizedBox(height: 80),
                      const FeaturedSection(),
                      ProcessSection(key: _deliveryKey),
                      FaqSection(key: _faqKey),
                      FooterSection(
                        onCatalogTap: () => _scrollTo(_catalogKey),
                        onFaqTap: () => _scrollTo(_faqKey),
                        onAboutTap: _openAboutAgent,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_isAgentOpen)
            Positioned(
              right: 24,
              bottom: 96,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(
                        begin: 0.95,
                        end: 1,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: _isAgentOpen
                    ? AiAgentPanel(
                        key: ValueKey(_agentContext ?? 'agent'),
                        initialMessage: _agentContext,
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          Positioned(
            right: 24,
            bottom: 24,
            child: AiAgentFab(
              isOpen: _isAgentOpen,
              onToggle: () => setState(() => _isAgentOpen = !_isAgentOpen),
            ),
          ),
        ],
      ),
    );
  }
}
