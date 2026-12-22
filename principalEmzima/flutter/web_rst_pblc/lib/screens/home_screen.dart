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
  final _isAgentOpen = ValueNotifier<bool>(false);
  final _agentContext = ValueNotifier<String?>(null);
  OverlayEntry? _agentOverlay;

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
    _agentContext.value = context;
    _isAgentOpen.value = true;
    _showAgentPanel();
  }

  void _openAboutAgent() {
    final offset = _scrollController.offset;
    _agentContext.value = 'Hi! I want to know more about OnEstate.';
    _isAgentOpen.value = true;
    _showAgentPanel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients && _scrollController.offset != offset) {
        _scrollController.jumpTo(offset);
      }
    });
  }

  @override
  void dispose() {
    // _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _isAgentOpen.dispose();
    _agentContext.dispose();
    _agentOverlay?.remove();
    super.dispose();
  }

  void _showAgentPanel() {
    _agentOverlay?.remove();
    _agentOverlay = OverlayEntry(
      builder: (context) => Positioned(
        right: 24,
        bottom: 96,
        child: ValueListenableBuilder<String?>(
          valueListenable: _agentContext,
          builder: (_, ctx, _) => AiAgentPanel(initialMessage: ctx),
        ),
      ),
    );
    Overlay.of(context).insert(_agentOverlay!);
  }

  void _hideAgentPanel() {
    _agentOverlay?.remove();
    _agentOverlay = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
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
                        FeaturedSection(
                          onListingsTap: () => _scrollTo(_catalogKey),
                        ),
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
          ),
          // 👇 Acá va el panel y el FAB con ValueListenableBuilder

          Positioned(
            right: 24,
            bottom: 24,
            child: ValueListenableBuilder<bool>(
              valueListenable: _isAgentOpen,
              builder: (_, isOpen, _) => AiAgentFab(
                isOpen: isOpen,
                onToggle: () {
                  _isAgentOpen.value = !_isAgentOpen.value;
                  if (_isAgentOpen.value) {
                    _showAgentPanel();
                  } else {
                    _hideAgentPanel();
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
