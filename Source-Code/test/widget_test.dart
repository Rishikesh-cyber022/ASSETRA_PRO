import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/core/theme/app_spacing.dart';
import 'package:rainwater_calculator/core/theme/app_theme.dart';
import 'package:rainwater_calculator/core/utils/auth_validators.dart';
import 'package:rainwater_calculator/features/activities/domain/entities/community_activity.dart';
import 'package:rainwater_calculator/features/assets/domain/entities/community_asset.dart';
import 'package:rainwater_calculator/features/assets/domain/validators/asset_validators.dart';
import 'package:rainwater_calculator/features/assets/presentation/providers/asset_provider.dart';
import 'package:rainwater_calculator/features/assets/presentation/screens/asset_form_screen.dart';
import 'package:rainwater_calculator/features/assets/presentation/widgets/asset_card.dart';
import 'package:rainwater_calculator/features/auth/domain/entities/app_user.dart';
import 'package:rainwater_calculator/features/auth/presentation/providers/auth_provider.dart';
import 'package:rainwater_calculator/features/dashboard/presentation/screens/community_hub_screen.dart';
import 'package:rainwater_calculator/features/dashboard/presentation/screens/main_dashboard_screen.dart';
import 'package:rainwater_calculator/features/dashboard/presentation/widgets/dashboard_widgets.dart';
import 'package:rainwater_calculator/features/needs/domain/entities/community_need.dart';
import 'package:rainwater_calculator/features/needs/presentation/widgets/need_request_card.dart';
import 'package:rainwater_calculator/features/notifications/domain/entities/app_notification.dart';
import 'package:rainwater_calculator/features/profile/presentation/screens/profile_screen.dart';
import 'package:rainwater_calculator/features/volunteers/domain/entities/volunteer_profile.dart';
import 'package:rainwater_calculator/features/volunteers/presentation/widgets/volunteer_card.dart';
import 'package:rainwater_calculator/services/connectivity_sync_service.dart';
import 'package:rainwater_calculator/services/core_providers.dart';
import 'package:rainwater_calculator/services/firebase_service.dart';
import 'package:rainwater_calculator/services/image_picker_service.dart';
import 'package:rainwater_calculator/services/local_storage_service.dart';
import 'package:rainwater_calculator/utils/harvest_calculator.dart';
import 'package:rainwater_calculator/widgets/assetra_app_header.dart';
import 'package:rainwater_calculator/widgets/assetra_logo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Design system exposes constant Forest Green, Ivory, Gold, and spacing tokens',
      (tester) async {
    final lightTheme = AppTheme.light;
    final darkTheme = AppTheme.dark;

    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        darkTheme: darkTheme,
        home: const Scaffold(body: SizedBox()),
      ),
    );
    await tester.pumpAndSettle();

    expect(lightTheme.colorScheme.primary, AssetraPalette.forestPrimary);
    expect(lightTheme.scaffoldBackgroundColor, AssetraPalette.background);
    expect(lightTheme.extension<AssetraColors>(), AssetraColors.light);
    expect(darkTheme.scaffoldBackgroundColor, AssetraPalette.darkBackground);
    expect(darkTheme.extension<AssetraColors>(), AssetraColors.dark);

    final lightCardShape = lightTheme.cardTheme.shape as RoundedRectangleBorder;
    expect(lightCardShape.borderRadius, AppRadius.lgBorder);
    expect(AppSpacing.screenPadding.left, AppSpacing.xl);
  });

  test('HarvestCalculator computes expected rainwater yield and tank size', () {
    final estimate = HarvestCalculator.compute(
      roofAreaSqM: 100,
      annualRainfallMm: 1000,
      runoffCoefficient: 0.80,
      efficiencyPercent: 85,
    );

    expect(estimate.annualYieldLiters, closeTo(68000, 0.1));
    expect(estimate.recommendedTankLiters, 10000);
    expect(estimate.householdDaysSupply, 340);
  });

  test('CommunityAsset and AppUser serialize and deserialize cleanly', () {
    final asset = CommunityAsset(
      id: 'asset_1',
      name: 'Ward 2 Rain Tank',
      category: AssetCategory.waterAndSanitation,
      description: '10,000L shared cistern',
      locationName: 'North Park',
      latitude: 11.02,
      longitude: 76.96,
      condition: AssetCondition.excellent,
      availability: AssetAvailability.available,
      ownerId: 'u1',
      ownerName: 'Asha',
      updatedAt: DateTime(2026, 12, 31),
    );

    final roundTripAsset = CommunityAsset.fromMap(asset.toMap());
    expect(roundTripAsset.name, 'Ward 2 Rain Tank');
    expect(roundTripAsset.category, AssetCategory.waterAndSanitation);

    final user = AppUser(
      id: 'u1',
      name: 'Asha',
      email: 'asha@assetra.org',
      role: UserRole.admin,
      skills: const ['Coordination', 'Water Audit'],
      createdAt: DateTime(2026, 12, 31),
    );
    final roundTripUser = AppUser.fromMap(user.toMap());
    expect(roundTripUser.isAdmin, isTrue);
    expect(roundTripUser.skills, contains('Water Audit'));
  });

  testWidgets('Splash navigates through Onboarding to Login with AssetraLogo',
      (tester) async {
    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/splash',
        splashDuration: Duration(milliseconds: 40),
        listenConnectivity: false,
      ),
    );

    expect(find.byType(AssetraLogo), findsOneWidget);
    expect(find.text('ASSETRA'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('Catalog Every Shared Local Asset'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Assetra'), findsOneWidget);
    expect(find.byType(AssetraLogo), findsOneWidget);
  });

  testWidgets('Login validates inputs and Guest enters 5-tab Community Shell',
      (tester) async {
    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/login',
        listenConnectivity: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sign In to Assetra'));
    await tester.tap(find.text('Sign In to Assetra'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);

    await tester.ensureVisible(find.text('Admin'));
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(AssetraAppHeader), findsOneWidget);
    expect(find.text('Registered Assets'), findsOneWidget);

    // Toggle theme via AssetraAppHeader and verify switch between light & dark.
    final toggleBtn = find.byIcon(Icons.dark_mode_rounded);
    expect(toggleBtn, findsOneWidget);
    await tester.tap(toggleBtn);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);

    // Navigate to Assets tab -> Register new Asset -> Verify listing.
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('Assets')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Community Asset Register'), findsOneWidget);

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    final formScrollable = find
        .descendant(
          of: find.byType(AssetFormScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Asset Name'),
      200,
      scrollable: formScrollable,
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Asset Name'),
      'Solar Charging Kiosk',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Description & Usage Notes'),
      200,
      scrollable: formScrollable,
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description & Usage Notes'),
      'Public 4-port community solar charger',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Location / Address / Landmark'),
      200,
      scrollable: formScrollable,
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location / Address / Landmark'),
      'East Plaza',
    );
    await tester.scrollUntilVisible(
      find.text('Register Asset'),
      200,
      scrollable: formScrollable,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Register Asset'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Register Asset'));
    await tester.pumpAndSettle();

    expect(find.text('Solar Charging Kiosk'), findsOneWidget);

    // Navigate to Community Hub -> Admin visible -> Learning & Estimator.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Community'),
      ),
    );
    await tester.pumpAndSettle();

    final hubScrollable = find
        .descendant(
          of: find.byType(CommunityHubScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Admin Dashboard'),
      200,
      scrollable: hubScrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('Admin Dashboard'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Learning & Estimator'),
      -200,
      scrollable: hubScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learning & Estimator'));
    await tester.pumpAndSettle();
    expect(find.text('Learning & Guidance Centre'), findsAtLeastNWidgets(1));

    await tester.tap(find.text('Estimator'));
    await tester.pumpAndSettle();
    expect(find.text('ESTIMATED ANNUAL RAINWATER POTENTIAL'), findsOneWidget);
  });

  testWidgets('Phone viewport renders cleanly with Community Needs submission',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/home',
        listenConnectivity: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AssetraAppHeader), findsOneWidget);

    // Scroll dashboard to Submit Need quick action and open Community Needs.
    final dashScrollable = find
        .descendant(
          of: find.byType(MainDashboardScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Submit Need'),
      120,
      scrollable: dashScrollable,
    );
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(
      tester.element(find.text('Submit Need')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Need'));
    await tester.pumpAndSettle();

    expect(find.text('Community Needs'), findsAtLeastNWidgets(1));
    await tester.tap(find.text('New Need'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Request Title'),
      'Fix Park Water Tap',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location / Landmark'),
      'West Gate',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Details & Impact'),
      'Tap valve dripping continuously after storms.',
    );
    final submitBtn = find.widgetWithText(FilledButton, 'Submit Request').last;
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('Fix Park Water Tap'), findsOneWidget);
  });

  testWidgets('Reports render accurate live database totals', (tester) async {
    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/home',
        listenConnectivity: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Reports'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(
      tester.element(find.text('Reports')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();

    expect(find.text('Live Database Totals'), findsOneWidget);
    expect(find.text('Assets by Category'), findsOneWidget);
  });

  test('AuthValidators enforces strict name, email, complexity, and reset rules', () {
    expect(AuthValidators.validateName(''), isNotNull);
    expect(AuthValidators.validateName('1234'), isNotNull);
    expect(AuthValidators.validateName('Asha Verma'), isNull);

    expect(AuthValidators.validateEmail('invalid-email'), isNotNull);
    expect(AuthValidators.validateEmail('user@domain'), isNotNull);
    expect(AuthValidators.validateEmail('asha@assetra.org'), isNull);

    expect(
      AuthValidators.validatePassword('abcdef', requireComplexity: true),
      isNotNull,
    );
    expect(
      AuthValidators.validatePassword('Assetra9', requireComplexity: true),
      isNull,
    );

    expect(AuthValidators.evaluatePassword('abc').label, 'Weak');
    expect(AuthValidators.evaluatePassword('Assetra9!').label, 'Strong');
    expect(
      AuthValidators.validateConfirmPassword('one', 'two'),
      'Passwords do not match',
    );
    expect(AuthValidators.validateResetCode('246810'), isNull);
  });

  testWidgets('Register screen validates fields, updates strength meter, and creates account',
      (tester) async {
    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/login',
        listenConnectivity: false,
      ),
    );
    await tester.pumpAndSettle();

    final loginScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Create Account'),
      200,
      scrollable: loginScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Join Assetra'), findsOneWidget);

    final regScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Create Account'),
      250,
      scrollable: regScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your full name'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Full Name'),
      -250,
      scrollable: regScroll,
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Karthik Nair',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'karthik@assetra.org',
    );
    await tester.scrollUntilVisible(
      find.text('Volunteer'),
      200,
      scrollable: regScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volunteer'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Password'),
      200,
      scrollable: regScroll,
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'GreenAsset9!',
    );
    await tester.pumpAndSettle();
    expect(find.text('Strong'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      200,
      scrollable: regScroll,
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'GreenAsset9!',
    );

    final submitReg = find.widgetWithText(FilledButton, 'Create Account');
    await tester.scrollUntilVisible(submitReg, 200, scrollable: regScroll);
    await tester.pumpAndSettle();
    await tester.tap(submitReg);
    await tester.pumpAndSettle();

    expect(find.text('Hello, Karthik Nair'), findsOneWidget);
    expect(find.text('Volunteer'), findsAtLeastNWidgets(1));
  });

  testWidgets('ForgotPassword validates two-step recovery and returns to Login',
      (tester) async {
    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/login',
        listenConnectivity: false,
      ),
    );
    await tester.pumpAndSettle();

    final loginScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Forgot Password?'),
      200,
      scrollable: loginScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    expect(find.text('Recover Access'), findsOneWidget);
    expect(find.text('Verify Email'), findsOneWidget);

    final fpScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Send Recovery Instructions'),
      200,
      scrollable: fpScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send Recovery Instructions'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Registered Email'),
      'member@assetra.org',
    );
    await tester.tap(find.text('Send Recovery Instructions'));
    await tester.pumpAndSettle();

    expect(find.text('Reset Password'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Reset Code (246810 offline)'),
      '246810',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'New Password'),
      'ForestGold7!',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Confirm New Password'),
      200,
      scrollable: fpScroll,
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm New Password'),
      'ForestGold7!',
    );

    final confirmResetBtn = find.widgetWithText(FilledButton, 'Confirm New Password');
    await tester.scrollUntilVisible(
      confirmResetBtn,
      200,
      scrollable: fpScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(confirmResetBtn);
    await tester.pumpAndSettle();

    expect(find.text('Access Community Asset Register'), findsOneWidget);
  });

  testWidgets(
      'Dashboard renders summary cards, quick actions, recent activities, and community updates from real database data',
      (tester) async {
    final now = DateTime(2026, 12, 31, 14, 0);
    final seededUser = AppUser(
      id: 'user_1',
      name: 'Meera Iyer',
      email: 'meera@assetra.org',
      role: UserRole.volunteer,
      neighborhood: 'Ward 3 · Cedar Park',
      createdAt: now,
    );
    final seededAsset = CommunityAsset(
      id: 'asset_real_1',
      name: 'Cedar Park Cistern',
      category: AssetCategory.waterAndSanitation,
      description: '15,000L community rainwater reservoir',
      locationName: 'Cedar Park Gate',
      latitude: 11.018,
      longitude: 76.956,
      condition: AssetCondition.excellent,
      availability: AssetAvailability.available,
      ownerId: 'user_1',
      ownerName: 'Meera Iyer',
      updatedAt: now,
    );
    final seededNeed = CommunityNeed(
      id: 'need_real_1',
      title: 'Replace Filter Mesh',
      category: 'Water & Drainage',
      description: 'First-flush mesh screen needs cleaning before rains.',
      locationName: 'Cedar Park Gate',
      priority: NeedPriority.high,
      status: NeedStatus.open,
      requesterId: 'user_2',
      requesterName: 'Arun',
      createdAt: now.subtract(const Duration(hours: 2)),
    );
    const seededVolunteer = VolunteerProfile(
      id: 'vol_1',
      userId: 'user_1',
      name: 'Meera Iyer',
      skills: ['Water Audit'],
      availability: 'Weekends',
      neighborhood: 'Ward 3',
      contactInfo: 'meera@assetra.org',
      isAvailableNow: true,
      activitiesCompleted: 2,
    );
    final seededActivity = CommunityActivity(
      id: 'act_real_1',
      title: 'Rain Tank Inspection Drive',
      category: 'Water Audit',
      description: 'Inspect filter mesh and overflow trench.',
      locationName: 'Cedar Park Gate',
      scheduledAt: now.add(const Duration(days: 1)),
      organizerId: 'user_2',
      organizerName: 'Arun',
      participantIds: const ['user_2'],
      participantNames: const ['Arun'],
    );
    final seededNotification = AppNotification(
      id: 'notif_real_1',
      title: 'Cistern Verified Available',
      body: 'Cedar Park Cistern passed monthly quality check.',
      type: NotificationType.asset,
      createdAt: now.subtract(const Duration(minutes: 30)),
      targetRoute: '/assets/asset_real_1',
    );

    SharedPreferences.setMockInitialValues({
      'assetra_current_user_v2': jsonEncode(seededUser.toMap()),
      'assetra_community_assets_v1': jsonEncode([seededAsset.toMap()]),
      'assetra_community_needs_v1': jsonEncode([seededNeed.toMap()]),
      'assetra_volunteers_v1': jsonEncode([seededVolunteer.toMap()]),
      'assetra_community_activities_v1': jsonEncode([seededActivity.toMap()]),
      'assetra_notifications_v1': jsonEncode([seededNotification.toMap()]),
    });

    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/home',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    // Hero greeting & real readiness ratio from seeded DB.
    expect(find.text('Hello, Meera Iyer'), findsOneWidget);
    expect(find.text('1 of 1 available'), findsOneWidget);

    // Real summary counts (scroll slightly to reveal both KPI rows on 800x600).
    expect(find.text('Registered Assets'), findsOneWidget);
    expect(find.text('1 open requests'), findsOneWidget);

    final dashScroll = find
        .descendant(
          of: find.byType(MainDashboardScreen),
          matching: find.byType(Scrollable),
        )
        .first;

    await tester.scrollUntilVisible(
      find.text('1 available now'),
      120,
      scrollable: dashScroll,
    );
    await tester.pumpAndSettle();
    expect(find.text('1 available now'), findsOneWidget);

    // Scroll through Quick Actions, Recent Activities, and Community Updates.
    await tester.scrollUntilVisible(
      find.text('Recent Activities'),
      140,
      scrollable: dashScroll,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Recent Activities')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(DashboardActivityTile),
        matching: find.text('Rain Tank Inspection Drive'),
      ),
      findsOneWidget,
    );
    expect(find.text('1 joined'), findsAtLeastNWidgets(1));

    // Join the activity directly from the dashboard card and verify real update.
    await Scrollable.ensureVisible(
      tester.element(find.text('Join')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();
    expect(find.text('Joined'), findsOneWidget);
    expect(find.text('2 joined'), findsAtLeastNWidgets(1));

    await tester.scrollUntilVisible(
      find.text('Community Updates'),
      140,
      scrollable: dashScroll,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Community Updates')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(DashboardUpdateTile),
        matching: find.text('Cistern Verified Available'),
      ),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Replace Filter Mesh'),
      120,
      scrollable: dashScroll,
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(DashboardUpdateTile),
        matching: find.text('Replace Filter Mesh'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'Bottom navigation displays Home, Assets, Community, Activities, and Profile with smooth transitions',
      (tester) async {
    final now = DateTime(2026, 12, 31, 14, 0);
    final seededUser = AppUser(
      id: 'user_nav_1',
      name: 'Riya Sen',
      email: 'riya@assetra.org',
      role: UserRole.resident,
      createdAt: now,
    );
    final upcomingActivity = CommunityActivity(
      id: 'act_nav_1',
      title: 'Solar Pump Check',
      category: 'Maintenance Drive',
      description: 'Inspect inverter and community solar batteries.',
      locationName: 'South Courtyard',
      scheduledAt: now.add(const Duration(days: 2)),
      organizerId: 'user_nav_1',
      organizerName: 'Riya Sen',
      participantIds: const ['user_nav_1'],
      participantNames: const ['Riya Sen'],
    );

    SharedPreferences.setMockInitialValues({
      'assetra_current_user_v2': jsonEncode(seededUser.toMap()),
      'assetra_community_activities_v1': jsonEncode([upcomingActivity.toMap()]),
    });

    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/home',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    expect(navBar, findsOneWidget);

    for (final label in ['Home', 'Assets', 'Community', 'Activities', 'Profile']) {
      expect(find.descendant(of: navBar, matching: find.text(label)), findsOneWidget);
    }

    // Modern icons for all 5 tabs plus upcoming activity badge inside NavigationBar.
    expect(
      find.descendant(of: navBar, matching: find.byIcon(Icons.home_rounded)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: navBar,
        matching: find.byIcon(Icons.inventory_2_outlined),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.byIcon(Icons.groups_2_outlined)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: navBar,
        matching: find.byIcon(Icons.event_available_outlined),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: navBar,
        matching: find.byIcon(Icons.account_circle_outlined),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('1')),
      findsOneWidget,
    );

    // Switch to Community tab (includes preserved Community Map route).
    await tester.tap(find.descendant(of: navBar, matching: find.text('Community')));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pumpAndSettle();
    expect(find.text('Community Services'), findsOneWidget);
    expect(find.text('Community Map'), findsOneWidget);
    expect(
      find.descendant(of: navBar, matching: find.byIcon(Icons.groups_2_rounded)),
      findsOneWidget,
    );

    // Switch to Activities tab with smooth transition & verify header + data.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Activities')));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pumpAndSettle();
    expect(find.text('Community Activity Tracker'), findsOneWidget);
    expect(find.text('Solar Pump Check'), findsOneWidget);
    expect(
      find.descendant(
        of: navBar,
        matching: find.byIcon(Icons.event_available_rounded),
      ),
      findsOneWidget,
    );

    // Switch to Profile tab and verify consistent AssetraAppHeader + Profile content.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Profile')));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pumpAndSettle();
    expect(find.byType(AssetraAppHeader), findsOneWidget);
    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(
      find.descendant(
        of: navBar,
        matching: find.byIcon(Icons.account_circle_rounded),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'Asset cards display modern image/category icons, location details, and availability badges cleanly on phone viewport',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late File tempImage;
    await tester.runAsync(() async {
      final dir = await Directory.systemTemp.createTemp('assetra_card_test_');
      tempImage = File('${dir.path}/sample_asset.png');
      // Valid 1x1 transparent PNG bytes.
      const pngBytes = <int>[
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
        0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
        0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
        0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
        0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
        0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
      ];
      await tempImage.writeAsBytes(pngBytes, flush: true);
    });
    addTearDown(() {
      if (tempImage.parent.existsSync()) {
        tempImage.parent.deleteSync(recursive: true);
      }
    });

    final now = DateTime(2026, 12, 31, 14, 50);
    final photoAsset = CommunityAsset(
      id: 'asset_photo_1',
      name: 'Cedar Park Cistern',
      category: AssetCategory.waterAndSanitation,
      description: '15,000L community rainwater harvesting reservoir with dual filtration.',
      locationName: 'Cedar Park Gate',
      latitude: 11.0180,
      longitude: 76.9560,
      imagePath: tempImage.path,
      condition: AssetCondition.good,
      availability: AssetAvailability.reserved,
      ownerId: 'u_meera',
      ownerName: 'Meera Iyer',
      updatedAt: now,
    );
    final iconAsset = CommunityAsset(
      id: 'asset_icon_2',
      name: 'North Solar Microgrid',
      category: AssetCategory.energyAndSolar,
      description: 'Shared battery bank powering emergency ward streetlamps.',
      locationName: 'Ward 4 Hub',
      latitude: 11.0245,
      longitude: 76.9612,
      condition: AssetCondition.excellent,
      availability: AssetAvailability.available,
      ownerId: 'u_arun',
      ownerName: 'Arun Das',
      updatedAt: now.subtract(const Duration(hours: 1)),
    );

    SharedPreferences.setMockInitialValues({
      'assetra_community_assets_v1': jsonEncode([
        photoAsset.toMap(),
        iconAsset.toMap(),
      ]),
    });

    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/assets',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.text('2 of 2 registered assets'), findsOneWidget);
    expect(find.byType(AssetCard), findsAtLeastNWidgets(1));
    expect(find.text('Cedar Park Cistern'), findsOneWidget);
    expect(find.text('Cedar Park Gate'), findsOneWidget);
    expect(find.text('11.0180, 76.9560'), findsOneWidget);
    expect(find.text('Reserved'), findsOneWidget);
    expect(find.text('Condition: Good'), findsOneWidget);
    expect(find.text('Meera Iyer'), findsOneWidget);
    expect(find.byIcon(Icons.water_drop_rounded), findsAtLeastNWidgets(1));
    expect(find.byIcon(Icons.bookmark_added_rounded), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    // Scroll to the second card without an image and verify fallback icon visual.
    await tester.scrollUntilVisible(
      find.text('North Solar Microgrid'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Ward 4 Hub'), findsOneWidget);
    expect(find.text('11.0245, 76.9612'), findsOneWidget);
    expect(find.byIcon(Icons.solar_power_rounded), findsAtLeastNWidgets(1));
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

    // Tap the map pin action button inside the location box to jump to Community Map.
    await tester.tap(find.byTooltip('View location on map').last);
    await tester.pumpAndSettle();
    expect(find.text('Community Map'), findsOneWidget);
  });

  test('AssetFormValidators validates name, description, location, coordinates, and status fields',
      () {
    expect(AssetFormValidators.validateName(''), isNotNull);
    expect(AssetFormValidators.validateName('1234'), isNotNull);
    expect(AssetFormValidators.validateName('Solar Pump'), isNull);

    expect(AssetFormValidators.validateDescription('short'), isNotNull);
    expect(
      AssetFormValidators.validateDescription('10,000L neighborhood water tank'),
      isNull,
    );

    expect(AssetFormValidators.validateLocationName('ab'), isNotNull);
    expect(AssetFormValidators.validateLocationName('Ward 3 Plaza'), isNull);

    expect(AssetFormValidators.validateLatitude('95.5'), isNotNull);
    expect(AssetFormValidators.validateLatitude('11.0168'), isNull);

    expect(AssetFormValidators.validateLongitude('-190'), isNotNull);
    expect(AssetFormValidators.validateLongitude('76.9558'), isNull);

    expect(AssetFormValidators.validateCategory(null), isNotNull);
    expect(
      AssetFormValidators.validateCategory(AssetCategory.waterAndSanitation),
      isNull,
    );
    expect(AssetFormValidators.validateCondition(null), isNotNull);
    expect(
      AssetFormValidators.validateCondition(AssetCondition.excellent),
      isNull,
    );
    expect(AssetFormValidators.validateAvailability(null), isNotNull);
    expect(
      AssetFormValidators.validateAvailability(AssetAvailability.reserved),
      isNull,
    );
  });

  testWidgets(
      'Asset registration form validates fields, supports image upload, category, location, condition, and availability',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late File tempImage;
    await tester.runAsync(() async {
      final dir = await Directory.systemTemp.createTemp('assetra_form_test_');
      tempImage = File('${dir.path}/uploaded_tank.png');
      const pngBytes = <int>[
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
        0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
        0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
        0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
        0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
        0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
      ];
      await tempImage.writeAsBytes(pngBytes, flush: true);
    });
    addTearDown(() {
      if (tempImage.parent.existsSync()) {
        tempImage.parent.deleteSync(recursive: true);
      }
    });

    await tester.pumpWidget(
      AssetraApp(
        initialLocation: '/assets',
        listenConnectivity: false,
        providerOverrides: [
          imagePickerServiceProvider.overrideWithValue(
            _StubImagePickerService(tempImage.path),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Register Community Asset'), findsOneWidget);
    expect(find.text('Asset Image Upload'), findsOneWidget);

    // Attach an image via Gallery button and verify preview + Remove toggle appear.
    await tester.tap(find.text('Gallery'));
    await tester.pumpAndSettle();
    expect(find.text('Remove'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    // Trigger validation errors with invalid empty/out-of-range values.
    final formScroll = find
        .descendant(
          of: find.byType(AssetFormScreen),
          matching: find.byType(Scrollable),
        )
        .first;

    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Latitude'),
      200,
      scrollable: formScroll,
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Latitude'), '120');

    await tester.scrollUntilVisible(
      find.text('Register Asset'),
      200,
      scrollable: formScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Register Asset'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Asset Name'),
      -200,
      scrollable: formScroll,
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Enter an asset name (at least 3 characters)'),
      findsOneWidget,
    );

    // Fill valid identity, pick Water & Tanks category, and add description.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Asset Name'),
      'Ward 5 Filtration Tank',
    );
    await tester.scrollUntilVisible(
      find.text('Water & Tanks'),
      160,
      scrollable: formScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Water & Tanks'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Description & Usage Notes'),
      160,
      scrollable: formScroll,
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description & Usage Notes'),
      'Shared 12,000L dual-sand filtered community tank.',
    );

    // Fix latitude via "Use Hub Coords" and enter valid location.
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Location / Address / Landmark'),
      180,
      scrollable: formScroll,
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location / Address / Landmark'),
      'Lotus Garden',
    );
    await tester.ensureVisible(find.text('Use Hub Coords'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use Hub Coords'));
    await tester.pumpAndSettle();

    // Select Condition (Excellent) and Availability (Reserved).
    await tester.scrollUntilVisible(
      find.text('Excellent'),
      180,
      scrollable: formScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excellent'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Reserved'),
      180,
      scrollable: formScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reserved'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Register Asset'),
      180,
      scrollable: formScroll,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Register Asset'));
    await tester.pumpAndSettle();

    expect(find.text('Ward 5 Filtration Tank'), findsOneWidget);
    expect(find.text('Lotus Garden'), findsOneWidget);
    expect(find.text('Reserved'), findsOneWidget);
    expect(find.text('Condition: Excellent'), findsOneWidget);
  });

  testWidgets(
      'Asset detail page shows image preview, complete info, live status updates, and role-gated edit/delete',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late File tempImage;
    await tester.runAsync(() async {
      final dir = await Directory.systemTemp.createTemp('assetra_detail_test_');
      tempImage = File('${dir.path}/detail_cistern.png');
      const pngBytes = <int>[
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
        0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
        0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
        0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
        0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
        0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
      ];
      await tempImage.writeAsBytes(pngBytes, flush: true);
    });
    addTearDown(() {
      if (tempImage.parent.existsSync()) {
        tempImage.parent.deleteSync(recursive: true);
      }
    });

    final now = DateTime(2026, 12, 31, 14, 55);
    final adminUser = AppUser(
      id: 'admin_1',
      name: 'Riya Sen',
      email: 'riya@assetra.org',
      role: UserRole.admin,
      createdAt: now,
    );
    final sampleAsset = CommunityAsset(
      id: 'asset_detail_1',
      name: 'Cedar Park Cistern',
      category: AssetCategory.waterAndSanitation,
      description: '15,000L dual-filtered neighborhood rainwater reservoir.',
      locationName: 'Cedar Park Gate',
      latitude: 11.0180,
      longitude: 76.9560,
      imagePath: tempImage.path,
      condition: AssetCondition.excellent,
      availability: AssetAvailability.available,
      ownerId: 'u_meera',
      ownerName: 'Meera Iyer',
      updatedAt: now,
    );

    SharedPreferences.setMockInitialValues({
      'assetra_current_user_v2': jsonEncode(adminUser.toMap()),
      'assetra_community_assets_v1': jsonEncode([sampleAsset.toMap()]),
    });

    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/assets',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    // Open details page from AssetCard.
    await tester.tap(find.text('Cedar Park Cistern'));
    await tester.pumpAndSettle();

    expect(find.text('Asset Details'), findsOneWidget);
    expect(find.text('Preview'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    // Open fullscreen interactive image preview and close it.
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.byTooltip('Close preview'));
    await tester.pumpAndSettle();

    expect(find.text('Availability: Available'), findsOneWidget);
    expect(find.text('Complete Information'), findsOneWidget);
    expect(find.text('GPS: 11.0180, 76.9560'), findsOneWidget);
    expect(find.text('Meera Iyer'), findsOneWidget);
    expect(find.text('asset_detail_1'), findsOneWidget);

    // Update availability status live via Quick Status Management.
    final detailScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Quick Status Management'),
      180,
      scrollable: detailScroll,
    );
    await tester.pumpAndSettle();
    expect(find.text('Admin Access'), findsOneWidget);

    await tester.ensureVisible(find.text('Maintenance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maintenance'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Availability: Maintenance'),
      -200,
      scrollable: detailScroll,
    );
    await tester.pumpAndSettle();
    expect(find.text('Availability: Maintenance'), findsOneWidget);

    // Authorized delete removes the asset and returns to the register.
    await tester.scrollUntilVisible(
      find.text('Delete Asset'),
      200,
      scrollable: detailScroll,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete Asset'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Asset?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('No community assets registered yet'), findsOneWidget);
  });

  testWidgets(
      'Resident without ownership sees read-only Asset details without edit/delete actions',
      (tester) async {
    final now = DateTime(2026, 12, 31, 14, 55);
    final residentUser = AppUser(
      id: 'res_other',
      name: 'Kiran Rao',
      email: 'kiran@assetra.org',
      role: UserRole.resident,
      createdAt: now,
    );
    final otherAsset = CommunityAsset(
      id: 'asset_ro_1',
      name: 'West Borewell Pump',
      category: AssetCategory.waterAndSanitation,
      description: 'Community shared drinking water handpump.',
      locationName: 'West Gate',
      latitude: 11.0150,
      longitude: 76.9510,
      condition: AssetCondition.good,
      availability: AssetAvailability.available,
      ownerId: 'u_owner_99',
      ownerName: 'Anita Roy',
      updatedAt: now,
    );

    SharedPreferences.setMockInitialValues({
      'assetra_current_user_v2': jsonEncode(residentUser.toMap()),
      'assetra_community_assets_v1': jsonEncode([otherAsset.toMap()]),
    });

    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/assets/asset_ro_1',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.text('West Borewell Pump'), findsOneWidget);
    expect(find.byTooltip('Edit Asset'), findsNothing);
    expect(find.byTooltip('Delete Asset'), findsNothing);
    expect(find.text('Quick Status Management'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('View-only access'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('View-only access'), findsOneWidget);
    expect(find.text('Report Need'), findsOneWidget);
  });

  test(
      'AssetState supports multi-token search, category/location/condition/availability filters, and stable sorting',
      () {
    final now = DateTime(2026, 12, 31, 15, 0);
    final items = [
      CommunityAsset(
        id: 'a1',
        name: 'Zulu Rain Tank',
        category: AssetCategory.waterAndSanitation,
        description: 'North gate rainwater harvest cistern',
        locationName: 'North',
        latitude: 11.01,
        longitude: 76.95,
        condition: AssetCondition.fair,
        availability: AssetAvailability.reserved,
        ownerId: 'u1',
        ownerName: 'Meera',
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      CommunityAsset(
        id: 'a2',
        name: 'Alpha Solar Microgrid',
        category: AssetCategory.energyAndSolar,
        description: 'Reserve power for community clinic',
        locationName: 'North Park',
        latitude: 11.02,
        longitude: 76.96,
        condition: AssetCondition.excellent,
        availability: AssetAvailability.available,
        ownerId: 'u2',
        ownerName: 'Arun',
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
      CommunityAsset(
        id: 'a3',
        name: 'Beta Tool Library',
        category: AssetCategory.toolsAndEquipment,
        description: 'Shared gardening tools',
        locationName: 'East Plaza',
        latitude: 11.03,
        longitude: 76.97,
        condition: AssetCondition.needsRepair,
        availability: AssetAvailability.maintenance,
        ownerId: 'u3',
        ownerName: 'Kavya',
        updatedAt: now,
      ),
    ];

    final base = AssetState(assets: items);
    expect(base.filteredAssets.map((a) => a.id), ['a3', 'a2', 'a1']);

    // Multi-token search matches across name + location/description/category.
    final multiToken = base.copyWith(searchQuery: 'north tank');
    expect(multiToken.filteredAssets.map((a) => a.id), ['a1']);

    // Exact location match prevents "North" from matching "North Park".
    final exactLocation = base.copyWith(locationFilter: 'North');
    expect(exactLocation.filteredAssets.map((a) => a.id), ['a1']);
    expect(exactLocation.activeFilterCount, 1);

    // Combined category + condition + availability filter.
    final combined = base.copyWith(
      categoryFilter: AssetCategory.energyAndSolar,
      conditionFilter: AssetCondition.excellent,
      availabilityFilter: AssetAvailability.available,
    );
    expect(combined.filteredAssets.map((a) => a.id), ['a2']);
    expect(combined.activeFilterCount, 3);

    // Sort options.
    final byName = base.copyWith(sortBy: AssetSortOption.nameAsc);
    expect(byName.filteredAssets.map((a) => a.id), ['a2', 'a3', 'a1']);

    final byCond = base.copyWith(sortBy: AssetSortOption.condition);
    expect(byCond.filteredAssets.map((a) => a.id), ['a2', 'a1', 'a3']);

    final byAvail = base.copyWith(sortBy: AssetSortOption.availability);
    expect(byAvail.filteredAssets.map((a) => a.id), ['a2', 'a1', 'a3']);
  });

  testWidgets(
      'Assets register supports fast multi-token search, inline filters, sorting, and clear controls',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 31, 15, 5);
    final seededAssets = [
      CommunityAsset(
        id: 'ast_1',
        name: 'Cedar Solar Charger',
        category: AssetCategory.energyAndSolar,
        description: '4-port community inverter station',
        locationName: 'Ward 1',
        latitude: 11.01,
        longitude: 76.95,
        condition: AssetCondition.good,
        availability: AssetAvailability.reserved,
        ownerId: 'u1',
        ownerName: 'Riya',
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      CommunityAsset(
        id: 'ast_2',
        name: 'Alpha Rainwater Tank',
        category: AssetCategory.waterAndSanitation,
        description: '10,000L drinking cistern',
        locationName: 'Ward 2',
        latitude: 11.02,
        longitude: 76.96,
        condition: AssetCondition.excellent,
        availability: AssetAvailability.available,
        ownerId: 'u2',
        ownerName: 'Meera',
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
      CommunityAsset(
        id: 'ast_3',
        name: 'Park Tool Shed',
        category: AssetCategory.toolsAndEquipment,
        description: 'Neighborhood garden tools',
        locationName: 'Ward 1',
        latitude: 11.03,
        longitude: 76.97,
        condition: AssetCondition.fair,
        availability: AssetAvailability.maintenance,
        ownerId: 'u3',
        ownerName: 'Arun',
        updatedAt: now,
      ),
    ];

    SharedPreferences.setMockInitialValues({
      'assetra_community_assets_v1':
          jsonEncode(seededAssets.map((e) => e.toMap()).toList()),
    });

    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/assets',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.text('3 of 3 registered assets'), findsOneWidget);

    // Fast multi-token search across name + availability ("solar reserved").
    await tester.enterText(
      find.byType(TextField),
      'solar reserved',
    );
    await tester.pumpAndSettle();
    expect(find.text('1 of 3 registered assets'), findsOneWidget);
    expect(find.text('Cedar Solar Charger'), findsOneWidget);

    // Clear search using suffix icon.
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 3 registered assets'), findsOneWidget);

    // Sort by Name (A-Z) inline and verify Alpha Rainwater Tank rises to first slot.
    await tester.tap(find.text('Sort: Recently Updated'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name (A–Z)'));
    await tester.pumpAndSettle();
    expect(find.text('Sort: Name (A–Z)'), findsOneWidget);
    expect(find.text('Alpha Rainwater Tank'), findsOneWidget);

    // Filter by Location ("Ward 1") and Category ("Water & Tanks") -> zero matches CTA.
    await tester.ensureVisible(find.text('Location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ward 1').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Water & Tanks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Water & Tanks'));
    await tester.pumpAndSettle();

    expect(find.text('0 of 3 registered assets'), findsOneWidget);
    expect(find.text('No matching assets found'), findsOneWidget);

    // Clear all filters & sort via empty-state CTA.
    await tester.tap(find.text('Clear Search & Filters'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 3 registered assets'), findsOneWidget);
    expect(find.text('Sort: Recently Updated'), findsOneWidget);
  });

  test('CommunityNeed tracks priority ranks, status step progression, and updatedAt round-trip',
      () {
    expect(NeedPriority.urgent.rank, lessThan(NeedPriority.high.rank));
    expect(NeedPriority.high.rank, lessThan(NeedPriority.low.rank));
    expect(NeedStatus.open.stepIndex, 0);
    expect(NeedStatus.inProgress.stepIndex, 1);
    expect(NeedStatus.resolved.stepIndex, 2);

    final now = DateTime(2026, 12, 31, 15, 30);
    final need = CommunityNeed(
      id: 'n_rt_1',
      title: 'Fix Borewell Handpump',
      category: 'Water & Drainage',
      description: 'Leaking valve near park gate.',
      locationName: 'North Park',
      priority: NeedPriority.urgent,
      status: NeedStatus.inProgress,
      requesterId: 'u1',
      requesterName: 'Meera',
      createdAt: now,
      updatedAt: now.add(const Duration(minutes: 15)),
    );
    final roundTrip = CommunityNeed.fromMap(need.toMap());
    expect(roundTrip.priority, NeedPriority.urgent);
    expect(roundTrip.status, NeedStatus.inProgress);
    expect(roundTrip.updatedAt, isNotNull);
  });

  testWidgets(
      'Community Needs module supports priority submission, attractive request cards, and step-by-step status tracking',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 31, 15, 30);
    final volunteerUser = AppUser(
      id: 'vol_1',
      name: 'Kavya Nair',
      email: 'kavya@assetra.org',
      role: UserRole.volunteer,
      createdAt: now,
    );

    SharedPreferences.setMockInitialValues({
      'assetra_current_user_v2': jsonEncode(volunteerUser.toMap()),
    });

    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/needs',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    // Open New Need sheet and validate required inputs first.
    await tester.tap(find.text('New Need'));
    await tester.pumpAndSettle();
    expect(find.text('Submit Community Need'), findsOneWidget);

    final submitBtn = find.widgetWithText(FilledButton, 'Submit Request').last;
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();
    expect(find.text('Enter a request title (3+ characters)'), findsOneWidget);

    // Fill request with Safety & Emergency category and Urgent priority.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Request Title'),
      'Clear Fallen Branch',
    );
    await tester.ensureVisible(find.text('Safety & Emergency'));
    await tester.tap(find.text('Safety & Emergency'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.widgetWithText(TextFormField, 'Location / Landmark'),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location / Landmark'),
      'Main Walkway',
    );

    await tester.ensureVisible(
      find.widgetWithText(TextFormField, 'Details & Impact'),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Details & Impact'),
      'Heavy oak branch blocking footpath near streetlamp.',
    );

    final urgentChip = find.text('Urgent').last;
    await tester.ensureVisible(urgentChip);
    await tester.tap(urgentChip);
    await tester.pumpAndSettle();

    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    // Attractive card & urgent summary strip appear cleanly.
    expect(find.byType(NeedRequestCard), findsOneWidget);
    expect(find.text('Clear Fallen Branch'), findsOneWidget);
    expect(find.text('Priority: Urgent'), findsOneWidget);
    expect(
      find.text('1 urgent active request needing priority attention'),
      findsOneWidget,
    );

    // Step-by-step live status tracking on card: Open -> In Progress -> Resolved.
    final needsScroll = find.byType(Scrollable).first;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Start Progress'),
      180,
      scrollable: needsScroll,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Start Progress')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Assigned and actively being addressed'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Mark Resolved'),
      180,
      scrollable: needsScroll,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Mark Resolved')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark Resolved'));
    await tester.pumpAndSettle();
    expect(
      find.text('Completed and verified by neighborhood stewards'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('0 active · 1 resolved'),
      -200,
      scrollable: needsScroll,
    );
    await tester.pumpAndSettle();
    expect(find.text('0 active · 1 resolved'), findsOneWidget);

    // Fast search + Clear button verification.
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'main walkway');
    await tester.pumpAndSettle();
    expect(find.byType(NeedRequestCard), findsOneWidget);

    await tester.tap(find.byTooltip('Clear request search'));
    await tester.pumpAndSettle();
    expect(find.byType(NeedRequestCard), findsOneWidget);
  });

  testWidgets(
      'CommunityMapScreen supports search, category/availability filters, marker preview sheet, and recenter',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 31, 16, 0);
    final seededAssets = [
      CommunityAsset(
        id: 'map_1',
        name: 'Lake Rain Tank',
        category: AssetCategory.waterAndSanitation,
        description: '12,000L reservoir near main gate',
        locationName: 'North Gate',
        latitude: 11.018,
        longitude: 76.956,
        condition: AssetCondition.excellent,
        availability: AssetAvailability.available,
        ownerId: 'u_m1',
        ownerName: 'Meera Iyer',
        updatedAt: now,
      ),
      CommunityAsset(
        id: 'map_2',
        name: 'Plaza Solar Hub',
        category: AssetCategory.energyAndSolar,
        description: 'Emergency battery inverter bay',
        locationName: 'East Plaza',
        latitude: 11.022,
        longitude: 76.962,
        condition: AssetCondition.good,
        availability: AssetAvailability.reserved,
        ownerId: 'u_m2',
        ownerName: 'Arun Das',
        updatedAt: now,
      ),
    ];

    SharedPreferences.setMockInitialValues({
      'assetra_community_assets_v1':
          jsonEncode(seededAssets.map((a) => a.toMap()).toList()),
    });

    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/map',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.text('All Pins (2)'), findsOneWidget);
    expect(find.text('2 Geotagged Assets'), findsOneWidget);

    // Search filters visible pins and clear restores them.
    await tester.enterText(find.byType(TextField), 'plaza');
    await tester.pumpAndSettle();
    expect(find.text('1 Geotagged Assets'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear map search'));
    await tester.pumpAndSettle();
    expect(find.text('2 Geotagged Assets'), findsOneWidget);

    // Category + non-matching availability yields Clear Map Filters CTA.
    await tester.ensureVisible(find.text('Water & Tanks (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Water & Tanks (1)'));
    await tester.pumpAndSettle();
    expect(find.text('1 Geotagged Assets'), findsOneWidget);

    await tester.ensureVisible(find.text('Reserved'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reserved'));
    await tester.pumpAndSettle();
    expect(find.text('No pins match current filters'), findsOneWidget);

    await tester.tap(find.text('Clear Map Filters'));
    await tester.pumpAndSettle();
    expect(find.text('2 Geotagged Assets'), findsOneWidget);

    // Tap recenter bounds button and select marker preview sheet.
    await tester.tap(find.byTooltip('Fit filtered markers on map'));
    await tester.pumpAndSettle();

    final marker = find.bySemanticsLabel('Lake Rain Tank marker');
    expect(marker, findsOneWidget);
    await tester.tap(marker);
    await tester.pumpAndSettle();

    expect(find.text('Lake Rain Tank'), findsOneWidget);
    expect(find.text('North Gate · GPS 11.018, 76.956'), findsOneWidget);
    expect(find.text('Condition: Excellent'), findsOneWidget);
    expect(find.text('Meera Iyer'), findsOneWidget);

    await tester.tap(find.byTooltip('Close pin preview'));
    await tester.pumpAndSettle();
    expect(find.text('North Gate · GPS 11.018, 76.956'), findsNothing);
  });

  testWidgets(
      'Activities tracker supports event creation, participant roster sheet, status filters, completion, and organizer deletion',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 31, 16, 15);
    final resident = AppUser(
      id: 'org_1',
      name: 'Neha Verma',
      email: 'neha@assetra.org',
      role: UserRole.resident,
      createdAt: now,
    );

    SharedPreferences.setMockInitialValues({
      'assetra_current_user_v2': jsonEncode(resident.toMap()),
    });

    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/activities',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    // Open New Event modal, validate fields, then create a Water Audit event.
    await tester.tap(find.text('New Event'));
    await tester.pumpAndSettle();
    expect(find.text('Create Community Activity'), findsOneWidget);

    final publishBtn = find.widgetWithText(FilledButton, 'Publish Activity').last;
    await tester.ensureVisible(publishBtn);
    await tester.tap(publishBtn);
    await tester.pumpAndSettle();
    expect(find.text('Enter an activity title (3+ characters)'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Activity Title'),
      'Monsoon Filter Flushing',
    );
    await tester.ensureVisible(find.text('Water Audit'));
    await tester.tap(find.text('Water Audit'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.widgetWithText(TextFormField, 'Venue / Asset Site'),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Venue / Asset Site'),
      'Ward 2 Cistern',
    );

    await tester.ensureVisible(
      find.widgetWithText(TextFormField, 'Agenda & Tools Needed'),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Agenda & Tools Needed'),
      'Flush gravel filter beds and test valve seals.',
    );

    await tester.ensureVisible(publishBtn);
    await tester.tap(publishBtn);
    await tester.pumpAndSettle();

    expect(find.text('Monsoon Filter Flushing'), findsOneWidget);
    expect(find.text('Ward 2 Cistern'), findsOneWidget);

    // Open participants roster sheet and verify Organizer tag.
    final actScroll = find.byType(Scrollable).first;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('1 participants'),
      160,
      scrollable: actScroll,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('1 participants')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 participants'));
    await tester.pumpAndSettle();
    expect(find.text('Participants (1)'), findsOneWidget);
    expect(find.text('Neha Verma'), findsOneWidget);
    expect(find.text('Organizer'), findsOneWidget);

    // Dismiss bottom sheet by tapping barrier at top.
    await tester.tapAt(const Offset(20, 40));
    await tester.pumpAndSettle();

    // Mark event completed and verify Completed filter tab shows it.
    await Scrollable.ensureVisible(
      tester.element(find.byTooltip('Mark completed')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mark completed'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Completed (1)'),
      -200,
      scrollable: actScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Monsoon Filter Flushing'), findsOneWidget);

    // Organizer can delete event with confirmation dialog.
    await tester.scrollUntilVisible(
      find.byTooltip('Delete event'),
      160,
      scrollable: actScroll,
    );
    await Scrollable.ensureVisible(
      tester.element(find.byTooltip('Delete event')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete event'));
    await tester.pumpAndSettle();
    expect(find.text('Remove Event?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('No matching activities'), findsOneWidget);
  });

  testWidgets(
      'Volunteers directory supports enrollment, skill chips, availability toggle, and search clear',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 31, 16, 30);
    final user = AppUser(
      id: 'vol_user_1',
      name: 'Arjun Menon',
      email: 'arjun@assetra.org',
      role: UserRole.volunteer,
      neighborhood: 'Ward 6',
      availability: 'On Call / Flexible',
      createdAt: now,
    );

    SharedPreferences.setMockInitialValues({
      'assetra_current_user_v2': jsonEncode(user.toMap()),
    });

    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/volunteers',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enroll'));
    await tester.pumpAndSettle();
    expect(find.text('Join Volunteer Directory'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Skills (comma-separated)'),
      'Solar Repair, Water Audit',
    );
    final saveVolBtn = find.widgetWithText(FilledButton, 'Save Volunteer Profile').last;
    await tester.ensureVisible(saveVolBtn);
    await tester.tap(saveVolBtn);
    await tester.pumpAndSettle();

    expect(find.byType(VolunteerCard), findsOneWidget);
    expect(find.text('Solar Repair'), findsAtLeastNWidgets(1));
    expect(find.text('Ward 6 · On Call / Flexible'), findsOneWidget);

    // Search & Clear control.
    await tester.enterText(find.byType(TextField), 'water audit');
    await tester.pumpAndSettle();
    expect(find.byType(VolunteerCard), findsOneWidget);
    await tester.tap(find.byTooltip('Clear volunteer search'));
    await tester.pumpAndSettle();

    // Toggle own volunteer availability from Available -> Busy, then Available Only filters it out cleanly.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(
      tester.element(find.text('Set Busy')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set Busy'));
    await tester.pumpAndSettle();
    expect(find.text('Busy'), findsOneWidget);

    final volScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Available Now Only'),
      -200,
      scrollable: volScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Available Now Only'));
    await tester.pumpAndSettle();
    expect(find.text('No matching volunteers'), findsOneWidget);

    await tester.tap(find.text('Reset Filters'));
    await tester.pumpAndSettle();
    expect(find.byType(VolunteerCard), findsOneWidget);
  });

  testWidgets(
      'Learning Centre supports guide bookmarks, search clear, monthly/eco estimator metrics, and saved history reload',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/learning',
        listenConnectivity: false,
      ),
    );
    await tester.pumpAndSettle();

    // Bookmark the first article and filter by Bookmarked.
    await tester.tap(find.byTooltip('Bookmark guide').first);
    await tester.pumpAndSettle();
    expect(find.text('Bookmarked (1)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'rainwater');
    await tester.pumpAndSettle();
    expect(
      find.text('Maintaining Community Rainwater & Storage Infrastructure'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Clear guide search'));
    await tester.pumpAndSettle();

    // Switch to Estimator tab and verify monthly avg + eco score + save -> reload.
    await tester.tap(find.text('Estimator'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Monthly avg:'), findsOneWidget);
    expect(find.textContaining('Eco Score:'), findsOneWidget);

    final learnScroll = find.byType(Scrollable).first;
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Asset / Site Name'),
      'North Hall Shed',
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Save Estimate to History'),
      180,
      scrollable: learnScroll,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Save Estimate to History')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Estimate to History'));
    await tester.pumpAndSettle();

    // Reset inputs cleanly, then reload saved entry back from Saved tab.
    await tester.scrollUntilVisible(
      find.text('Reset'),
      -200,
      scrollable: learnScroll,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Reset')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('North Hall Shed'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Saved'),
      -200,
      scrollable: learnScroll,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Saved')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    expect(find.text('North Hall Shed'), findsOneWidget);
    await tester.tap(find.byTooltip('Load into Estimator').first);
    await tester.pumpAndSettle();
    expect(find.text('North Hall Shed'), findsOneWidget);
  });

  testWidgets(
      'Notification Centre supports type/unread filtering, single alert dismissal, and mark all read',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 31, 17, 0);
    final seeded = [
      AppNotification(
        id: 'n1',
        title: 'Solar Kiosk Checked',
        body: 'East Plaza kiosk verified working.',
        type: NotificationType.asset,
        createdAt: now,
      ),
      AppNotification(
        id: 'n2',
        title: 'Leak Reported',
        body: 'Main Valve repair logged.',
        type: NotificationType.need,
        createdAt: now.subtract(const Duration(minutes: 10)),
        isRead: true,
      ),
    ];

    SharedPreferences.setMockInitialValues({
      'assetra_notifications_v1':
          jsonEncode(seeded.map((n) => n.toMap()).toList()),
    });

    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/notifications',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.text('Unread (1)'), findsOneWidget);
    expect(find.text('Solar Kiosk Checked'), findsOneWidget);
    expect(find.text('Leak Reported'), findsOneWidget);

    await tester.tap(find.text('Unread (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Leak Reported'), findsNothing);

    await tester.tap(find.text('Unread (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Leak Reported'), findsOneWidget);

    await tester.tap(find.byTooltip('Dismiss alert').last);
    await tester.pumpAndSettle();
    expect(find.text('Leak Reported'), findsNothing);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('Unread (0)'), findsOneWidget);
  });

  testWidgets(
      'ReportsScreen displays live Condition, Priority, Volunteer, and Activity charts with percentage shares',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 31, 17, 15);
    final seededAssets = [
      CommunityAsset(
        id: 'rep_a1',
        name: 'East Rain Tank',
        category: AssetCategory.waterAndSanitation,
        description: 'Drinking water storage reservoir.',
        locationName: 'East Plaza',
        latitude: 11.01,
        longitude: 76.95,
        condition: AssetCondition.excellent,
        availability: AssetAvailability.available,
        ownerId: 'u1',
        ownerName: 'Riya',
        updatedAt: now,
      ),
      CommunityAsset(
        id: 'rep_a2',
        name: 'South Tool Shed',
        category: AssetCategory.toolsAndEquipment,
        description: 'Neighborhood tools cabinet.',
        locationName: 'South Gate',
        latitude: 11.02,
        longitude: 76.96,
        condition: AssetCondition.good,
        availability: AssetAvailability.reserved,
        ownerId: 'u2',
        ownerName: 'Arun',
        updatedAt: now,
      ),
    ];
    final seededNeeds = [
      CommunityNeed(
        id: 'rep_n1',
        title: 'Gate Lighting Check',
        category: 'Street Lighting',
        description: 'Inspect walkway lamp timer.',
        locationName: 'East Plaza',
        priority: NeedPriority.urgent,
        status: NeedStatus.open,
        requesterId: 'u1',
        requesterName: 'Riya',
        createdAt: now,
      ),
    ];

    SharedPreferences.setMockInitialValues({
      'assetra_community_assets_v1':
          jsonEncode(seededAssets.map((a) => a.toMap()).toList()),
      'assetra_community_needs_v1':
          jsonEncode(seededNeeds.map((n) => n.toMap()).toList()),
    });

    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/reports',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    final repScroll = find.byType(Scrollable).first;
    expect(find.text('1 (50%)'), findsAtLeastNWidgets(1));

    await tester.scrollUntilVisible(
      find.text('Assets by Condition'),
      180,
      scrollable: repScroll,
    );
    await tester.pumpAndSettle();
    expect(find.text('Assets by Condition'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Community Requests by Priority'),
      180,
      scrollable: repScroll,
    );
    await tester.pumpAndSettle();
    expect(find.text('Community Requests by Priority'), findsOneWidget);
    expect(find.text('1 (100%)'), findsAtLeastNWidgets(1));

    await tester.scrollUntilVisible(
      find.text('Community Activities Status'),
      180,
      scrollable: repScroll,
    );
    await tester.pumpAndSettle();
    expect(find.text('Community Activities Status'), findsOneWidget);
  });

  testWidgets(
      'AdminDashboardScreen restricts non-admins, filters tabs with search, and confirms destructive deletes',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 31, 17, 25);
    final resident = AppUser(
      id: 'res_only',
      name: 'Maya Rao',
      email: 'maya@assetra.org',
      role: UserRole.resident,
      createdAt: now,
    );

    SharedPreferences.setMockInitialValues({
      'assetra_current_user_v2': jsonEncode(resident.toMap()),
    });

    await tester.pumpWidget(
      const AssetraApp(
        key: ValueKey('admin-session'),
        initialLocation: '/admin',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.text('Administrator Access Required'), findsOneWidget);

    // Switch to Admin account with users, assets, needs, and events.
    final admin = AppUser(
      id: 'adm_1',
      name: 'Vikram Dev',
      email: 'vikram@assetra.org',
      role: UserRole.admin,
      createdAt: now,
    );
    final seededAsset = CommunityAsset(
      id: 'adm_ast_1',
      name: 'Ward 5 Rain Tank',
      category: AssetCategory.waterAndSanitation,
      description: 'Public 10kL rainwater reservoir.',
      locationName: 'North Plaza',
      latitude: 11.01,
      longitude: 76.95,
      condition: AssetCondition.good,
      availability: AssetAvailability.available,
      ownerId: 'res_only',
      ownerName: 'Maya Rao',
      updatedAt: now,
    );
    final seededNeed = CommunityNeed(
      id: 'adm_nd_1',
      title: 'Fix Plaza Tap',
      category: 'Water & Drainage',
      description: 'Tap handle snapped.',
      locationName: 'North Plaza',
      priority: NeedPriority.high,
      status: NeedStatus.open,
      requesterId: 'res_only',
      requesterName: 'Maya Rao',
      createdAt: now,
    );

    SharedPreferences.setMockInitialValues({
      'assetra_current_user_v2': jsonEncode(admin.toMap()),
      'assetra_registered_users_v2':
          jsonEncode([admin.toMap(), resident.toMap()]),
      'assetra_community_assets_v1': jsonEncode([seededAsset.toMap()]),
      'assetra_community_needs_v1': jsonEncode([seededNeed.toMap()]),
    });

    await tester.pumpWidget(
      const AssetraApp(
        key: ValueKey('admin-session-authenticated'),
        initialLocation: '/admin',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.text('Admin Control Centre'), findsOneWidget);
    expect(find.text('Vikram Dev'), findsOneWidget);
    expect(find.text('Maya Rao'), findsOneWidget);

    // Search filters users cleanly and Clear admin search restores all.
    await tester.enterText(find.byType(TextField), 'maya');
    await tester.pumpAndSettle();
    expect(find.text('Maya Rao'), findsOneWidget);
    expect(find.text('Vikram Dev'), findsNothing);
    await tester.tap(find.byTooltip('Clear admin search'));
    await tester.pumpAndSettle();

    // Switch to Assets tab and test confirmed deletion.
    final segBar = find.byType(SegmentedButton<int>);
    await tester.tap(find.descendant(of: segBar, matching: find.text('Assets')));
    await tester.pumpAndSettle();
    expect(find.text('Ward 5 Rain Tank'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete asset'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Asset?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No assets to moderate'), findsOneWidget);

    // Switch to Needs tab and confirm delete need.
    await tester.tap(find.descendant(of: segBar, matching: find.text('Needs')));
    await tester.pumpAndSettle();
    expect(find.text('Fix Plaza Tap'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete need'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Request?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No community requests'), findsOneWidget);
  });

  testWidgets(
      'Profile validates phone, removes avatar, and manages pending sync queue',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 31, 10, 0);
    final user = AppUser(
      id: 'prof_1',
      name: 'Kavya Nair',
      email: 'kavya@assetra.org',
      role: UserRole.resident,
      avatarPath: '/tmp/old_avatar.png',
      createdAt: now,
    );
    final op1 = SyncOperation(
      id: 'op_1',
      collection: 'assets',
      documentId: 'ast_99',
      action: 'upsert',
      payload: const {'name': 'Cistern'},
      queuedAt: now,
    );
    final op2 = SyncOperation(
      id: 'op_2',
      collection: 'needs',
      documentId: 'nd_77',
      action: 'delete',
      payload: const {},
      queuedAt: now,
    );

    SharedPreferences.setMockInitialValues({
      'assetra_current_user_v2': jsonEncode(user.toMap()),
      'assetra_registered_users_v2': jsonEncode([user.toMap()]),
      'assetra_pending_sync_queue_v1': jsonEncode([op1.toMap(), op2.toMap()]),
    });

    await tester.pumpWidget(
      const AssetraApp(
        key: ValueKey('profile-sync-test'),
        initialLocation: '/profile',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kavya Nair'), findsWidgets);

    // Open avatar options and verify Remove Photo clears the saved avatar.
    await tester.tap(find.byTooltip('Manage profile photo'));
    await tester.pumpAndSettle();
    expect(find.text('Choose from Gallery'), findsOneWidget);
    expect(find.text('Take Photo with Camera'), findsOneWidget);
    expect(find.text('Remove Photo'), findsOneWidget);
    await tester.tap(find.text('Remove Photo'));
    await tester.pumpAndSettle();

    final profScroll = find.byType(Scrollable).first;

    // Phone validator catches short invalid contact numbers before fixing it.
    final phoneField = find.widgetWithText(TextFormField, 'Phone / Contact');
    await tester.scrollUntilVisible(phoneField, 200, scrollable: profScroll);
    await tester.pumpAndSettle();
    await tester.enterText(phoneField, '12');
    final saveButton = find.widgetWithText(FilledButton, 'Save Profile');
    await tester.scrollUntilVisible(saveButton, 200, scrollable: profScroll);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid phone number (7-15 digits)'),
      findsOneWidget,
    );

    await tester.enterText(phoneField, '+91 98765 43210');
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid phone number (7-15 digits)'),
      findsNothing,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Re-open avatar sheet and confirm Remove Photo is no longer shown.
    await tester.scrollUntilVisible(
      find.byTooltip('Manage profile photo'),
      -200,
      scrollable: profScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Manage profile photo'));
    await tester.pumpAndSettle();
    expect(find.text('Remove Photo'), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Scroll to Offline Sync queue inspector and reconcile pending items.
    final queueBtn = find.widgetWithText(OutlinedButton, 'View Queue (2)');
    await tester.scrollUntilVisible(queueBtn, 250, scrollable: profScroll);
    await tester.pumpAndSettle();
    await tester.ensureVisible(queueBtn);
    await tester.pumpAndSettle();
    await tester.tap(queueBtn);
    await tester.pumpAndSettle();

    expect(find.text('Pending Sync Queue'), findsOneWidget);
    expect(find.text('UPSERT · assets'), findsOneWidget);
    expect(find.text('DELETE · needs'), findsOneWidget);

    await tester.tap(find.byTooltip('Discard operation').first);
    await tester.pumpAndSettle();
    expect(find.text('UPSERT · assets'), findsNothing);
    expect(find.text('DELETE · needs'), findsOneWidget);

    final modalSyncBtn = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.widgetWithText(FilledButton, 'Sync Now'),
    );
    await tester.tap(modalSyncBtn);
    await tester.pumpAndSettle();
    expect(find.text('All changes synchronized'), findsOneWidget);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.textContaining('Last synced:'), findsOneWidget);
  });

  testWidgets('Auth validators and Login Done action validate keyboard submit',
      (tester) async {
    expect(AuthValidators.validatePhone(''), isNull);
    expect(AuthValidators.validatePhone('12'), isNotNull);
    expect(AuthValidators.validatePhone('+91 98765 43210'), isNull);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const AssetraApp(
        key: ValueKey('auth-keyboard-test'),
        initialLocation: '/login',
        listenConnectivity: false,
      ),
    );
    await tester.pumpAndSettle();

    final emailField = find.widgetWithText(TextFormField, 'Email address');
    final passField = find.widgetWithText(TextFormField, 'Password');
    await tester.enterText(emailField, 'invalid-email');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();

    await tester.enterText(passField, '123');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
  });

  test('ConnectivitySyncController persists lastSyncedAt across restarts',
      () async {
    final controller1 = ConnectivitySyncController(
      storage: LocalStorageService(),
      firebase: FirebaseService(),
    );
    await controller1.initialize(listenToPlatform: false);
    await controller1.enqueue(
      collection: 'assets',
      documentId: 'sync_persist_1',
      action: 'upsert',
      payload: const {'name': 'Solar Lamp'},
    );

    final synced = await controller1.syncPendingChanges();
    expect(synced, 1);
    final recorded = controller1.state.lastSyncedAt;
    expect(recorded, isNotNull);

    final controller2 = ConnectivitySyncController(
      storage: LocalStorageService(),
      firebase: FirebaseService(),
    );
    await controller2.initialize(listenToPlatform: false);
    expect(
      controller2.state.lastSyncedAt?.toIso8601String(),
      recorded!.toIso8601String(),
    );
    expect(controller2.state.pendingCount, 0);
  });

  testWidgets(
      'ProfileScreen re-seeds controllers and availability when signed-in user changes',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 31, 11, 0);
    final userAlpha = AppUser(
      id: 'u_alpha',
      name: 'Alpha Member',
      email: 'alpha@assetra.org',
      role: UserRole.resident,
      phone: '+91 11111 22222',
      neighborhood: 'North Park',
      availability: 'Weekdays',
      createdAt: now,
    );

    SharedPreferences.setMockInitialValues({
      'assetra_current_user_v2': jsonEncode(userAlpha.toMap()),
      'assetra_registered_users_v2': jsonEncode([userAlpha.toMap()]),
    });

    await tester.pumpWidget(
      const AssetraApp(
        key: ValueKey('profile-user-switch-test'),
        initialLocation: '/profile',
        listenConnectivity: false,
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alpha Member'), findsWidgets);
    expect(find.text('+91 11111 22222'), findsOneWidget);
    expect(find.text('Weekdays'), findsOneWidget);

    final container =
        ProviderScope.containerOf(tester.element(find.byType(ProfileScreen)));
    final registered = await container
        .read(authControllerProvider.notifier)
        .register(
          name: 'Beta Volunteer',
          email: 'beta@assetra.org',
          password: 'Password1',
          role: UserRole.volunteer,
          neighborhood: 'South Ward',
        );
    expect(registered, isTrue);
    await tester.pumpAndSettle();

    expect(find.text('Beta Volunteer'), findsWidgets);
    expect(find.text('+91 11111 22222'), findsNothing);
    expect(find.text('South Ward'), findsOneWidget);
    expect(find.text('Weekends'), findsOneWidget);
  });
}

class _StubImagePickerService extends ImagePickerService {
  _StubImagePickerService(this._path);

  final String _path;

  @override
  Future<String?> pickImage({required bool fromCamera}) async => _path;
}
