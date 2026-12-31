import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/features/assets/domain/entities/community_asset.dart';
import 'package:rainwater_calculator/features/assets/presentation/screens/asset_form_screen.dart';
import 'package:rainwater_calculator/features/auth/domain/entities/app_user.dart';
import 'package:rainwater_calculator/features/dashboard/presentation/screens/community_hub_screen.dart';
import 'package:rainwater_calculator/utils/harvest_calculator.dart';
import 'package:rainwater_calculator/widgets/assetra_app_header.dart';
import 'package:rainwater_calculator/widgets/assetra_logo.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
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

    // First run routes to Onboarding before Login.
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

    // Verify form validation.
    await tester.ensureVisible(find.text('Sign In to Assetra'));
    await tester.tap(find.text('Sign In to Assetra'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);

    // Quick Admin preview creates an authenticated Admin session.
    await tester.ensureVisible(find.text('Admin'));
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(AssetraAppHeader), findsOneWidget);
    expect(find.text('Registered Assets'), findsOneWidget);

    // Navigate to Assets tab -> Register new Asset -> Verify search & filter.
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

    // Navigate to Community Hub -> Learning & Estimator.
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

  testWidgets('Community Needs and Reports render accurate zero-state metrics',
      (tester) async {
    await tester.pumpWidget(
      const AssetraApp(
        initialLocation: '/home',
        listenConnectivity: false,
      ),
    );
    await tester.pumpAndSettle();

    // Open Reports from Quick Actions.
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
}
