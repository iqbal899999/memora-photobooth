import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_mobile_login/screens/splash_screen.dart';

void main() {
  testWidgets('SplashScreen renders Memora camera hero, tagline, and triggers flash before onNext', (tester) async {
    tester.view.physicalSize = const Size(400, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    bool navigated = false;
    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(
          onNext: () => navigated = true,
        ),
      ),
    );

    // Advance past entrance animations + flash trigger (~760ms)
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 1400));

    expect(find.text('emora'), findsOneWidget);
    expect(find.text('PHOTOBOOTH'), findsOneWidget);
    expect(find.text('Small moments,\nbig memories'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(navigated, isTrue);
  });
}
