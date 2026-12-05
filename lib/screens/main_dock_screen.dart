import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/akshu_theme.dart';
import '../widgets/assistant_popup.dart';
import 'expense_screen.dart';
import 'home_screen.dart';
import 'internships_screen.dart';
import 'live_voice_screen.dart';

class MainDockScreen extends StatefulWidget {
  const MainDockScreen({super.key});

  @override
  State<MainDockScreen> createState() => _MainDockScreenState();
}

class _MainDockScreenState extends State<MainDockScreen> {
  int _currentIndex = 0;
  static const MethodChannel _assistChannel = MethodChannel('com.akshu.assistant/assist');

  @override
  void initState() {
    super.initState();
    _setupAssistantChannel();
  }

  void _setupAssistantChannel() async {
    _assistChannel.setMethodCallHandler((call) async {
      if (call.method == 'onAssistantTrigger' && mounted) {
        AssistantPopup.show(context);
      }
    });

    try {
      final wasTriggered = await _assistChannel.invokeMethod<bool>('checkAssistantTrigger');
      if (wasTriggered == true && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) AssistantPopup.show(context);
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AkshuThemeController.instance,
      builder: (context, _) {
        final screens = [
          HomeScreen(key: ValueKey('home_${AkshuColors.isDark}')),
          InternshipsScreen(key: ValueKey('intern_${AkshuColors.isDark}')),
          LiveVoiceScreen(key: ValueKey('voice_${AkshuColors.isDark}')),
          ExpenseScreen(key: ValueKey('expense_${AkshuColors.isDark}')),
        ];

        return Scaffold(
          backgroundColor: AkshuColors.bg,
          body: IndexedStack(
            index: _currentIndex,
            children: screens,
          ),
          bottomNavigationBar: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            decoration: BoxDecoration(
              color: AkshuColors.surface,
              border: Border(
                top: BorderSide(color: AkshuColors.border, width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 62,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _navItem(Icons.home_outlined, Icons.home_rounded, 'Home', 0),
                    _navItem(Icons.work_outline_rounded, Icons.work_rounded, 'Internships', 1),
                    _voiceTab(),
                    _navItem(Icons.account_balance_wallet_outlined, Icons.account_balance_wallet_rounded, 'Spend', 3),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _navItem(IconData icon, IconData activeIcon, String label, int index) {
    final selected = _currentIndex == index;
    final color = selected ? AkshuColors.primary : AkshuColors.textMuted;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        child: AnimatedScale(
          scale: selected ? 1.04 : 1.0,
          duration: const Duration(milliseconds: 160),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? activeIcon : icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _voiceTab() {
    final selected = _currentIndex == 2;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = 2),
        onLongPress: () => AssistantPopup.show(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected ? AkshuColors.primary : AkshuColors.surfaceAlt,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AkshuColors.primary : AkshuColors.border,
                  width: 1,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: AkshuColors.primary.withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                Icons.mic_none_rounded,
                color: selected ? Colors.white : AkshuColors.textPrimary,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
