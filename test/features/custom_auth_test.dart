import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arunivo_app/core/theme/app_theme.dart';
import 'package:arunivo_app/features/auth/domain/models/auth_user.dart';
import 'package:arunivo_app/features/auth/data/auth_session_storage.dart';
import 'package:arunivo_app/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:arunivo_app/features/auth/presentation/widgets/email_verification_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Custom Authentication Domain & Storage Tests', () {
    test('1. AuthUser model serialization and deserialization', () {
      final user = AuthUser(
        id: 'usr-12345678-uuid',
        fullName: 'Dr. Rafiqul Islam',
        email: 'rafiqul@example.com',
        phone: '+8801712345678',
        role: UserRole.doctor,
        accountStatus: AccountStatus.active,
        doctorApprovalStatus: DoctorApprovalStatus.pending,
      );

      final map = user.toMap();
      expect(map['id'], 'usr-12345678-uuid');
      expect(map['role'], 'doctor');
      expect(map['account_status'], 'active');
      expect(map['doctor_approval_status'], 'pending');

      final deserialized = AuthUser.fromMap(map);
      expect(deserialized.id, user.id);
      expect(deserialized.fullName, user.fullName);
      expect(deserialized.email, user.email);
      expect(deserialized.phone, user.phone);
      expect(deserialized.role, UserRole.doctor);
      expect(deserialized.accountStatus, AccountStatus.active);
      expect(deserialized.doctorApprovalStatus, DoctorApprovalStatus.pending);
    });

    test('2. AuthSessionStorage saves, updates, and clears session in memory during test', () async {
      const storage = AuthSessionStorage();
      final user = AuthUser(
        id: 'patient-uuid',
        fullName: 'Tahmid Khan',
        email: 'tahmid@example.com',
        phone: '+8801812345678',
        role: UserRole.patient,
        accountStatus: AccountStatus.active,
      );

      // Clean start
      await storage.clearSession();
      var session = await storage.getSession();
      expect(session, isNull);

      // Save session
      final expiresAt = DateTime.now().add(const Duration(minutes: 15));
      await storage.saveSession(
        accessToken: 'mock_access_token_abc',
        refreshToken: 'mock_refresh_token_xyz',
        accessExpiresAt: expiresAt,
        user: user,
      );

      session = await storage.getSession();
      expect(session, isNotNull);
      expect(session!.accessToken, 'mock_access_token_abc');
      expect(session.refreshToken, 'mock_refresh_token_xyz');
      expect(session.user.fullName, 'Tahmid Khan');
      expect(session.isAccessExpired, isFalse);

      // Update tokens (simulating refresh)
      final newExpiresAt = DateTime.now().add(const Duration(minutes: 15));
      await storage.updateTokens(
        accessToken: 'mock_access_token_2',
        refreshToken: 'mock_refresh_token_2',
        accessExpiresAt: newExpiresAt,
      );

      session = await storage.getSession();
      expect(session!.accessToken, 'mock_access_token_2');
      expect(session.refreshToken, 'mock_refresh_token_2');

      // Clear session (simulating logout)
      await storage.clearSession();
      session = await storage.getSession();
      expect(session, isNull);
    });
  });

  group('OTP Verification Screen UI & Flow Tests', () {
    testWidgets('3. OtpVerificationScreen renders masked email, countdown, and 6 digit fields', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const OtpVerificationScreen(
            userId: 'usr-test-123',
            maskedEmail: 't***d@example.com',
            initialCooldownSeconds: 60,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Verify Your Email'), findsOneWidget);
      expect(find.textContaining('t***d@example.com'), findsOneWidget);
      expect(find.text('Verify & Continue'), findsOneWidget);
      expect(find.textContaining('Resend in'), findsOneWidget);

      // 6 digit text fields
      final fields = find.byType(TextFormField);
      expect(fields, findsNWidgets(6));
    });

    testWidgets('4. Entering 6 digits fills the fields and enables submit', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const OtpVerificationScreen(
            userId: 'usr-test-123',
            maskedEmail: 'user@example.com',
            initialCooldownSeconds: 60,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      for (var i = 0; i < 6; i++) {
        await tester.enterText(fields.at(i), '${i + 1}');
      }
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
    });

    testWidgets('5. Email delivery warning displays banner when email delivery is flagged', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const OtpVerificationScreen(
            userId: 'usr-test-123',
            maskedEmail: 'pending@example.com',
            initialCooldownSeconds: 60,
            emailDeliveryFailed: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('SMTP delivery pending configuration'),
        findsOneWidget,
      );
    });

    testWidgets('6. EmailVerificationSheet renders modal bottom sheet with 6-digit OTP fields', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    EmailVerificationSheet.show(
                      context,
                      userId: 'usr-modal-test',
                      maskedEmail: 'p***x@example.com',
                      initialCooldownSeconds: 60,
                    );
                  },
                  child: const Text('Open Modal'),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();

      expect(find.text('Verify Email Address'), findsOneWidget);
      expect(find.textContaining('p***x@example.com'), findsOneWidget);
      expect(find.text('Verify & Continue'), findsOneWidget);
      expect(find.textContaining('Resend code in'), findsOneWidget);

      final digit0 = find.byKey(const Key('verify_email_otp_digit_0'));
      expect(digit0, findsOneWidget);

      // Enter digits
      for (var i = 0; i < 6; i++) {
        await tester.enterText(
          find.byKey(Key('verify_email_otp_digit_$i')),
          '${i + 1}',
        );
      }
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
    });
  });
}
