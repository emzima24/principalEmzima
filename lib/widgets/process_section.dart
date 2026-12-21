import 'package:material_ui/material_ui.dart';

import 'dart:async';

import '../theme/onestate_theme.dart';

class ProcessSection extends StatefulWidget {
  const ProcessSection({super.key});

  @override
  State<ProcessSection> createState() => _ProcessSectionState();
}

class _ProcessSectionState extends State<ProcessSection> {
  int _selected = 0;
  Timer? _timer;

  final _steps = const [
    (
      '01',
      'Browse properties',
      'Explore the selection and save your favorites.',
      Icons.search_outlined,
    ),
    (
      '02',
      'Contact an agent',
      'Tell us what you are looking for and we will guide you.',
      Icons.support_agent_outlined,
    ),
    (
      '03',
      'Visit the property',
      'Schedule a tour and see the home in person.',
      Icons.home_work_outlined,
    ),
    (
      '04',
      'Close the deal',
      'Sign the agreement and get the keys.',
      Icons.key_outlined,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      setState(() {
        _selected = (_selected + 1) % _steps.length;
      });
    });
  }

  void _onStepTap(int i) {
    setState(() => _selected = i);
    _startTimer(); // reinicia el timer desde el paso elegido
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
   Widget build(BuildContext context) {
    return Container(
      color: OnestatEcolors.ink,
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 700;
            final buttons = Column(
              children: List.generate(_steps.length, (i) {
                final selected = i == _selected;
                return GestureDetector(
                  onTap: () => _onStepTap(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _steps[i].$1,
                          style: TextStyle(
                            fontSize: 14,
                            color: selected
                                ? OnestatEcolors.yellow
                                : const Color(0xFFB6AED3),
                          ),
                        ),
                        const SizedBox(width: 22),
                        Expanded(
                          child: Text(
                            _steps[i].$2,
                            style: TextStyle(
                              fontSize: 24,
                              letterSpacing: -0.5,
                              color: selected
                                  ? OnestatEcolors.yellow
                                  : const Color(0xFFC8C4DC),
                            ),
                          ),
                        ),
                        Icon(
                          _steps[i].$4,
                          size: 22,
                          color: selected
                              ? OnestatEcolors.yellow
                              : const Color(0xFFB6AED3),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            );

            final scene = Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: OnestatEcolors.yellow,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _steps[_selected].$4,
                    size: 48,
                    color: OnestatEcolors.ink,
                  ),
                  const SizedBox(height: 26),
                  Text(
                    _steps[_selected].$2,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: OnestatEcolors.ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _steps[_selected].$3,
                    style: const TextStyle(
                      fontSize: 17,
                      color: OnestatEcolors.ink,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            );

            return isMobile
                ? Column(children: [buttons, const SizedBox(height: 30), scene])
                : Row(
                    children: [
                      Expanded(child: buttons),
                      const SizedBox(width: 80),
                      Expanded(child: scene),
                    ],
                  );
          },
        ),
      ),
    );
  }
}
