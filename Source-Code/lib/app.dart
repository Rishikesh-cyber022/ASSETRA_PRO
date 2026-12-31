import 'package:flutter/material.dart';

import 'core/app_constants.dart';
import 'providers/app_state.dart';
import 'routes/app_routes.dart';
import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/assetra_app_header.dart';

/// Backward-compatible alias preserving the original entrypoint symbol.
typedef RainWaterApp = AssetraApp;

/// Root Assetra application coordinating Splash -> Login -> Main Navigation Shell.
class AssetraApp extends StatefulWidget {
  const AssetraApp({
    super.key,
    this.initialStage = AppStage.splash,
    this.state,
    this.splashDuration = const Duration(milliseconds: 1650),
  });

  final AppStage initialStage;
  final AssetraState? state;
  final Duration splashDuration;

  @override
  State<AssetraApp> createState() => _AssetraAppState();
}

class _AssetraAppState extends State<AssetraApp> {
  late final AssetraState _state;
  late final bool _ownsState;
  late AppStage _stage;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.state == null;
    _state = widget.state ?? AssetraState();
    _stage = widget.initialStage;
    _state.initialize();
  }

  @override
  void dispose() {
    if (_ownsState) {
      _state.dispose();
    }
    super.dispose();
  }

  void _completeSplash() {
    setState(() {
      _stage = _state.isAuthenticated ? AppStage.main : AppStage.login;
    });
  }

  Future<void> _handleAuthenticated({
    required String email,
    required bool rememberMe,
    required bool isGuest,
  }) async {
    await _state.signIn(
      email: email,
      rememberMe: rememberMe,
      isGuest: isGuest,
    );
    if (!mounted) return;
    setState(() => _stage = AppStage.main);
  }

  Future<void> _handleSignOut() async {
    await _state.signOut();
    if (!mounted) return;
    setState(() {
      _selectedIndex = 0;
      _stage = AppStage.login;
    });
  }

  void _openLogin() {
    setState(() => _stage = AppStage.login);
  }

  (String, String) _sectionMeta(int index) {
    return switch (index) {
      0 => ('Home', 'Overview & eco-asset insights'),
      1 => ('Calculate', 'Catchment & storage estimator'),
      2 => ('History', 'Saved site assessments'),
      _ => ('Guide', 'Best practices & runoff guide'),
    };
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _state.themeMode,
          home: Builder(
            builder: (innerContext) {
              final isDark =
                  Theme.of(innerContext).brightness == Brightness.dark;

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: switch (_stage) {
                  AppStage.splash => SplashScreen(
                      key: const ValueKey('stage-splash'),
                      duration: widget.splashDuration,
                      onFinished: _completeSplash,
                    ),
                  AppStage.login => LoginScreen(
                      key: const ValueKey('stage-login'),
                      initialEmail: _state.session?.isGuest == false
                          ? (_state.session?.email ?? '')
                          : '',
                      onAuthenticated: _handleAuthenticated,
                    ),
                  AppStage.main => _buildMainShell(innerContext, isDark),
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildMainShell(BuildContext context, bool isDark) {
    Widget buildHeader(int tabIndex) {
      final (title, subtitle) = _sectionMeta(tabIndex);
      return AssetraAppHeader(
        sectionTitle: title,
        sectionSubtitle: subtitle,
        session: _state.session,
        isDark: isDark,
        onToggleTheme: () => _state.cycleThemeMode(context),
        onOpenLogin: _openLogin,
        onSignOut: _handleSignOut,
      );
    }

    final destinations = <Widget>[
      DashboardScreen(
        onCalculate: () => setState(() => _selectedIndex = 1),
        onOpenHistory: () => setState(() => _selectedIndex = 2),
        onOpenGuide: () => setState(() => _selectedIndex = 3),
        history: _state.history,
        header: buildHeader(0),
      ),
      CalculatorScreen(
        header: buildHeader(1),
        onSaveEntry: (entry) async {
          await _state.addCalculation(entry);
        },
      ),
      HistoryScreen(
        header: buildHeader(2),
        history: _state.history,
        onDeleteEntry: _state.removeCalculation,
        onClearAll: _state.clearHistory,
        onGoToCalculator: () => setState(() => _selectedIndex = 1),
      ),
      GuideScreen(
        header: buildHeader(3),
      ),
    ];

    return Scaffold(
      key: const ValueKey('stage-main'),
      body: IndexedStack(
        index: _selectedIndex,
        children: destinations,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark
                  ? AssetraPalette.darkBorder
                  : AssetraPalette.sageBorder,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.calculate_outlined),
              selectedIcon: Icon(Icons.calculate_rounded),
              label: 'Calculate',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history_rounded),
              label: 'History',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'Guide',
            ),
          ],
        ),
      ),
    );
  }
}
