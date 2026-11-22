import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arunivo_app/app/main_shell.dart';
import 'package:arunivo_app/core/theme/app_theme.dart';
import 'package:arunivo_app/features/blood_requests/data/blood_state_controller.dart';
import 'package:arunivo_app/features/blood_requests/data/hospital_directory_service.dart';
import 'package:arunivo_app/features/blood_requests/data/models/blood_request_model.dart';
import 'package:arunivo_app/features/blood_requests/presentation/screens/blood_support_placeholder_screen.dart';
import 'package:arunivo_app/features/blood_requests/presentation/screens/donation_tracking_screen.dart';
import 'package:arunivo_app/features/blood_requests/presentation/screens/request_details_screen.dart';
import 'package:arunivo_app/features/blood_requests/presentation/widgets/blood_filter_sheet.dart';
import 'package:arunivo_app/features/blood_requests/presentation/widgets/blood_request_bottom_sheet.dart';
import 'package:arunivo_app/features/donors/presentation/widgets/donor_onboarding_sheet.dart';
import 'package:arunivo_app/features/donors/presentation/widgets/donor_profile_sheet.dart';
import 'package:arunivo_app/features/home/presentation/widgets/home_header.dart';
import 'package:arunivo_app/features/notifications/data/models/app_notification_model.dart';
import 'package:arunivo_app/features/notifications/data/push_notification_controller.dart';
import 'package:arunivo_app/features/notifications/presentation/widgets/notification_center_sheet.dart';

