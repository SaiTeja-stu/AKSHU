import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/main_dock_screen.dart';
import 'screens/splash_onboarding_screen.dart';
import 'theme/akshu_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AkshuThemeController.instance.load();
  final prefs = await SharedPreferences.getInstance();
  final onboardingDone = prefs.getBool('akshu_onboarding_done') ?? false;
  runApp(AkshuApp(showOnboarding: !onboardingDone));
}

class AkshuApp extends StatelessWidget {
  final bool showOnboarding;
  const AkshuApp({super.key, this.showOnboarding = false});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AkshuThemeController.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'Akshu',
          debugShowCheckedModeBanner: false,
          themeMode: AkshuThemeController.instance.themeMode,
          theme: AkshuColors.buildTheme(Brightness.light),
          darkTheme: AkshuColors.buildTheme(Brightness.dark),
          home: showOnboarding
              ? const SplashOnboardingScreen()
              : const MainDockScreen(),
        );
      },
    );
  }
}
