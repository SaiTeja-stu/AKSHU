import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/speech_service.dart';
import '../services/system_service.dart';
import '../theme/akshu_theme.dart';
import '../widgets/assistant_popup.dart';
import '../widgets/mnc_ui.dart';
import 'ai_chat_screen.dart';
import 'alarm_screen.dart';
import 'chat_list_screen.dart';
import 'disguise_screen.dart';
import 'exam_pdfs_screen.dart';
import 'expense_screen.dart';
import 'internships_screen.dart';
import 'live_voice_screen.dart';
import 'splash_onboarding_screen.dart';
import 'tamil_learning_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  bool _assistantEnabled = true;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    SpeechService().initSpeech();
    _loadAssistantPreference();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAssistantPreference() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('assistant_enabled') ?? true;
    if (mounted) setState(() => _assistantEnabled = enabled);
    if (enabled) {
      SystemService.startWakeService();
    } else {
      SystemService.stopWakeService();
    }
  }

  Future<void> _toggleAssistant(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('assistant_enabled', val);
    if (!mounted) return;
    setState(() => _assistantEnabled = val);

    if (val) {
      await SystemService.startWakeService();
    } else {
      await SystemService.stopWakeService();
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          val ? 'Assistant active — listening for "Hey Akshu"' : 'Assistant paused',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _open(Widget screen) {
    Navigator.push(context, MncPageRoute(page: screen));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AkshuThemeController.instance,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AkshuColors.bg,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              children: [
                // Clean MNC Top Bar with Animated Theme Toggle
                MncFadeSlide(
                  delayMs: 0,
                  child: Row(
                    children: [
                      GestureDetector(
                        onLongPress: () => _open(const DisguiseScreen()),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                'assets/images/akshu_logo.png',
                                width: 30,
                                height: 30,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Akshu',
                              style: TextStyle(
                                color: AkshuColors.textPrimary,
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Switch Dark / Light Theme',
                        onPressed: () => AkshuThemeController.instance.toggle(),
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder: (child, anim) =>
                              RotationTransition(turns: anim, child: child),
                          child: Icon(
                            AkshuColors.isDark
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                            key: ValueKey(AkshuColors.isDark),
                            color: AkshuColors.textSecondary,
                            size: 21,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Quick Voice',
                        onPressed: () => AssistantPopup.show(context),
                        icon: const Icon(
                          Icons.mic_none_rounded,
                          color: AkshuColors.primary,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Assistant Status Strip with 3D Animated Pulse Dot
                MncFadeSlide(
                  delayMs: 50,
                  child: MncCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Mnc3dOrb(
                            size: 40,
                            active: _assistantEnabled,
                            color: _assistantEnabled ? AkshuColors.secondary : AkshuColors.textMuted,
                            icon: _assistantEnabled ? Icons.graphic_eq_rounded : Icons.mic_off_rounded,
                            onTap: () => AssistantPopup.show(context),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _assistantEnabled ? 'Voice Wake Active' : 'Voice Wake Paused',
                                style: TextStyle(
                                  color: AkshuColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                _assistantEnabled
                                    ? 'Say "Hey Akshu" anywhere'
                                    : 'Enable to listen in background',
                                style: TextStyle(
                                  color: AkshuColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: _assistantEnabled,
                          activeTrackColor: AkshuColors.primary,
                          onChanged: _toggleAssistant,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Primary Quick Actions (2 3D-pressable MNC Cards)
                MncFadeSlide(
                  delayMs: 100,
                  child: Row(
                    children: [
                      Expanded(
                        child: MncCard(
                          onTap: () => _open(const AiChatScreen()),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: AkshuColors.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  color: AkshuColors.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'AI Chat',
                                style: TextStyle(
                                  color: AkshuColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Ask, code, draft',
                                style: TextStyle(
                                  color: AkshuColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MncCard(
                          onTap: () => _open(const LiveVoiceScreen()),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: AkshuColors.secondary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.graphic_eq_rounded,
                                  color: AkshuColors.secondary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Live Voice',
                                style: TextStyle(
                                  color: AkshuColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Multi-lingual talk',
                                style: TextStyle(
                                  color: AkshuColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Career & Portfolio Group
                MncFadeSlide(
                  delayMs: 150,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const MncSectionHeader(title: 'Career & Portfolio'),
                      MncCard(
                        padding: EdgeInsets.zero,
                        enable3d: false,
                        child: MncListRow(
                          icon: Icons.work_outline_rounded,
                          iconColor: AkshuColors.secondary,
                          title: 'Internships & Auto-Apply',
                          subtitle: 'Upload resume · Latest matched internships',
                          onTap: () => _open(const InternshipsScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Daily Workspace Group
                MncFadeSlide(
                  delayMs: 200,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const MncSectionHeader(title: 'Workspace & Study'),
                      MncCard(
                        padding: EdgeInsets.zero,
                        enable3d: false,
                        child: Column(
                          children: [
                            MncListRow(
                              icon: Icons.account_balance_wallet_outlined,
                              iconColor: AkshuColors.gold,
                              title: 'Expense Tracker',
                              subtitle: 'Voice & manual spend log',
                              onTap: () => _open(const ExpenseScreen()),
                            ),
                            Divider(height: 1, color: AkshuColors.border, indent: 64),
                            MncListRow(
                              icon: Icons.alarm_outlined,
                              iconColor: AkshuColors.warm,
                              title: 'Speaking Alarm',
                              subtitle: 'Impromptu speech wake challenge',
                              onTap: () => _open(const AlarmScreen()),
                            ),
                            Divider(height: 1, color: AkshuColors.border, indent: 64),
                            MncListRow(
                              icon: Icons.menu_book_outlined,
                              iconColor: AkshuColors.primary,
                              title: 'Exam Notes & PDFs',
                              subtitle: 'Aptitude & CS core prep',
                              onTap: () => _open(const ExamPdfsScreen()),
                            ),
                            Divider(height: 1, color: AkshuColors.border, indent: 64),
                            MncListRow(
                              icon: Icons.translate_rounded,
                              iconColor: AkshuColors.secondary,
                              title: 'Tamil Learning',
                              subtitle: 'Daily vocabulary & quiz',
                              onTap: () => _open(const TamilLearningScreen()),
                            ),
                            Divider(height: 1, color: AkshuColors.border, indent: 64),
                            MncListRow(
                              icon: Icons.forum_outlined,
                              iconColor: AkshuColors.textSecondary,
                              title: 'Messages',
                              subtitle: 'Peer & group threads',
                              onTap: () => _open(const ChatListScreen()),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // System Integration
                MncFadeSlide(
                  delayMs: 250,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const MncSectionHeader(title: 'System'),
                      MncCard(
                        padding: EdgeInsets.zero,
                        enable3d: false,
                        child: Column(
                          children: [
                            MncListRow(
                              icon: Icons.palette_outlined,
                              iconColor: AkshuColors.primary,
                              title: 'Appearance',
                              subtitle: 'Mode: ${AkshuThemeController.instance.preference.name.toUpperCase()}',
                              onTap: () {
                                final curr = AkshuThemeController.instance.preference;
                                final next = curr == AkshuThemePreference.dark
                                    ? AkshuThemePreference.light
                                    : (curr == AkshuThemePreference.light
                                        ? AkshuThemePreference.system
                                        : AkshuThemePreference.dark);
                                AkshuThemeController.instance.setPreference(next);
                              },
                            ),
                            Divider(height: 1, color: AkshuColors.border, indent: 64),
                            MncListRow(
                              icon: Icons.auto_awesome_outlined,
                              iconColor: AkshuColors.secondary,
                              title: 'Product Tour',
                              subtitle: 'View 3D onboarding experience',
                              onTap: () => _open(const SplashOnboardingScreen()),
                            ),
                            Divider(height: 1, color: AkshuColors.border, indent: 64),
                            MncListRow(
                              icon: Icons.settings_outlined,
                              iconColor: AkshuColors.textSecondary,
                              title: 'Default Digital Assistant',
                              subtitle: 'Set Akshu in Android system settings',
                              onTap: () async {
                                final opened = await SystemService.openDefaultAssistantSettings();
                                if (!opened && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Open Settings > Apps > Default apps > Digital assistant app > Akshu',
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}
