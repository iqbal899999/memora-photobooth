import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tugas_mobile_login/data/sample_data.dart';
import 'package:tugas_mobile_login/main.dart';
import 'package:tugas_mobile_login/models/models.dart';
import 'package:tugas_mobile_login/screens/gallery_screen.dart';
import 'package:tugas_mobile_login/screens/home_screen.dart';
import 'package:tugas_mobile_login/screens/onboarding_screen.dart';
import 'package:tugas_mobile_login/screens/splash_screen.dart';
import 'package:tugas_mobile_login/services/user_storage_service.dart';
import 'package:tugas_mobile_login/widgets/photo_strip_widget.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await UserStorageService.logout();
  });

  group('Session persistence & Splash skip', () {
    testWidgets('Shows SplashScreen when not logged in', (tester) async {
      await tester.pumpWidget(const MemoraPhotoBoothApp());
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });

    testWidgets('Skips SplashScreen and opens HomeScreen directly when logged in', (tester) async {
      UserStorageService.currentAccount = UserAccount(
        username: 'testuser',
        phoneNumber: '08123456789',
        email: 'testuser@example.com',
        password: 'secret',
        name: 'Test User',
        createdAt: DateTime(2026).toIso8601String(),
      );

      await tester.pumpWidget(const MemoraPhotoBoothApp());
      await tester.pumpAndSettle();

      expect(find.byType(SplashScreen), findsNothing);
      expect(find.text('Get Started'), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    test('Persists active session across re-init until explicit logout', () async {
      final err = await UserStorageService.register(
        email: 'deviceuser@example.com',
        password: 'password123',
        username: 'deviceuser',
        name: 'Device User',
      );
      expect(err, isNull);
      expect(UserStorageService.currentAccount?.username, 'deviceuser');

      // Simulate app restart by clearing in-memory account and re-initializing
      UserStorageService.currentAccount = null;
      await UserStorageService.init();
      expect(UserStorageService.currentAccount?.username, 'deviceuser');

      // Explicit logout clears persisted session
      await UserStorageService.logout();
      expect(UserStorageService.currentAccount, isNull);

      await UserStorageService.init();
      expect(UserStorageService.currentAccount, isNull);
    });
  });

  group('Onboarding layout', () {
    testWidgets('Visual cards do not overlap text on standard and compact viewports', (tester) async {
      for (final size in [const Size(390, 844), const Size(360, 640)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: OnboardingScreen(key: ValueKey(size), onNext: () {}),
          ),
        );
        await tester.pumpAndSettle();

        // Check slide 0, 1, 2
        for (int i = 0; i < 3; i++) {
          if (i > 0) {
            await tester.tap(find.text('Lanjut'));
            await tester.pumpAndSettle();
          }

          final badgeFinder = i == 0
              ? find.text('KOREAN PHOTO BOOTH')
              : i == 1
                  ? find.text('FRAMES & STICKERS')
                  : find.text('HD GALLERY & SHARE');
          expect(badgeFinder, findsOneWidget);

          final badgeRect = tester.getRect(badgeFinder);
          for (final element in find.byType(PhotoStripWidget).evaluate()) {
            final renderBox = element.renderObject as RenderBox;
            final stripRect = MatrixUtils.transformRect(
              renderBox.getTransformTo(null),
              Offset.zero & renderBox.size,
            );
            // Photo strip must never extend down over the badge/title
            expect(
              stripRect.bottom <= badgeRect.top + 2.0,
              isTrue,
              reason: 'Slide $i stripRect $stripRect overlaps badgeRect $badgeRect at viewport $size',
            );
          }
        }
      }
    });
  });

  group('Gallery layout', () {
    testWidgets('Strip4 and 2x2 cards stay strictly inside card bounds without overlapping title', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final items = [
        PhotoBoothItem(
          id: 'item_strip',
          title: 'sweet memories ♡',
          date: 'Today',
          photoUrls: SampleData.mockPortraits,
          template: SampleData.templates[1], // strip4
          isFavorite: true,
          likes: 1,
        ),
        PhotoBoothItem(
          id: 'item_2x2',
          title: 'sweet memories ♡',
          date: 'Today',
          photoUrls: SampleData.mockPortraits,
          template: SampleData.templates[0], // 2x2
          isFavorite: true,
          likes: 1,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: GalleryScreen(
            galleryItems: items,
            onBack: () {},
            onGoToBooth: () {},
            onSelectItem: (_) {},
            onToggleFavorite: (_) {},
            onDeleteItem: (_) {},
            currentNavIndex: 1,
            onNavTap: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final titleFinders = find.text('sweet memories ♡');
      expect(titleFinders, findsNWidgets(2));

      final stripFinders = find.byType(PhotoStripWidget);
      expect(stripFinders, findsNWidgets(2));

      for (int i = 0; i < 2; i++) {
        final titleRect = tester.getRect(titleFinders.at(i));
        final renderBox = stripFinders.at(i).evaluate().single.renderObject as RenderBox;
        final stripRect = MatrixUtils.transformRect(
          renderBox.getTransformTo(null),
          Offset.zero & renderBox.size,
        );
        expect(
          stripRect.bottom <= titleRect.top,
          isTrue,
          reason: 'Card $i stripRect $stripRect overlaps titleRect $titleRect',
        );
      }
    });
  });
}
