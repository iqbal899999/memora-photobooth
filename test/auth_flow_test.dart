import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tugas_mobile_login/screens/login_screen.dart';
import 'package:tugas_mobile_login/screens/register_screen.dart';
import 'package:tugas_mobile_login/services/email_service.dart';
import 'package:tugas_mobile_login/services/user_storage_service.dart';

void main() {
  setUp(() async {
    EmailService.skipNetworkForTesting = true;
    SharedPreferences.setMockInitialValues({});
    await UserStorageService.logout();
  });

  group('UserStorageService general auth & Google rules', () {
    test('registers user with username and phoneNumber and prevents duplicates', () async {
      final err1 = await UserStorageService.register(
        email: 'umum@gmail.com',
        password: 'Password123',
        username: 'pengguna_umum',
        phoneNumber: '081234567890',
        name: 'Pengguna Umum',
      );
      expect(err1, isNull);
      expect(UserStorageService.currentAccount?.username, 'pengguna_umum');
      expect(UserStorageService.currentAccount?.phoneNumber, '081234567890');

      await UserStorageService.logout();

      // Duplicate email rejected
      final dupEmailErr = await UserStorageService.register(
        email: 'umum@gmail.com',
        password: 'Password123',
        username: 'lainnya',
        phoneNumber: '081299998888',
        name: 'User Lain',
      );
      expect(dupEmailErr, isNotNull);

      // Duplicate username rejected
      final dupUserErr = await UserStorageService.register(
        email: 'lainnya@gmail.com',
        password: 'Password123',
        username: 'pengguna_umum',
        phoneNumber: '081299998888',
        name: 'User Lain',
      );
      expect(dupUserErr, isNotNull);

      // Suggestions must be unique and not already taken
      final suggestions = await UserStorageService.suggestAvailableUsernames('pengguna_umum');
      expect(suggestions.length, 4);
      for (final s in suggestions) {
        expect(await UserStorageService.isUsernameRegistered(s), isFalse);
      }
    });

    test('validatePassword enforces min 8 chars, uppercase letter, and number', () async {
      expect(UserStorageService.validatePassword(''), isNotNull);
      expect(UserStorageService.validatePassword('Abc123'), isNotNull); // < 8 chars
      expect(UserStorageService.validatePassword('password123'), isNotNull); // no uppercase
      expect(UserStorageService.validatePassword('PasswordAbc'), isNotNull); // no number
      expect(UserStorageService.validatePassword('Password123'), isNull);

      final weakErr = await UserStorageService.register(
        email: 'weak@gmail.com',
        password: 'password123',
        username: 'weak_user',
        phoneNumber: '081200009999',
        name: 'Weak User',
      );
      expect(weakErr, isNotNull);
    });

    test('verifyCredentials validates username & password without setting session before completeLogin', () async {
      await UserStorageService.register(
        email: 'budi@gmail.com',
        password: 'Secret123',
        username: 'budi_keren',
        phoneNumber: '08123456789',
        name: 'Budi',
      );
      await UserStorageService.logout();
      expect(UserStorageService.currentAccount, isNull);

      final wrongPass = await UserStorageService.verifyCredentials(
        usernameOrEmail: 'budi_keren',
        password: 'salah',
      );
      expect(wrongPass.account, isNull);
      expect(wrongPass.error, isNotNull);

      final valid = await UserStorageService.verifyCredentials(
        usernameOrEmail: 'budi_keren',
        password: 'Secret123',
      );
      expect(valid.error, isNull);
      expect(valid.account?.email, 'budi@gmail.com');

      final validByEmail = await UserStorageService.verifyCredentials(
        usernameOrEmail: 'budi@gmail.com',
        password: 'Secret123',
      );
      expect(validByEmail.error, isNull);

      final validByPhone = await UserStorageService.verifyCredentials(
        usernameOrEmail: '08123456789',
        password: 'Secret123',
      );
      expect(validByPhone.error, isNull);

      final validByIntlPhone = await UserStorageService.verifyCredentials(
        usernameOrEmail: '+628123456789',
        password: 'Secret123',
      );
      expect(validByIntlPhone.error, isNull);

      // Session must still be null until OTP passes and completeLogin is called
      expect(UserStorageService.currentAccount, isNull);

      await UserStorageService.completeLogin(valid.account!);
      expect(UserStorageService.currentAccount?.username, 'budi_keren');
    });

    test('findRegisteredGoogleAccount returns null when unregistered and account when registered without auto-login', () async {
      final missing = await UserStorageService.findRegisteredGoogleAccount(email: 'baru@gmail.com');
      expect(missing, isNull);

      await UserStorageService.register(
        email: 'terdaftar@gmail.com',
        password: 'MyPassword1',
        username: 'user_terdaftar',
        phoneNumber: '081200001111',
        name: 'User Terdaftar',
      );
      await UserStorageService.logout();

      final found = await UserStorageService.findRegisteredGoogleAccount(email: 'terdaftar@gmail.com');
      expect(found, isNotNull);
      expect(found?.username, 'user_terdaftar');
      // Must NOT auto-login without password + OTP
      expect(UserStorageService.currentAccount, isNull);
    });
  });

  group('LoginScreen & RegisterScreen UI', () {
    testWidgets('LoginScreen uses Username instead of NIM/Mahasiswa and requires OTP on login', (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.runAsync(() async {
        await UserStorageService.register(
          email: 'testlogin@gmail.com',
          password: 'Password123',
          username: 'user_test',
          phoneNumber: '081277778888',
          name: 'User Test',
        );
        await UserStorageService.logout();
      });

      bool loggedIn = false;
      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(
            onLoginSuccess: () => loggedIn = true,
            onGoToRegister: ([_, __, ___]) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Username / Email / No. HP'), findsOneWidget);
      expect(find.text('Masuk dengan Google'), findsOneWidget);
      expect(find.text('SMS'), findsNothing);
      expect(find.text('WhatsApp'), findsNothing);
      expect(find.textContaining('NIM'), findsNothing);
      expect(find.textContaining('Mahasiswa'), findsNothing);

      // Enter phone number & password
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), '081277778888');
      await tester.enterText(fields.at(1), 'Password123');
      final loginButton = find.text('Masuk Sekarang');
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pump();
      for (int i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 60));
      }

      // OTP modal should appear and login should NOT be complete yet
      expect(find.text('Verifikasi OTP Login'), findsOneWidget);
      expect(loggedIn, isFalse);

      // Enter testing OTP 123456 and verify
      final otpField = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      );
      await tester.enterText(otpField, '123456');
      final verifyButton = find.text('Verifikasi & Masuk Sekarang');
      await tester.ensureVisible(verifyButton);
      await tester.tap(verifyButton);
      await tester.pump();
      for (int i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 60));
      }

      expect(loggedIn, isTrue);
      expect(UserStorageService.currentAccount?.username, 'user_test');
    });

    testWidgets('RegisterScreen shows Username, No. HP, and prefills Google email/name without NIM/Mahasiswa', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RegisterScreen(
            initialEmail: 'googleuser@gmail.com',
            initialName: 'Google User',
            onRegisterSuccess: () {},
            onGoToLogin: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Username'), findsOneWidget);
      expect(find.text('No. HP / WhatsApp'), findsOneWidget);
      expect(find.text('SMS'), findsNothing);
      expect(find.text('WhatsApp'), findsNothing);
      expect(find.text('googleuser@gmail.com'), findsOneWidget);
      expect(find.text('Google User'), findsOneWidget);
      expect(find.text('Minimal 8 karakter'), findsOneWidget);
      expect(find.text('Minimal 1 huruf kapital (A-Z)'), findsOneWidget);
      expect(find.text('Minimal 1 angka (0-9)'), findsOneWidget);
      expect(find.textContaining('NIM'), findsNothing);
      expect(find.textContaining('Mahasiswa'), findsNothing);
    });

    testWidgets('RegisterScreen warns on duplicate username and fills suggestion on tap', (tester) async {
      tester.view.physicalSize = const Size(420, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.runAsync(() async {
        await UserStorageService.register(
          email: 'taken@gmail.com',
          password: 'Password123',
          username: 'damsy',
          phoneNumber: '081233334444',
          name: 'Damsy',
        );
        await UserStorageService.logout();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: RegisterScreen(
            onRegisterSuccess: () {},
            onGoToLogin: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final usernameField = find.byType(TextFormField).at(0);
      await tester.enterText(usernameField, 'damsy');
      await tester.pump(const Duration(milliseconds: 300));
      for (int i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 60));
      }

      expect(find.text('Username sudah digunakan! Coba saran yang tersedia:'), findsOneWidget);
      final chip = find.byType(ActionChip).first;
      expect(chip, findsOneWidget);

      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(find.text('Username tersedia!'), findsOneWidget);
    });
  });
}
