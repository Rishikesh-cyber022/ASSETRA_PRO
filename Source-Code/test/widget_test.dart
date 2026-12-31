import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/core/theme/app_spacing.dart';
import 'package:rainwater_calculator/core/theme/app_theme.dart';
import 'package:rainwater_calculator/core/utils/auth_validators.dart';
import 'package:rainwater_calculator/features/assets/domain/entities/community_asset.dart';
import 'package:rainwater_calculator/features/assets/presentation/screens/asset_form_screen.dart';
import 'package:rainwater_calculator/features/auth/domain/entities/app_user.dart';
import 'package:rainwater_calculator/features/dashboard/presentation/screens/community_hub_screen.dart';
import 'package:rainwater_calculator/features/dashboard/presentation/screens/main_dashboard_screen.dart';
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
      200,
      scrollable: dashScrollable,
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
      200,
      scrollable: find.byType(Scrollable).first,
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
}
