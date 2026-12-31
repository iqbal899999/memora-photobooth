import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tugas_mobile_login/main.dart';
import 'package:tugas_mobile_login/screens/login_screen.dart';
import 'package:tugas_mobile_login/screens/onboarding_screen.dart';
import 'package:tugas_mobile_login/screens/register_screen.dart';
import 'package:tugas_mobile_login/screens/splash_screen.dart';
import 'package:tugas_mobile_login/services/user_storage_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await UserStorageService.logout();
  });

  testWidgets('Close and Back actions navigate to previous screen instead of exiting', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MemoraPhotoBoothApp());
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.byType(SplashScreen), findsOneWidget);

    // Splash -> Onboarding
    await tester.tap(find.text('Get Started'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(OnboardingScreen), findsOneWidget);

    // Onboarding -> Login
    await tester.tap(find.text('Lewati'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(LoginScreen), findsOneWidget);

    // Login -> Register
    final regLink = find.text('Daftar di sini');
    await tester.ensureVisible(regLink);
    await tester.tap(regLink);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(RegisterScreen), findsOneWidget);

    // System back from Register -> Login (not exit)
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(LoginScreen), findsOneWidget);

    // System back from Login -> Onboarding (not exit)
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(OnboardingScreen), findsOneWidget);

    // System back from Onboarding -> Splash (not exit)
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SplashScreen), findsOneWidget);
  });
}
