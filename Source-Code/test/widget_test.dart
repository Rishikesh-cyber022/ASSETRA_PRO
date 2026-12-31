import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/providers/app_state.dart';
import 'package:rainwater_calculator/routes/app_routes.dart';
import 'package:rainwater_calculator/screens/calculator_screen.dart';
import 'package:rainwater_calculator/utils/harvest_calculator.dart';
import 'package:rainwater_calculator/widgets/assetra_logo.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('HarvestCalculator computes expected annual yield and tank size', () {
    final estimate = HarvestCalculator.compute(
      roofAreaSqM: 100,
      annualRainfallMm: 1000,
      runoffCoefficient: 0.80,
      efficiencyPercent: 85,
    );

    expect(estimate.annualYieldLiters, closeTo(68000, 0.1));
    expect(estimate.monthlyYieldLiters, closeTo(68000 / 12, 0.1));
    expect(estimate.recommendedTankLiters, 10000);
    expect(estimate.householdDaysSupply, 340);
  });

  testWidgets('Splash transitions cleanly to Login with Assetra logo', (tester) async {
    await tester.pumpWidget(
      const AssetraApp(
        initialStage: AppStage.splash,
        splashDuration: Duration(milliseconds: 50),
      ),
    );

    expect(find.byType(AssetraLogo), findsOneWidget);
    expect(find.text('ASSETRA'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Assetra'), findsOneWidget);
    expect(find.byType(AssetraLogo), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
  });

  testWidgets('Login validates and enters main shell preserving all 4 tabs', (tester) async {
    final state = AssetraState();
    await tester.pumpWidget(
      AssetraApp(
        initialStage: AppStage.login,
        state: state,
      ),
    );
    await tester.pumpAndSettle();

    // Tap Sign In without credentials to verify form validation.
    await tester.ensureVisible(find.text('Sign In to Assetra'));
    await tester.tap(find.text('Sign In to Assetra'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);

    // Sign in as Guest to enter the main navigation shell.
    await tester.ensureVisible(find.text('Continue as Guest'));
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    expect(navBar, findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Calculate')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('History')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Guide')), findsOneWidget);
    expect(find.byType(AssetraLogo), findsAtLeastNWidgets(1));

    // Preserved Dashboard -> Calculator navigation via Start calculation button.
    await tester.ensureVisible(find.text('Start calculation'));
    await tester.tap(find.text('Start calculation'));
    await tester.pumpAndSettle();

    expect(find.text('ESTIMATED ANNUAL HARVEST'), findsOneWidget);

    // Save calculation and verify it appears in History.
    final calcScrollable = find
        .descendant(
          of: find.byType(CalculatorScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Save Calculation to History'),
      250,
      scrollable: calcScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Calculation to History'));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: navBar, matching: find.text('History')));
    await tester.pumpAndSettle();
    expect(find.text('Main Residence'), findsOneWidget);

    // Check Guide screen preserves Harvesting tips.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Guide')));
    await tester.pumpAndSettle();
    expect(find.text('Harvesting tips'), findsOneWidget);
  });

  testWidgets('Empty history state preserves No saved calculations message', (tester) async {
    await tester.pumpWidget(
      const AssetraApp(initialStage: AppStage.main),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('History')),
    );
    await tester.pumpAndSettle();

    expect(find.text('No saved calculations'), findsOneWidget);
  });
}
