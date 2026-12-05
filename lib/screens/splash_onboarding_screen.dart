import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/akshu_theme.dart';
import '../widgets/mnc_ui.dart';
import 'main_dock_screen.dart';

class SplashOnboardingScreen extends StatefulWidget {
  const SplashOnboardingScreen({super.key});

  @override
  State<SplashOnboardingScreen> createState() => _SplashOnboardingScreenState();
}

class _SplashOnboardingScreenState extends State<SplashOnboardingScreen> {
  final PageController _pageCtrl = PageController();
  int _page = 0;

  static const _slides = [
    (
      title: 'Autonomous Voice Companion',
      subtitle: 'Speak naturally in Telugu, English, Hindi, or Tamil. Open apps, track expenses, and get instant AI answers.',
      icon: Icons.graphic_eq_rounded,
      color: AkshuColors.primary,
    ),
    (
      title: 'Resume-Matched Internships',
      subtitle: 'Upload your resume once to discover the latest internships ranked by your skills and prepare applications in one tap.',
      icon: Icons.work_outline_rounded,
      color: AkshuColors.secondary,
    ),
    (
      title: 'Smart Workspace & Study',
      subtitle: 'Track daily expenses, practice impromptu speaking alarms, and organize exam prep in one minimal workspace.',
      icon: Icons.layers_outlined,
      color: AkshuColors.gold,
    ),
  ];

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('akshu_onboarding_done', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MncPageRoute(page: const MainDockScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AkshuThemeController.instance,
      builder: (context, _) {
        final slide = _slides[_page];
        return Scaffold(
          backgroundColor: AkshuColors.bg,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              'assets/images/akshu_logo.png',
                              width: 28,
                              height: 28,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Akshu',
                            style: TextStyle(
                              color: AkshuColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => AkshuThemeController.instance.toggle(),
                            icon: Icon(
                              AkshuColors.isDark
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                              color: AkshuColors.textSecondary,
                            ),
                          ),
                          TextButton(
                            onPressed: _finish,
                            child: Text(
                              'Skip',
                              style: TextStyle(color: AkshuColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageCtrl,
                      itemCount: _slides.length,
                      onPageChanged: (i) => setState(() => _page = i),
                      itemBuilder: (ctx, i) {
                        final item = _slides[i];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Mnc3dOrb(
                              size: 112,
                              color: item.color,
                              icon: item.icon,
                            ),
                            const SizedBox(height: 36),
                            Text(
                              item.title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AkshuColors.textPrimary,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              item.subtitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AkshuColors.textSecondary,
                                fontSize: 14.5,
                                height: 1.5,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (i) {
                      final active = i == _page;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? slide.color : AkshuColors.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: MncButton(
                      label: _page == _slides.length - 1 ? 'Get Started' : 'Continue',
                      icon: _page == _slides.length - 1
                          ? Icons.arrow_forward_rounded
                          : null,
                      onPressed: () {
                        if (_page < _slides.length - 1) {
                          _pageCtrl.nextPage(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                          );
                        } else {
                          _finish();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
