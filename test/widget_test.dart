import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:akshu/screens/home_screen.dart';
import 'package:akshu/screens/splash_onboarding_screen.dart';
import 'package:akshu/services/public_apis_service.dart';
import 'package:akshu/theme/akshu_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'akshu_onboarding_done': true});
    await AkshuThemeController.instance.setPreference(AkshuThemePreference.dark);
  });

  testWidgets('Dark/Light theme toggle updates HomeScreen immediately', (WidgetTester tester) async {
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: AkshuThemeController.instance,
        builder: (context, _) => MaterialApp(
          themeMode: AkshuThemeController.instance.themeMode,
          theme: AkshuColors.buildTheme(Brightness.light),
          darkTheme: AkshuColors.buildTheme(Brightness.dark),
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(AkshuThemeController.instance.isDark, isTrue);

    final toggleBtn = find.byTooltip('Switch Dark / Light Theme');
    expect(toggleBtn, findsOneWidget);

    await tester.tap(toggleBtn);
    await tester.pump(const Duration(milliseconds: 300));

    expect(AkshuThemeController.instance.isDark, isFalse);
  });

  testWidgets('SplashOnboardingScreen renders 3D orb and advances slides', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AkshuColors.buildTheme(Brightness.dark),
        home: const SplashOnboardingScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Autonomous Voice Companion'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Resume-Matched Internships'), findsOneWidget);
  });

  test('PublicApisService scores internships against resume skills', () {
    const item = LiveInternshipItem(
      id: '1',
      role: 'Java Spring Boot Intern',
      company: 'Acme',
      type: 'Remote',
      stipend: 'Paid',
      eligibility: 'Worldwide',
      skills: 'Java, Spring Boot, SQL, Git',
      deadline: 'Open',
      status: 'Live API',
      applyUrl: 'https://example.com',
      source: 'Remotive',
    );
    final score = PublicApisService.computeMatchScore(item, ['Java', 'SQL', 'Spring Boot']);
    expect(score, greaterThanOrEqualTo(80));
    expect(PublicApisService.isIndiaOrVisaSponsored('Bengaluru, India', ''), isTrue);
    expect(PublicApisService.isIndiaOrVisaSponsored('Germany', 'Full visa sponsorship and relocation accommodation provided'), isTrue);
    expect(PublicApisService.isIndiaOrVisaSponsored('USA Only', 'No visa sponsorship'), isFalse);
  });
}