void main() {
  setUp(() {
    BloodStateController().resetDemoState();
    PushNotificationController().resetForTesting();
  });

  void configureTestSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(500, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  Widget buildTestApp({int initialIndex = 2}) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: MainShell(initialIndex: initialIndex),
    );
  }

  group('Blood Support Experience & Navigation Shell Tests', () {
    testWidgets('1. Preserves shared header and 4 bottom destinations intact', (
      WidgetTester tester,
    ) async {
      configureTestSize(tester);
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Verify global HomeHeader is rendered
      expect(find.byType(HomeHeader), findsOneWidget);

      // Verify bottom navigation destinations
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Doctors'), findsOneWidget);
      expect(find.text('Blood'), findsOneWidget);
      expect(find.text('Community'), findsOneWidget);

      // Verify Blood screen is mounted inside shell without duplicate headers
      expect(find.byType(BloodSupportScreen), findsOneWidget);
    });

    testWidgets('2. Hero section displays copy and actions', (
      WidgetTester tester,
    ) async {
      configureTestSize(tester);
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Blood support'), findsOneWidget);
      expect(
        find.text('A connection that could make a difference.'),
        findsOneWidget,
      );
      expect(find.text('Find blood'), findsOneWidget);
      expect(find.text('Be a donor'), findsOneWidget);
    });

    testWidgets(
      '3. "Find blood" opens bottom sheet and submits request immediately active',
      (WidgetTester tester) async {
        configureTestSize(tester);
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        // Tap "Find blood"
        await tester.tap(find.text('Find blood'));
        await tester.pumpAndSettle();

        // Step 1: Requirement
        expect(find.byType(BloodRequestBottomSheet), findsOneWidget);
        expect(find.text('Create Blood Request'), findsOneWidget);
        expect(find.text('Step 1 of 3 • Requirement'), findsOneWidget);

        // Tap Continue to Step 2
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Step 2: Hospital & Contact
        expect(find.text('Step 2 of 3 • Hospital & Contact'), findsOneWidget);

        // Enter hospital name and area
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Hospital Name *'),
          'Chittagong General Hospital',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Area / Thana *'),
          'Anderkilla',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Contact Person Name *'),
          'Mohammad Ali',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Contact Phone Number *'),
          '+880 1819-123456',
        );

        // Tap Continue to Step 3
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Step 3: Review & Consent
        expect(find.text('Step 3 of 3 • Review & Consent'), findsOneWidget);
        expect(
          find.text(
            'Disclaimer: Arunivo coordinates voluntary communication and does not guarantee blood availability.',
          ),
          findsOneWidget,
        );

        // Check authorization consent checkbox
        final checkFinder = find.byType(CheckboxListTile).first;
        await tester.tap(checkFinder);
        await tester.pumpAndSettle();

        // Submit
        await tester.tap(find.text('Submit request'));
        await tester.pumpAndSettle();

        // Verify sheet is closed
        expect(find.byType(BloodRequestBottomSheet), findsNothing);

        // Verify new request appears in feed directly as active request (Manage Request for creator)
        expect(find.text('Chittagong General Hospital'), findsOneWidget);
        expect(find.text('Manage Request'), findsAtLeastNWidgets(1));
      },
    );

    testWidgets('4. "Be a donor" onboarding and profile reuse', (
      WidgetTester tester,
    ) async {
      configureTestSize(tester);
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Initially no profile -> shows "Be a donor"
      expect(find.text('Be a donor'), findsOneWidget);
      await tester.tap(find.text('Be a donor'));
      await tester.pumpAndSettle();

      expect(find.byType(DonorOnboardingBottomSheet), findsOneWidget);
      expect(find.text('Step 1 of 3 • Basic Information'), findsOneWidget);

      // Step 1 to Step 2
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Step 2 of 3 • Donor Information'), findsOneWidget);

      // Step 2 to Step 3
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Step 3 of 3 • Privacy & Consent'), findsOneWidget);

      // Check facility clinical assessment acknowledgement
      final facilityCheck = find.byType(Checkbox).last;
      await tester.tap(facilityCheck);
      await tester.pumpAndSettle();

      // Save donor profile
      await tester.tap(find.text('Save donor profile'));
      await tester.pumpAndSettle();

      // Onboarding sheet closed
      expect(find.byType(DonorOnboardingBottomSheet), findsNothing);

      // Hero button now shows "Donor profile"
      expect(find.text('Donor profile'), findsOneWidget);

      // Tapping "Donor profile" opens DonorProfileSheet (reuse without repeating onboarding)
      await tester.tap(find.text('Donor profile'));
      await tester.pumpAndSettle();

      expect(find.byType(DonorProfileSheet), findsOneWidget);
      expect(find.text('Voluntary Donor Profile'), findsOneWidget);
      expect(find.text('Pritom Dey'), findsOneWidget);
    });

    testWidgets('5. Request context preserved & offer submission tracking', (
      WidgetTester tester,
    ) async {
      configureTestSize(tester);
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Find an active request card and tap "I want to donate"
      final donateButton = find.text('I want to donate').first;
      await tester.tap(donateButton);
      await tester.pumpAndSettle();

      // Onboarding is completed first since profile is empty
      expect(find.byType(DonorOnboardingBottomSheet), findsOneWidget);

      // Complete onboarding
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      final facilityCheck = find.byType(Checkbox).last;
      await tester.tap(facilityCheck);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save donor profile'));
      await tester.pumpAndSettle();

      // Continues directly to DonationOfferBottomSheet for the selected request!
      expect(find.text('Offer Blood Donation'), findsOneWidget);
      expect(find.text('Offer to donate'), findsOneWidget);

      // Submit offer
      await tester.tap(find.text('Offer to donate'));
      await tester.pumpAndSettle();

      // Direct entry to DonationTrackingScreen
      expect(find.byType(DonationTrackingScreen), findsOneWidget);
      expect(find.text('Donation Tracking'), findsOneWidget);
      expect(find.text('Coordination Timeline'), findsOneWidget);
      expect(find.text('Donor View'), findsOneWidget);

      // Pop back to feed
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Selected card action now displays "View my offer" (prevent duplicate offers)
      expect(find.text('View my offer'), findsOneWidget);
    });

    testWidgets('6. View details navigation and tracking flow', (
      WidgetTester tester,
    ) async {
      configureTestSize(tester);
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Tap "View details" on first card
      final viewDetailsButton = find.text('View details').first;
      await tester.tap(viewDetailsButton);
      await tester.pumpAndSettle();

      // Verify RequestDetailsScreen
      expect(find.byType(RequestDetailsScreen), findsOneWidget);
      expect(find.text('Request Details'), findsOneWidget);
      expect(find.text('Request Information'), findsOneWidget);
      expect(find.text('Contact & Coordination Privacy'), findsOneWidget);
    });

    testWidgets(
      '7. Tracking state: donor completion does not auto-fulfill request',
      (WidgetTester tester) async {
        configureTestSize(tester);

        // Setup state with an active offer
        final controller = BloodStateController();
        final request = controller.requests.first;
        controller.saveDonorProfile(
          DonorProfileModel(
            fullName: 'Test Donor',
            phone: '+880 1812-345678',
            district: 'Dhaka',
            area: 'Dhanmondi',
            bloodGroup: 'O+',
            registeredAt: DateTime.now(),
          ),
        );
        controller.submitDonationOffer(
          requestId: request.id,
          donorName: 'Test Donor',
          donorBloodGroup: 'O+',
          donorPhone: '+880 1812-345678',
        );

        final offer = controller.getOfferForRequest(request.id)!;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: DonationTrackingScreen(request: request, offer: offer),
          ),
        );
        await tester.pumpAndSettle();

        // Advance through donor actions sequentially
        // 1. Confirm availability
        await tester.tap(find.text('Confirm Availability with Requester'));
        await tester.pumpAndSettle();

        // 2. Mark on the way
        await tester.tap(find.text('Mark "On the Way"'));
        await tester.pumpAndSettle();

        // 3. Report arrival
        await tester.tap(find.text('Report Arrival at Hospital'));
        await tester.pumpAndSettle();

        // 4. Report donation started
        await tester.tap(find.text('Report Donation Started'));
        await tester.pumpAndSettle();

        // 5. Report donation completed
        await tester.tap(find.text('Report Donation Completed'));
        await tester.pumpAndSettle();

        // Verify donor offer progress is completed
        expect(
          find.text(
            'Donation reported complete. Awaiting requester receipt acknowledgement.',
          ),
          findsOneWidget,
        );

        // Verify request is STILL active (not auto-fulfilled by single donor self-report)
        final updatedReq = controller.getRequestById(request.id)!;
        expect(updatedReq.status, BloodRequestStatus.active);
      },
    );

    testWidgets(
      '8. Real Filter button opens BloodFilterSheet and filters feed',
      (WidgetTester tester) async {
        configureTestSize(tester);
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        // Verify the real Filter button is present
        final filterButton = find.text('Filter');
        expect(filterButton, findsOneWidget);

        // Open bottom filter panel
        await tester.tap(filterButton);
        await tester.pumpAndSettle();

        // Verify BloodFilterSheet content
        expect(find.byType(BloodFilterSheet), findsOneWidget);
        expect(find.text('Filter Blood Requests'), findsOneWidget);
        expect(find.text('Reset All'), findsOneWidget);
        expect(find.text('Blood Group'), findsOneWidget);
        expect(find.text('District / Area'), findsOneWidget);
        expect(find.text('Urgency Level'), findsOneWidget);
        expect(find.text('Show Requests'), findsOneWidget);

        // Select blood group 'A+'
        await tester.tap(find.widgetWithText(FilterChip, 'A+'));
        await tester.pumpAndSettle();

        // Apply filters
        await tester.tap(find.text('Show Requests'));
        await tester.pumpAndSettle();

        // BloodFilterSheet is closed
        expect(find.byType(BloodFilterSheet), findsNothing);

        // Active removable tag is visible
        expect(find.text('Group: A+'), findsOneWidget);
        expect(find.text('Clear All'), findsOneWidget);

        // Clear the filter
        await tester.tap(find.text('Clear All'));
        await tester.pumpAndSettle();

        expect(find.text('Group: A+'), findsNothing);
      },
    );

    testWidgets(
      '9. End-to-end Two-Way Handshake, 90-day Cooldown & Certificate auto-generation',
      (WidgetTester tester) async {
        final controller = BloodStateController();
        final initialHistoryCount = controller.donationHistory.length;

        // 1. Save eligible donor profile
        controller.saveDonorProfile(
          DonorProfileModel(
            fullName: 'Pritom Dey',
            phone: '+880 1812-345678',
            district: 'Dhaka',
            area: 'Bakshibazar',
            bloodGroup: 'O+',
            hasNotDonatedBefore: true,
            registeredAt: DateTime.now(),
          ),
        );
        expect(controller.currentDonorProfile!.isEligibleByCooldown, isTrue);

        // 2. Submit offer on REQ-BD-101 (2 units requested, 1 already collected)
        controller.submitDonationOffer(
          requestId: 'REQ-BD-101',
          donorName: 'Pritom Dey',
          donorBloodGroup: 'O+',
          donorPhone: '+880 1812-345678',
        );

        var offer = controller.getOfferForRequest('REQ-BD-101')!;
        // Initially offerSent -> contact is masked
        expect(offer.isContactRevealed, isFalse);

        // 3. Requester accepts offer -> Two-Way Handshake unlocks contact
        controller.acceptOffer(offer.id);
        offer = controller.getOfferForRequest('REQ-BD-101')!;
        expect(offer.progress, DonationOfferProgress.coordinationConfirmed);
        expect(offer.isContactRevealed, isTrue);

        // 4. Requester confirms Blood Received -> auto-generates certificate & triggers 90-day cooldown
        controller.updateReceiptConfirmation(
          'REQ-BD-101',
          BloodReceiptConfirmation.bloodReceived,
          thankYouMessage: 'অসংখ্য ধন্যবাদ আপনার মহৎ রক্তদানের জন্য।',
        );

        final updatedReq = controller.getRequestById('REQ-BD-101')!;
        expect(updatedReq.unitsCollected, 2);
        expect(updatedReq.status, BloodRequestStatus.fulfilled);
        expect(controller.donationHistory.length, initialHistoryCount + 1);
        expect(
          controller.donationHistory.first.thankYouNote,
          'অসংখ্য ধন্যবাদ আপনার মহৎ রক্তদানের জন্য।',
        );

        // Donor is now in 90-day recovery cooldown & active offers are cleared
        expect(controller.currentDonorProfile!.isEligibleByCooldown, isFalse);
        expect(controller.currentDonorProfile!.cooldownDaysRemaining, 90);
        expect(controller.activeOffers, isEmpty);
      },
    );

    testWidgets(
      '10. 64-District Hospital Directory & Autocomplete auto-fills District and Area',
      (WidgetTester tester) async {
        configureTestSize(tester);
        final service = HospitalDirectoryService.instance;

        // Verify 100% 64-district coverage & 250 verified hospitals
        expect(HospitalDirectoryService.all64Districts.length, 64);
        expect(service.hospitals.length, 250);
        for (final district in HospitalDirectoryService.all64Districts) {
          final matches = service.hospitals
              .where((h) => h.district == district)
              .toList();
          expect(
            matches.isNotEmpty,
            isTrue,
            reason: 'Missing hospital coverage for district: $district',
          );
        }

        // Verify alias & Bangla search accuracy across Tier 1 & Tier 2
        expect(
          service.search('DMCH').first.name,
          'Dhaka Medical College Hospital (DMCH)',
        );
        expect(
          service.search('পিজি').first.name,
          'Bangabandhu Sheikh Mujib Medical University (BSMMU / PG Hospital)',
        );
        expect(
          service.search('JIMCH').first.name,
          'Jahurul Islam Medical College & Hospital',
        );
        expect(
          service.search('CMH Savar').first.name,
          'Combined Military Hospital (CMH) Savar',
        );
        expect(
          service.search('Feni').first.district,
          'Feni',
        );

        // Open BloodRequestBottomSheet and test live autocomplete auto-fill
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: BloodSupportScreen()),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Find blood'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Type 'RMCH' in Hospital Name *
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Hospital Name *'),
          'RMCH',
        );
        await tester.pumpAndSettle();

        // Suggestion should appear
        expect(
          find.text('Verified Hospitals (Tap to auto-fill)'),
          findsOneWidget,
        );
        expect(
          find.text('Rajshahi Medical College Hospital (RMCH)'),
          findsOneWidget,
        );

        // Tap the suggestion
        await tester.tap(
          find.text('Rajshahi Medical College Hospital (RMCH)'),
        );
        await tester.pumpAndSettle();

        // Verify Verified badge and auto-filled Area & District
        expect(
          find.textContaining(
            'Verified Govt. Medical • Auto-filled Laxmipur, Rajshahi',
          ),
          findsOneWidget,
        );
        expect(find.text('Laxmipur'), findsOneWidget);
      },
    );

    testWidgets(
      '11. Real-world guards: self-request management, exchange confirmation, certificates & edit sheet in DonorProfileSheet',
      (WidgetTester tester) async {
        configureTestSize(tester);
        final controller = BloodStateController();

        // Register an AB+ donor (not a direct match for O+ request REQ-BD-101)
        controller.saveDonorProfile(
          DonorProfileModel(
            fullName: 'Tanvir Ahmed',
            phone: '+880 1715-998877',
            district: 'Dhaka',
            area: 'Dhanmondi',
            bloodGroup: 'AB+',
            hasNotDonatedBefore: false,
            lastDonationDate: '10 Jan 2025',
            registeredAt: DateTime.now(),
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: BloodSupportScreen()),
          ),
        );
        await tester.pumpAndSettle();

        // 1. User's own active request (REQ-BD-102) displays 'Manage Request' instead of 'I want to donate'
        expect(find.text('Manage Request'), findsOneWidget);

        // 2. Tap 'I want to donate' on REQ-BD-101 (O+ request) with AB+ donor
        await tester.tap(find.text('I want to donate').first);
        await tester.pumpAndSettle();

        // Exchange Donation Mode warning & mandatory confirmation checkbox appear
        expect(
          find.textContaining('Exchange Donation Mode (AB+ for O+'),
          findsOneWidget,
        );
        expect(
          find.textContaining(
            'I confirm this hospital accepts Blood Bank Exchange (AB+ for O+).',
          ),
          findsOneWidget,
        );

        // Close offer sheet
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // 3. Open 'Donor profile' from Hero section -> verify Verified Certificates & Edit Donor Profile
        await tester.tap(find.text('Donor profile'));
        await tester.pumpAndSettle();

        expect(find.byType(DonorProfileSheet), findsOneWidget);
        expect(find.text('Verified Certificates'), findsOneWidget);
        expect(find.text('Certificate'), findsWidgets);

        // Tap 'Edit Donor Profile' -> opens DonorProfileEditSheet with saved donor name
        await tester.tap(find.text('Edit Donor Profile'));
        await tester.pumpAndSettle();

        expect(find.text('Tanvir Ahmed'), findsOneWidget);
      },
    );

    test(
      '12. Complete E2E lifecycle: Post -> Multi-Offer (Deferral & Fraud) -> Handshake -> Donation -> 90-Day Cooldown -> Post-90-Day Re-eligibility',
      () {
        final controller = BloodStateController();
        controller.resetDemoState();

        // 1. Register an eligible B+ donor in Dhaka
        controller.saveDonorProfile(
          DonorProfileModel(
            fullName: 'Kamrul Hasan Sowrub',
            phone: '+880 1711-223344',
            district: 'Dhaka',
            area: 'Bakshibazar',
            bloodGroup: 'B+',
            hasNotDonatedBefore: true,
            willingToBeContacted: true,
            registeredAt: DateTime.now(),
          ),
        );
        expect(controller.currentDonorProfile!.isEligibleByCooldown, isTrue);
        expect(controller.currentDonorProfile!.cooldownDaysRemaining, 0);

        // 2. Post an urgent B+ blood request (1 unit)
        final req = BloodRequestModel(
          id: 'REQ-E2E-LIFECYCLE',
          creatorUserId: 'requester_user_1',
          bloodGroup: 'B+',
          componentType: 'Whole Blood',
          patientCondition: 'Emergency Cardiac Surgery',
          unitsRequested: 1,
          hospitalName: 'Dhaka Medical College Hospital (DMCH)',
          district: 'Dhaka',
          area: 'Bakshibazar',
          requiredDate: DateTime.now().add(const Duration(hours: 6)),
          requiredTime: 'Within 6 Hours',
          urgency: BloodUrgencyLevel.urgent,
          status: BloodRequestStatus.active,
          contactName: 'Pritom Dey',
          contactPhone: '+880 1819-001122',
          relationshipToPatient: 'Brother',
          createdAt: DateTime.now(),
        );
        controller.addBloodRequest(req);
        expect(controller.getRequestById('REQ-E2E-LIFECYCLE')!.isPastDue, isFalse);

        // 3. First donor offer is medically deferred at screening
        controller.submitDonationOffer(
          requestId: 'REQ-E2E-LIFECYCLE',
          donorName: 'Deferred Donor',
          donorBloodGroup: 'B+',
          donorPhone: '+880 1700-000001',
        );
        final deferredOfferId = controller.offers.first.id;
        controller.markMedicallyDeferred(
          deferredOfferId,
          reason: 'Low hemoglobin at hospital screening',
        );
        expect(
          controller.offers
              .firstWhere((o) => o.id == deferredOfferId)
              .progress,
          DonationOfferProgress.unableToProceed,
        );
        expect(
          controller.getRequestById('REQ-E2E-LIFECYCLE')!.status,
          BloodRequestStatus.active,
        );

        // 4. Second donor offer is flagged by Anti-Scam Shield
        controller.submitDonationOffer(
          requestId: 'REQ-E2E-LIFECYCLE',
          donorName: 'Scam Actor',
          donorBloodGroup: 'B+',
          donorPhone: '+880 1700-000002',
        );
        final fraudOfferId = controller.offers.first.id;
        controller.reportOfferFraud(
          fraudOfferId,
          'Demanded advance bKash money before coming',
        );
        final fraudOffer =
            controller.offers.firstWhere((o) => o.id == fraudOfferId);
        expect(fraudOffer.isFlaggedFraud, isTrue);
        expect(fraudOffer.progress, DonationOfferProgress.withdrawn);

        // 5. Third (real) donor submits offer -> prioritized over deferred/withdrawn offers
        controller.submitDonationOffer(
          requestId: 'REQ-E2E-LIFECYCLE',
          donorName: 'Kamrul Hasan Sowrub',
          donorBloodGroup: 'B+',
          donorPhone: '+880 1711-223344',
          preferredArrivalTime: 'Within 1 hour',
        );
        final realOfferId = controller.offers.first.id;
        var activeOffer = controller.getOfferForRequest('REQ-E2E-LIFECYCLE')!;
        expect(activeOffer.id, realOfferId);
        expect(activeOffer.isContactRevealed, isFalse);

        // 6. Requester accepts offer -> Two-Way Handshake unlocks contact
        controller.acceptOffer(realOfferId);
        activeOffer = controller.getOfferForRequest('REQ-E2E-LIFECYCLE')!;
        expect(
          activeOffer.progress,
          DonationOfferProgress.coordinationConfirmed,
        );
        expect(activeOffer.isContactRevealed, isTrue);

        // 7. Donor progresses through hospital arrival & donation stages
        controller.updateOfferProgress(
          realOfferId,
          DonationOfferProgress.onTheWay,
          'Departed for DMCH.',
        );
        controller.updateOfferProgress(
          realOfferId,
          DonationOfferProgress.arrivedAtHospital,
          'Reached DMCH Blood Bank.',
        );
        controller.updateOfferProgress(
          realOfferId,
          DonationOfferProgress.donationStarted,
          'Cross-matching passed, donation started.',
        );
        controller.updateOfferProgress(
          realOfferId,
          DonationOfferProgress.donationReportedComplete,
          '1 unit whole blood donated.',
        );
        // Request remains active until requester confirms receipt
        expect(
          controller.getRequestById('REQ-E2E-LIFECYCLE')!.status,
          BloodRequestStatus.active,
        );

        // 8. Requester confirms Blood Received -> fulfills request, issues certificate, starts 90-day cooldown
        controller.updateReceiptConfirmation(
          'REQ-E2E-LIFECYCLE',
          BloodReceiptConfirmation.bloodReceived,
          thankYouMessage: 'অশেষ ধন্যবাদ ভাইয়া!',
        );
        final fulfilledReq = controller.getRequestById('REQ-E2E-LIFECYCLE')!;
        expect(fulfilledReq.status, BloodRequestStatus.fulfilled);
        expect(fulfilledReq.unitsCollected, 1);
        expect(controller.activeOffers, isEmpty);

        // Verify 90-day cooldown is now active (Day 0 -> 90 days remaining)
        expect(controller.currentDonorProfile!.isEligibleByCooldown, isFalse);
        expect(controller.currentDonorProfile!.cooldownDaysRemaining, 90);

        // 9. Simulate Day 45 of cooldown -> still ineligible (45 days remaining)
        controller.updateDonorProfile(
          lastDonatedAt: DateTime.now().subtract(const Duration(days: 45)),
          hasNotDonatedBefore: false,
        );
        expect(controller.currentDonorProfile!.isEligibleByCooldown, isFalse);
        expect(controller.currentDonorProfile!.cooldownDaysRemaining, 45);

        // 10. Simulate Day 91 (after 90-day cooldown expires) -> eligible again!
        controller.updateDonorProfile(
          lastDonatedAt: DateTime.now().subtract(const Duration(days: 91)),
          hasNotDonatedBefore: false,
        );
        expect(controller.currentDonorProfile!.isEligibleByCooldown, isTrue);
        expect(controller.currentDonorProfile!.cooldownDaysRemaining, 0);
        expect(
          controller.currentDonorProfile!.cooldownStatusLabel,
          'Ready to Donate',
        );
      },
    );

    testWidgets(
      '13. Blood Push Notification Center: unread bell badge, foreground banner, and deep routing to RequestDetailsScreen',
      (WidgetTester tester) async {
        configureTestSize(tester);
        final pushCtrl = PushNotificationController();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MainShell(initialIndex: 2),
          ),
        );
        await tester.pumpAndSettle();

        expect(pushCtrl.unreadCount, 0);

        // Deliver a real-time blood offer push notification
        pushCtrl.deliverLocalPushNotification(
          AppNotificationModel(
            id: 'NOTIF-TEST-101',
            userId: 'default_user',
            type: 'offer_submitted',
            title: '🩸 নতুন রক্তদানের অফার এসেছে (O+)!',
            body:
                'Kamrul Hasan আপনার Dhaka Medical College Hospital-এর রক্তের রিকোয়েস্টে অফার পাঠিয়েছেন।',
            requestId: 'REQ-BD-101',
            createdAt: DateTime.now(),
          ),
        );
        await tester.pumpAndSettle();

        // Unread badge increments and foreground banner appears
        expect(pushCtrl.unreadCount, 1);
        expect(find.text('1'), findsWidgets);

        // Tap the notification bell in HomeHeader -> opens NotificationCenterSheet
        await tester.tap(find.byKey(const Key('home_notification_bell')));
        await tester.pumpAndSettle();

        expect(find.byType(NotificationCenterSheet), findsOneWidget);
        expect(find.text('Blood Notifications'), findsOneWidget);
        expect(find.text('1 new'), findsOneWidget);
        expect(
          find.text('🩸 নতুন রক্তদানের অফার এসেছে (O+)!'),
          findsWidgets,
        );

        // Tap the notification item -> marks as read and deep-routes to RequestDetailsScreen
        await tester.tap(
          find.text(
            'Kamrul Hasan আপনার Dhaka Medical College Hospital-এর রক্তের রিকোয়েস্টে অফার পাঠিয়েছেন।',
          ).last,
        );
        await tester.pumpAndSettle();

        expect(pushCtrl.unreadCount, 0);
        expect(find.byType(RequestDetailsScreen), findsOneWidget);
      },
    );
  });
}
